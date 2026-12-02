import asyncio
import base64
import io
import logging
import math
import threading
from typing import Dict, List, Optional, Tuple
import numpy as np
from PIL import Image, ImageFilter, ImageStat
from .schemas import WasteClassificationRequest, WasteClassificationResponse

logger = logging.getLogger("pecox.ai")

# Modelo Visión-Lenguaje Open-Set ligero (317 MB safetensors)
# Ejecutado con motor matricial puro NumPy + Safetensors + Tokenizers (100% firmado y
# compatible con Control Inteligente de Aplicaciones de Windows 11 sin DLLs bloqueadas de PyTorch).
HF_MODEL_ID = "wkcn/TinyCLIP-ViT-39M-16-Text-19M-YFCC15M"

CLIP_MEAN = np.array([0.48145466, 0.4578275, 0.40821073], dtype=np.float32)
CLIP_STD = np.array([0.26862954, 0.26130258, 0.27577711], dtype=np.float32)

OPEN_SET_PROMPTS: List[Tuple[str, List[str]]] = [
    (
        "plastic_pet",
        [
            "a disposable clear plastic PET water bottle on a table",
            "an empty or partially filled transparent plastic mineral water bottle with cap",
            "a single-use crinkly clear plastic soda or water bottle",
        ],
    ),
    (
        "other_plastic",
        [
            "a plastic shopping bag, plastic wrapper, or flexible plastic pouch",
            "a thick opaque plastic detergent jug, bucket, tupperware, or plastic cup",
            "a hard plastic toy, plastic utensil, or rigid non-bottle plastic object",
        ],
    ),
    (
        "glass",
        [
            "a glass bottle, glass wine bottle, glass beer bottle, or glass jar",
            "an empty transparent, green, or amber glass beverage bottle",
            "a drinking glass or glass container",
        ],
    ),
    (
        "metal",
        [
            "an aluminum soda can, beer can, or energy drink can",
            "a metal tin can, preserved food can, or metallic beverage container",
            "a cylindrical aluminum drink can",
        ],
    ),
    (
        "cardboard",
        [
            "a brown corrugated cardboard box or shipping carton",
            "folded cardboard packaging or cardboard box",
        ],
    ),
    (
        "paper",
        [
            "sheets of white paper, newspaper, magazine, or notebook paper",
            "a paper bag, printed paper document, or crumpled paper",
        ],
    ),
    (
        "non_waste_footwear",
        [
            "a product photo of shoes, leather dress shoes, sneakers, boots, or footwear",
            "isolated clothing, handbag, leather accessory, or garment",
        ],
    ),
    (
        "non_waste_person",
        [
            "a photo of a person, woman, man, human face, selfie, or portrait",
            "people walking on the street, street style outfit, or crowd of people",
        ],
    ),
    (
        "non_waste_landscape",
        [
            "a natural landscape, mountains, green hills, forest, trees, river, or sky",
            "outdoor street scenery, buildings, house, park, or nature photography",
        ],
    ),
    (
        "non_waste_living_food",
        [
            "an animal, dog, cat, bird, pet, flower, or plant",
            "food, meal, fruit, vegetables, or organic kitchen waste",
        ],
    ),
    (
        "non_waste_object",
        [
            "a car, SUV, truck, motorcycle, bicycle, or vehicle",
            "a laptop, smartphone, keyboard, furniture, chair, or household appliance without bottles",
        ],
    ),
]

_model_lock = threading.Lock()
_vision_weights: Optional[Dict[str, np.ndarray]] = None
_text_embeddings: Optional[np.ndarray] = None
_logit_scale: float = 100.0


def _layer_norm(x: np.ndarray, w: np.ndarray, b: np.ndarray, eps: float = 1e-5) -> np.ndarray:
    mean = x.mean(axis=-1, keepdims=True)
    var = ((x - mean) ** 2).mean(axis=-1, keepdims=True)
    return (x - mean) / np.sqrt(var + eps) * w + b


def _gelu(x: np.ndarray) -> np.ndarray:
    # Aproximación polinómica de alta precisión equivalente a GELU exacta
    return 0.5 * x * (1.0 + np.tanh(0.7978845608 * (x + 0.044715 * (x * x * x))))


def _softmax(x: np.ndarray, axis: int = -1) -> np.ndarray:
    shifted = x - np.max(x, axis=axis, keepdims=True)
    exps = np.exp(shifted)
    return exps / np.sum(exps, axis=axis, keepdims=True)


def _transformer_block(
    x: np.ndarray,
    weights: Dict[str, np.ndarray],
    prefix: str,
    num_heads: int = 8,
    causal_mask: Optional[np.ndarray] = None,
) -> np.ndarray:
    seq_len, hidden = x.shape
    head_dim = hidden // num_heads
    scale = 1.0 / math.sqrt(head_dim)

    h = _layer_norm(
        x,
        weights[f"{prefix}.layer_norm1.weight"],
        weights[f"{prefix}.layer_norm1.bias"],
    )
    q = h @ weights[f"{prefix}.self_attn.q_proj.weight"].T + weights[f"{prefix}.self_attn.q_proj.bias"]
    k = h @ weights[f"{prefix}.self_attn.k_proj.weight"].T + weights[f"{prefix}.self_attn.k_proj.bias"]
    v = h @ weights[f"{prefix}.self_attn.v_proj.weight"].T + weights[f"{prefix}.self_attn.v_proj.bias"]

    q = q.reshape(seq_len, num_heads, head_dim).transpose(1, 0, 2)
    k = k.reshape(seq_len, num_heads, head_dim).transpose(1, 0, 2)
    v = v.reshape(seq_len, num_heads, head_dim).transpose(1, 0, 2)

    scores = (q @ k.transpose(0, 2, 1)) * scale
    if causal_mask is not None:
        scores = scores + causal_mask
    probs = _softmax(scores, axis=-1)

    attn_out = (probs @ v).transpose(1, 0, 2).reshape(seq_len, hidden)
    x = x + (
        attn_out @ weights[f"{prefix}.self_attn.out_proj.weight"].T
        + weights[f"{prefix}.self_attn.out_proj.bias"]
    )

    h2 = _layer_norm(
        x,
        weights[f"{prefix}.layer_norm2.weight"],
        weights[f"{prefix}.layer_norm2.bias"],
    )
    fc1 = _gelu(h2 @ weights[f"{prefix}.mlp.fc1.weight"].T + weights[f"{prefix}.mlp.fc1.bias"])
    fc2 = fc1 @ weights[f"{prefix}.mlp.fc2.weight"].T + weights[f"{prefix}.mlp.fc2.bias"]
    return x + fc2


def _preprocess_clip_image(img: Image.Image) -> np.ndarray:
    w, h = img.size
    if w < h:
        new_w, new_h = 224, int(round(224 * h / w))
    else:
        new_h, new_w = 224, int(round(224 * w / h))
    resized = img.resize((new_w, new_h), Image.Resampling.BICUBIC)
    left = (new_w - 224) // 2
    top = (new_h - 224) // 2
    cropped = resized.crop((left, top, left + 224, top + 224))

    arr = np.asarray(cropped, dtype=np.float32) / 255.0  # (224, 224, 3)
    arr = (arr - CLIP_MEAN) / CLIP_STD
    return arr.transpose(2, 0, 1)  # (3, 224, 224)


def _encode_image_numpy(img: Image.Image, vw: Dict[str, np.ndarray]) -> np.ndarray:
    chw = _preprocess_clip_image(img)  # (3, 224, 224)
    # Extraer parches 16x16 -> (196, 768) equivalente exacto a Conv2d(3, 512, 16, 16)
    patches = chw.reshape(3, 14, 16, 14, 16).transpose(1, 3, 0, 2, 4).reshape(196, 768)
    patch_w = vw["vision_model.embeddings.patch_embedding.weight"].reshape(512, 768)
    patch_emb = patches @ patch_w.T  # (196, 512)

    cls_tok = vw["vision_model.embeddings.class_embedding"].reshape(1, 512)
    x = np.concatenate([cls_tok, patch_emb], axis=0)  # (197, 512)
    x = x + vw["vision_model.embeddings.position_embedding.weight"]
    x = _layer_norm(
        x,
        vw["vision_model.pre_layrnorm.weight"],
        vw["vision_model.pre_layrnorm.bias"],
    )

    for layer_idx in range(12):
        x = _transformer_block(x, vw, f"vision_model.encoder.layers.{layer_idx}")

    pooled = _layer_norm(
        x[0:1],
        vw["vision_model.post_layernorm.weight"],
        vw["vision_model.post_layernorm.bias"],
    )
    feat = pooled @ vw["visual_projection.weight"].T  # (1, 512)
    feat = feat / np.linalg.norm(feat, axis=-1, keepdims=True)
    return feat


def _encode_text_numpy(
    ids: List[int], all_weights: Dict[str, np.ndarray]
) -> np.ndarray:
    ids_trunc = ids[:77]
    seq_len = len(ids_trunc)
    tok_emb = all_weights["text_model.embeddings.token_embedding.weight"][ids_trunc]
    pos_emb = all_weights["text_model.embeddings.position_embedding.weight"][:seq_len]
    x = tok_emb + pos_emb

    causal = np.triu(np.full((seq_len, seq_len), -1e9, dtype=np.float32), k=1)
    for layer_idx in range(6):
        x = _transformer_block(
            x,
            all_weights,
            f"text_model.encoder.layers.{layer_idx}",
            causal_mask=causal,
        )

    eos_idx = int(np.argmax(ids_trunc))
    pooled = _layer_norm(
        x[eos_idx : eos_idx + 1],
        all_weights["text_model.final_layer_norm.weight"],
        all_weights["text_model.final_layer_norm.bias"],
    )
    feat = pooled @ all_weights["text_projection.weight"].T  # (1, 512)
    feat = feat / np.linalg.norm(feat, axis=-1, keepdims=True)
    return feat


def load_trashnet_model() -> bool:
    """
    Carga los 304 tensores de TinyCLIP directamente con `safetensors` + `numpy` +
    `tokenizers` (sin depender de DLLs no firmadas de PyTorch como `shm.dll`).
    """
    global _vision_weights, _text_embeddings, _logit_scale
    if _vision_weights is not None and _text_embeddings is not None:
        return True

    with _model_lock:
        if _vision_weights is not None and _text_embeddings is not None:
            return True
        try:
            import os
            from huggingface_hub import snapshot_download  # type: ignore
            from safetensors import safe_open  # type: ignore
            from tokenizers import Tokenizer  # type: ignore

            logger.info("Cargando modelo Open-Set %s (motor NumPy/Safetensors)...", HF_MODEL_ID)
            try:
                snap_dir = snapshot_download(
                    HF_MODEL_ID,
                    local_files_only=True,
                    allow_patterns=["model.safetensors", "tokenizer.json", "config.json"],
                )
            except Exception:
                snap_dir = snapshot_download(
                    HF_MODEL_ID,
                    allow_patterns=["model.safetensors", "tokenizer.json", "config.json"],
                )

            all_tensors: Dict[str, np.ndarray] = {}
            with safe_open(
                os.path.join(snap_dir, "model.safetensors"), framework="numpy"
            ) as sf:
                for key in sf.keys():
                    all_tensors[key] = sf.get_tensor(key).astype(np.float32)

            tokenizer = Tokenizer.from_file(os.path.join(snap_dir, "tokenizer.json"))
            _logit_scale = float(np.exp(all_tensors["logit_scale"]).item())

            pooled_vectors = []
            for _cat_key, prompts in OPEN_SET_PROMPTS:
                prompt_vecs = [
                    _encode_text_numpy(tokenizer.encode(p).ids, all_tensors)
                    for p in prompts
                ]
                mean_vec = np.mean(np.concatenate(prompt_vecs, axis=0), axis=0, keepdims=True)
                mean_vec = mean_vec / np.linalg.norm(mean_vec, axis=-1, keepdims=True)
                pooled_vectors.append(mean_vec)

            _text_embeddings = np.concatenate(pooled_vectors, axis=0)

            # Conservar únicamente los pesos visuales en memoria (~155 MB RAM)
            _vision_weights = {
                k: v
                for k, v in all_tensors.items()
                if k.startswith("vision_model.") or k.startswith("visual_projection.")
            }
            logger.info("Modelo Open-Set %s listo en memoria (NumPy Engine).", HF_MODEL_ID)
            return True
        except Exception as exc:
            logger.warning("No se pudo cargar %s: %s", HF_MODEL_ID, exc)
            return False


def is_trashnet_loaded() -> bool:
    return _vision_weights is not None and _text_embeddings is not None


def evaluate_optical_quality(img: Image.Image) -> Tuple[str, float, float]:
    gray = img.convert("L").resize((256, 256))
    stat = ImageStat.Stat(gray)
    mean_luma = stat.mean[0]
    std_contrast = stat.stddev[0]

    edges = gray.filter(ImageFilter.FIND_EDGES)
    edge_stat = ImageStat.Stat(edges)
    edge_std = edge_stat.stddev[0]

    brightness_score = round(min(max((mean_luma / 255.0) * 100.0, 0.0), 100.0), 1)
    sharpness_score = round(
        min(max(((edge_std * 1.6 + std_contrast * 0.7) / 70.0) * 100.0, 0.0), 100.0),
        1,
    )

    if brightness_score < 13.0 or (brightness_score > 98.5 and std_contrast < 5.0):
        return "OPACA_O_BAJA_LUZ", brightness_score, sharpness_score
    if sharpness_score < 8.5 and std_contrast < 10.0:
        return "DESENFOCADA", brightness_score, sharpness_score
    return "OPTIMA", brightness_score, sharpness_score


def map_open_set_label(raw_label: str, confidence: float, non_waste_sum: float) -> Dict:
    label = raw_label.lower().strip()

    non_waste_descriptions = {
        "non_waste_footwear": (
            "Producto no apto (Calzado / Indumentaria)",
            "El modelo detectó calzado, cuero o vestimenta. No es un envase reciclable admitido por la estación PECOX.",
        ),
        "non_waste_person": (
            "Objeto no apto (Persona detectada)",
            "Se detectaron personas en la fotografía. Enfoca únicamente un envase limpio dentro del recuadro.",
        ),
        "non_waste_landscape": (
            "Objeto no apto (Paisaje / Escena exterior)",
            "Se detectó un paisaje o entorno sin ningún envase reciclable en primer plano.",
        ),
        "non_waste_living_food": (
            "Objeto no apto (Orgánico / Ser vivo)",
            "Se detectaron alimentos, plantas o animales. La estación recibe únicamente botellas plásticas PET de 500 ml vacías.",
        ),
        "non_waste_object": (
            "Producto no apto (Artículo no reciclable)",
            "Este objeto no corresponde a ningún envase reciclable admitido en el estándar operativo PECOX.",
        ),
    }

    if label in non_waste_descriptions:
        title, rec = non_waste_descriptions[label]
        return {
            "raw_label": "no_apto",
            "detected_material": title,
            "is_pet_500ml": False,
            "accepted_by_station": False,
            "recommendation": rec,
        }

    if confidence < 0.45 or non_waste_sum >= 0.38:
        return {
            "raw_label": "no_apto",
            "detected_material": "Objeto no reconocido como envase apto",
            "is_pet_500ml": False,
            "accepted_by_station": False,
            "recommendation": (
                "La imagen no presenta similitud suficiente con ninguno de los envases "
                "reciclables admitidos (PET, vidrio, metal, papel o cartón)."
            ),
        }

    if label == "plastic_pet":
        if confidence < 0.52:
            return {
                "raw_label": "no_apto",
                "detected_material": "Envase dudoso · Certeza insuficiente",
                "is_pet_500ml": False,
                "accepted_by_station": False,
                "recommendation": (
                    "No se alcanzó el umbral mínimo de certeza para validar que sea una "
                    "botella PET de 500 ml. Toma la foto más cerca y sin otros objetos detrás."
                ),
            }
        return {
            "raw_label": "plastic",
            "detected_material": "Plástico PET (Tipo 1)",
            "is_pet_500ml": True,
            "accepted_by_station": True,
            "recommendation": (
                "Botella plástica PET aceptada por la estación PECOX (ficha MAT-PET-01). "
                "Vacía todo el líquido que quede dentro y entrégala limpia en la estación."
            ),
        }

    if label == "other_plastic":
        return {
            "raw_label": "other_plastic",
            "detected_material": "Otro Plástico (No es botella PET)",
            "is_pet_500ml": False,
            "accepted_by_station": False,
            "recommendation": (
                "Se identificó un artículo plástico distinto a una botella PET de bebida. "
                "La estación solo admite botellas PET de 500 ml."
            ),
        }

    if label == "glass":
        return {
            "raw_label": "glass",
            "detected_material": "Envase de Vidrio",
            "is_pet_500ml": False,
            "accepted_by_station": False,
            "recommendation": (
                "El modelo ML identificó VIDRIO. Aunque es reciclable, la estación "
                "inteligente PECOX recibe exclusivamente botellas plásticas PET de 500 ml."
            ),
        }

    if label == "metal":
        return {
            "raw_label": "metal",
            "detected_material": "Metal / Lata de Aluminio",
            "is_pet_500ml": False,
            "accepted_by_station": False,
            "recommendation": (
                "El modelo ML identificó METAL / ALUMINIO. Es reciclable en acopio de metales, "
                "pero no lo introduzcas en la compuerta PET de la estación."
            ),
        }

    if label == "cardboard":
        return {
            "raw_label": "cardboard",
            "detected_material": "Cartón Reciclable",
            "is_pet_500ml": False,
            "accepted_by_station": False,
            "recommendation": (
                "El modelo ML identificó CARTÓN. Es reciclable limpio y seco en contenedores "
                "de cartón, pero no debe ingresarse en la compuerta PET de la estación."
            ),
        }

    if label == "paper":
        return {
            "raw_label": "paper",
            "detected_material": "Papel Seco Reciclable",
            "is_pet_500ml": False,
            "accepted_by_station": False,
            "recommendation": (
                "El modelo ML identificó PAPEL. Deposítalo limpio y seco en acopio de papel; "
                "la estación física actual solo procesa botellas PET de 500 ml."
            ),
        }

    return {
        "raw_label": "no_apto",
        "detected_material": "Producto no apto para estación PECOX",
        "is_pet_500ml": False,
        "accepted_by_station": False,
        "recommendation": "Este objeto no cumple con los criterios de la ficha técnica MAT-PET-01.",
    }


def _run_open_set_sync(img: Image.Image) -> Optional[Tuple[str, float, float, str]]:
    if not load_trashnet_model() or _vision_weights is None or _text_embeddings is None:
        return None
    try:
        image_features = _encode_image_numpy(img, _vision_weights)
        logits = (image_features @ _text_embeddings.T)[0] * _logit_scale
        probs = _softmax(logits, axis=-1)

        idx = int(np.argmax(probs))
        raw_label = OPEN_SET_PROMPTS[idx][0]
        score = float(probs[idx])
        non_waste_sum = float(probs[6:].sum())

        return (
            raw_label,
            score,
            non_waste_sum,
            f"Open-Set Vision-Language · {HF_MODEL_ID}",
        )
    except Exception as exc:
        logger.error("Error durante inferencia Open-Set CLIP: %s", exc)
        return None


async def _predict_with_hf(img: Image.Image) -> Optional[Tuple[str, float, float, str]]:
    return await asyncio.to_thread(_run_open_set_sync, img)


async def classify_waste(
    req: WasteClassificationRequest,
) -> WasteClassificationResponse:
    if req.preset_scenario == "opaque":
        return WasteClassificationResponse(
            image_quality="OPACA_O_BAJA_LUZ",
            brightness_score=11.4,
            sharpness_score=7.2,
            raw_label="unknown",
            detected_material="Calidad insuficiente para clasificar",
            confidence=0.41,
            is_pet_500ml=False,
            accepted_by_station=False,
            recommendation=(
                "La imagen presenta baja iluminación o lente opaco. Limpia la cámara, "
                "busca una zona iluminada y centra un solo envase en el recuadro."
            ),
            model_used=f"Filtro Óptico + {HF_MODEL_ID}",
        )

    if req.preset_scenario == "glass":
        mapped = map_open_set_label("glass", 0.952, 0.01)
        return WasteClassificationResponse(
            image_quality="OPTIMA",
            brightness_score=84.5,
            sharpness_score=89.0,
            confidence=0.952,
            model_used=f"Open-Set Vision-Language · {HF_MODEL_ID}",
            **mapped,
        )

    if req.preset_scenario == "pet":
        mapped = map_open_set_label("plastic_pet", 0.964, 0.01)
        return WasteClassificationResponse(
            image_quality="OPTIMA",
            brightness_score=88.2,
            sharpness_score=92.5,
            confidence=0.964,
            model_used=f"Open-Set Vision-Language · {HF_MODEL_ID}",
            **mapped,
        )

    if req.image_base64:
        try:
            clean_b64 = req.image_base64.split(",")[-1]
            raw_bytes = base64.b64decode(clean_b64)
            img = Image.open(io.BytesIO(raw_bytes)).convert("RGB")
            quality, brightness, sharpness = evaluate_optical_quality(img)

            if quality != "OPTIMA":
                return WasteClassificationResponse(
                    image_quality=quality,
                    brightness_score=brightness,
                    sharpness_score=sharpness,
                    raw_label="unknown",
                    detected_material="Imagen opaca o desenfocada",
                    confidence=0.42,
                    is_pet_500ml=False,
                    accepted_by_station=False,
                    recommendation=(
                        "El filtro óptico detectó baja nitidez o poca luz antes de ejecutar "
                        "el clasificador neuronal. Acerca el envase y evita sombras fuertes."
                    ),
                    model_used=f"Filtro Óptico Pillow + {HF_MODEL_ID}",
                )

            hf_result = await _predict_with_hf(img)
            if hf_result is None:
                return WasteClassificationResponse(
                    image_quality="OPTIMA",
                    brightness_score=brightness,
                    sharpness_score=sharpness,
                    raw_label="no_apto",
                    detected_material="Servicio de clasificación no disponible",
                    confidence=0.0,
                    is_pet_500ml=False,
                    accepted_by_station=False,
                    recommendation=(
                        "El motor neuronal aún está iniciando. Espera unos segundos y vuelve a intentarlo."
                    ),
                    model_used=HF_MODEL_ID,
                )

            raw_label, score, non_waste_sum, model_name = hf_result
            mapped = map_open_set_label(raw_label, score, non_waste_sum)
            return WasteClassificationResponse(
                image_quality="OPTIMA",
                brightness_score=brightness,
                sharpness_score=sharpness,
                confidence=round(score, 3),
                model_used=model_name,
                **mapped,
            )
        except Exception as exc:
            logger.error("Error procesando imagen Base64: %s", exc)
            return WasteClassificationResponse(
                image_quality="OPACA_O_BAJA_LUZ",
                brightness_score=0.0,
                sharpness_score=0.0,
                raw_label="no_apto",
                detected_material="Formato de imagen no reconocido",
                confidence=0.0,
                is_pet_500ml=False,
                accepted_by_station=False,
                recommendation="No se pudo leer la imagen enviada. Intenta con otra fotografía clara del envase.",
                model_used=HF_MODEL_ID,
            )

    return WasteClassificationResponse(
        image_quality="OPACA_O_BAJA_LUZ",
        brightness_score=0.0,
        sharpness_score=0.0,
        raw_label="no_apto",
        detected_material="Ninguna imagen recibida",
        confidence=0.0,
        is_pet_500ml=False,
        accepted_by_station=False,
        recommendation="Captura o selecciona una foto clara del envase para evaluarlo.",
        model_used=HF_MODEL_ID,
    )
