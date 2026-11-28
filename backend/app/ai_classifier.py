import asyncio
import base64
import gc
import io
import logging
import threading
from typing import Dict, List, Optional, Tuple
from PIL import Image, ImageFilter, ImageStat
from .schemas import WasteClassificationRequest, WasteClassificationResponse

logger = logging.getLogger("pecox.ai")

# Modelo Visión-Lenguaje Open-Set ligero (317 MB safetensors, ~160 MB RAM en inferencia)
HF_MODEL_ID = "wkcn/TinyCLIP-ViT-39M-16-Text-19M-YFCC15M"

# Conjunto abierto con Prompt Ensembling: 6 clases de materiales + 5 clases explícitas de rechazo (OOD)
OPEN_SET_PROMPTS: List[Tuple[str, List[str]]] = [
    (
        "plastic_pet",
        [
            "a disposable clear plastic PET water bottle",
            "an empty transparent plastic soda or beverage bottle with plastic cap",
            "a single-use crinkly clear plastic drink bottle",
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
            "a laptop, phone, electronics, furniture, chair, or household appliance",
        ],
    ),
]

_model_lock = threading.Lock()
_clip_processor = None
_clip_model = None
_text_embeddings = None
_logit_scale: float = 100.0


def load_trashnet_model() -> bool:
    """
    Carga TinyCLIP (Open-Set Vision-Language), pre-calcula los embeddings L2 de las
    11 categorías (envases reciclables + objetos no aptos) y libera el codificador de
    texto de la RAM para reducir el consumo de memoria casi a la mitad en Railway.
    """
    global _clip_processor, _clip_model, _text_embeddings, _logit_scale
    if _clip_model is not None and _text_embeddings is not None:
        return True

    with _model_lock:
        if _clip_model is not None and _text_embeddings is not None:
            return True
        try:
            import torch  # type: ignore
            from transformers import CLIPModel, CLIPProcessor  # type: ignore

            logger.info("Cargando modelo Open-Set %s ...", HF_MODEL_ID)
            processor = CLIPProcessor.from_pretrained(HF_MODEL_ID)
            model = CLIPModel.from_pretrained(HF_MODEL_ID, use_safetensors=True)
            model.eval()
            torch.set_num_threads(min(4, max(1, (torch.get_num_threads() or 2))))

            pooled_vectors = []
            with torch.no_grad():
                for _cat_key, prompts in OPEN_SET_PROMPTS:
                    t_inp = processor(text=prompts, return_tensors="pt", padding=True)
                    t_out = model.get_text_features(**t_inp)
                    if not isinstance(t_out, torch.Tensor):
                        t_out = (
                            t_out.pooler_output
                            if hasattr(t_out, "pooler_output")
                            else t_out[0]
                        )
                    t_out = t_out / t_out.norm(dim=-1, keepdim=True)
                    mean_vec = t_out.mean(dim=0, keepdim=True)
                    mean_vec = mean_vec / mean_vec.norm(dim=-1, keepdim=True)
                    pooled_vectors.append(mean_vec)

                _text_embeddings = torch.cat(pooled_vectors, dim=0)
                _logit_scale = float(model.logit_scale.exp().item())

            # Liberar el transformador de texto (ya pre-calculado) para ahorrar RAM
            model.text_model = None
            gc.collect()

            _clip_processor = processor
            _clip_model = model
            logger.info("Modelo Open-Set %s listo en memoria.", HF_MODEL_ID)
            return True
        except Exception as exc:
            logger.warning("No se pudo cargar %s: %s", HF_MODEL_ID, exc)
            return False


def is_trashnet_loaded() -> bool:
    return _clip_model is not None and _text_embeddings is not None


def evaluate_optical_quality(img: Image.Image) -> Tuple[str, float, float]:
    """
    Etapa 1: Filtro Óptico Anti-Fotos Opacas / Lente Cubierto.
    Permite fotos de estudio con fondo blanco mientras rechaza capturas oscuras o borrosas.
    """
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
    """
    Mapea el resultado Open-Set + compuerta de calibración OOD:
    - Si gana cualquier categoría `non_waste_*`, si `non_waste_sum >= 0.35`, o si
      `confidence < 0.45`, rechaza explícitamente como `no_apto` (NUNCA asume PET).
    """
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

    # Compuerta de seguridad de calibración: si hay duda alta o probabilidad acumulada
    # relevante de objeto no reciclable, jamás aprobar como PET.
    if confidence < 0.45 or non_waste_sum >= 0.35:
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
        if confidence < 0.55:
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
                "Vacía todo el líquido y entrégala limpia para que el sensor HX711 valide su peso (12g – 28g)."
            ),
        }

    if label == "other_plastic":
        return {
            "raw_label": "other_plastic",
            "detected_material": "Otro Plástico (No es botella PET)",
            "is_pet_500ml": False,
            "accepted_by_station": False,
            "recommendation": (
                "Se identificó un artículo plástico distinto a una botella PET de bebida "
                "(ej. bolsa, envase rígido o accesorio). La estación solo admite botellas PET de 500 ml."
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
    """Ejecuta el codificador visual de TinyCLIP contra los embeddings Open-Set."""
    if not load_trashnet_model():
        return None
    try:
        import torch  # type: ignore

        inputs = _clip_processor(images=img, return_tensors="pt")
        with torch.no_grad():
            vision_outputs = _clip_model.vision_model(
                pixel_values=inputs["pixel_values"]
            )
            pooled = vision_outputs[1]
            image_features = _clip_model.visual_projection(pooled)
            image_features = image_features / image_features.norm(dim=-1, keepdim=True)

            logits = (image_features @ _text_embeddings.T)[0] * _logit_scale
            probs = torch.nn.functional.softmax(logits, dim=-1)

            top_prob, top_idx = torch.max(probs, dim=0)
            idx = int(top_idx.item())
            raw_label = OPEN_SET_PROMPTS[idx][0]
            score = float(top_prob.item())

            # Probabilidad acumulada de todas las categorías fuera de dominio (índices 6..10)
            non_waste_sum = float(probs[6:].sum().item())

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
    # 1. Escenarios rápidos explícitos (solo si el usuario pulsa los botones de prueba guiada)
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

    # 2. Clasificación REAL de cualquier imagen subida (JPG, PNG, WEBP, cámara)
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

    # 3. Sin imagen ni escenario explícito: NUNCA asumir que es PET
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
