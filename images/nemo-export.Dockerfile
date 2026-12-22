# syntax=docker/dockerfile:1

# CPU-only image for the registry export Job: merges a LoRA adapter into its base
# model (MODEL_EXPORT_ENTRYPOINT in nemo_finetune/kubernetes_runner.py) and writes
# the merged model to the registry PVC. It needs no GPU, so it uses CPU torch wheels.
#
# The export script imports torch, peft, safetensors and transformers. The versions
# are the same as the Automodel training runtime (transformers 5.18.0, peft 0.22.0,
# torch 2.11.0), so merged weights match what was trained.
#
# The venv is at /tmp/automodel-venv, the path the runner uses, so the same runtime
# setup check is skipped.
#
#   docker build -f images/nemo-export.Dockerfile \
#     -t <registry>/nemo-export:<tag> images

ARG PYTHON_IMAGE=python:3.12.11-slim-bookworm
FROM ${PYTHON_IMAGE}

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1

RUN python3 -m venv /tmp/automodel-venv \
 && /tmp/automodel-venv/bin/pip install \
      torch==2.11.0 torchvision==0.26.0 \
      --index-url https://download.pytorch.org/whl/cpu \
 && /tmp/automodel-venv/bin/pip install \
      transformers==5.18.0 peft==0.22.0 safetensors \
      --extra-index-url https://pypi.org/simple

WORKDIR /tmp

CMD ["/tmp/automodel-venv/bin/python", "-c", "import torch, peft, transformers, safetensors; print('ok')"]
