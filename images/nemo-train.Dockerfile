# syntax=docker/dockerfile:1

# Training image for LoRA SFT jobs with the "nemo_automodel" engine (CUDA only).
# The same venv is also used by the registry export Job (MODEL_EXPORT_ENTRYPOINT
# runs through automodel_command), so this image covers training and merge exports
# until a separate export image is wired in (see nemo-export.Dockerfile).
#
# The venv is baked in at /tmp/automodel-venv, which is the path that
# AUTOMODEL_RUNTIME_SETUP checks, so the setup step is skipped at Job start. The
# pins match AUTOMODEL_RUNTIME_SETUP in nemo_finetune/kubernetes_runner.py.
#
#   docker build -f images/nemo-train.Dockerfile \
#     -t <registry>/nemo-train:<tag> images

ARG PYTHON_IMAGE=python:3.12.11-bookworm
FROM ${PYTHON_IMAGE}

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1

RUN python3 -m venv /tmp/automodel-venv \
 && /tmp/automodel-venv/bin/pip install \
      torch==2.11.0 torchvision==0.26.0 \
      nemo-automodel==0.7.0 peft==0.22.0 \
      --index-url https://download.pytorch.org/whl/cu130 \
      --extra-index-url https://pypi.org/simple \
 && test -x /tmp/automodel-venv/bin/automodel

WORKDIR /tmp

CMD ["/tmp/automodel-venv/bin/automodel", "--help"]
