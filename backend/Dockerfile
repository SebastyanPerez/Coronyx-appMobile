# Dockerfile optimizado para Railway ($5 Hobby Plan) - Backend FastAPI + Hugging Face Trash-Net
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HOME=/app/.cache/huggingface \
    PRELOAD_AI_MODEL=1

WORKDIR /app

# 1. Instalar PyTorch + Torchvision versión ligera solo CPU (~128 MB en vez de 2.5 GB con CUDA)
RUN pip install --upgrade pip && \
    pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu

# 2. Instalar resto de dependencias FastAPI + Transformers + Pillow
COPY requirements.txt .
RUN pip install -r requirements.txt

# 3. Pre-descargar únicamente los pesos limpios de prithivMLmods/Trash-Net (354.4 MB)
#    durante el build para que en Railway arranque en ~1.5 segundos sin descargas en vivo.
RUN python -c "from transformers import AutoImageProcessor, SiglipForImageClassification; AutoImageProcessor.from_pretrained('prithivMLmods/Trash-Net'); SiglipForImageClassification.from_pretrained('prithivMLmods/Trash-Net')"

# 4. Copiar código fuente del backend
COPY app ./app

EXPOSE 8000

# Railway inyecta dinámicamente la variable $PORT
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
