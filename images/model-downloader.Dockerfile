# syntax=docker/dockerfile:1

# Minimal image for the base-model import and dataset staging Jobs. It provides
# python3 and huggingface_hub, so the Job does not pip install at start. The pin
# matches the fallback install in the runner (huggingface-hub[hf_xet]==0.34.4).
# Referenced by BACKEND_NEMO_FINETUNE_MODEL_DOWNLOADER_IMAGE (see nemo_finetune/api.md).
#
#   docker build -f images/model-downloader.Dockerfile \
#     -t <registry>/model-downloader:<tag> images

ARG PYTHON_IMAGE=python:3.12.11-slim-bookworm
FROM ${PYTHON_IMAGE}

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1

RUN pip install "huggingface-hub[hf_xet]==0.34.4" \
 && python3 -c "from huggingface_hub import snapshot_download; print('ok')"

WORKDIR /tmp

CMD ["python3", "-c", "from huggingface_hub import snapshot_download; print('ok')"]
