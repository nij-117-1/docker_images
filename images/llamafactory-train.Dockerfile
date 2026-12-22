# syntax=docker/dockerfile:1

# Training image for LoRA SFT jobs with the "llamafactory" engine (CUDA only).
#
# The training Job runs `bash -c '<setup> && exec /tmp/llamafactory-venv/bin/python ...'`.
# The setup step is skipped when /tmp/llamafactory-venv/bin/llamafactory-cli already
# exists, so the venv is baked in at that exact path and the Job starts without
# installing anything. The pins match LLAMAFACTORY_RUNTIME_SETUP in
# nemo_finetune/kubernetes_runner.py.
#
#   docker build -f images/llamafactory-train.Dockerfile \
#     -t <registry>/llamafactory-train:<tag> images
#
# Full python image: the NVIDIA pods drop all Linux capabilities and cannot run
# apt, so the image must already contain python3, the venv module and a compiler.

ARG PYTHON_IMAGE=python:3.12.11-bookworm
FROM ${PYTHON_IMAGE}

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1

RUN python3 -m venv /tmp/llamafactory-venv \
 && /tmp/llamafactory-venv/bin/pip install \
      torch==2.11.0 torchvision==0.26.0 torchaudio==2.11.0 \
      transformers==5.6.0 llamafactory==0.9.5 \
      --index-url https://download.pytorch.org/whl/cu130 \
      --extra-index-url https://pypi.org/simple

WORKDIR /tmp

CMD ["/tmp/llamafactory-venv/bin/llamafactory-cli", "--help"]
