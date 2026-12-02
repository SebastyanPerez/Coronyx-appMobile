# Dockerfile ultraligero para Railway ($5 Hobby Plan) - FastAPI + Motor Open-Set TinyCLIP (NumPy/Safetensors)
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HOME=/app/.cache/huggingface \
    PRELOAD_AI_MODEL=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --upgrade pip && pip install -r requirements.txt

# Pre-descargar únicamente los pesos safetensors y tokenizer de TinyCLIP (317 MB, cero PyTorch)
RUN python -c "from huggingface_hub import snapshot_download; snapshot_download('wkcn/TinyCLIP-ViT-39M-16-Text-19M-YFCC15M', allow_patterns=['model.safetensors', 'tokenizer.json', 'config.json'])"

COPY app ./app

EXPOSE 8000
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
