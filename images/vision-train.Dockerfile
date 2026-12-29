# syntax=docker/dockerfile:1

# Training image for Vision Studio Kubernetes training Jobs (YOLO, RT-DETR and
# RF-DETR, CUDA). Source: AI_Studio_v2/v2/vision-studio/backend/vision/kube.py.
#
# The Job runs `pip install ultralytics ...` and swaps opencv on every start. This
# image bakes that environment in, so the Job only runs train_runner.py. The pins
# match backend/uv.lock (ultralytics 8.4.128, rfdetr 1.9.4,
# opencv-python-headless 5.0.0.93, torch 2.13.0 with CUDA 13.0 wheels).
#
# The venv is at /opt/vision-venv and is first on PATH. The job installs a package
# only when it cannot be imported, so with this image it installs nothing.
# RF-DETR needs its `train` extra (PyTorch Lightning, torchmetrics, pycocotools).
#
#   docker build -f images/vision-train.Dockerfile \
#     -t <registry>/vision-train:<tag> images
#
# Full python image: the GPU pods may drop Linux capabilities and cannot run apt
# at start, so the native libraries OpenCV needs are installed at build time.

ARG PYTHON_IMAGE=python:3.12.11-bookworm
FROM ${PYTHON_IMAGE}

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    VIRTUAL_ENV=/opt/vision-venv \
    PATH="/opt/vision-venv/bin:${PATH}"

# Same native libraries as backend/Dockerfile for opencv-python-headless.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      libgl1 \
      libglib2.0-0 \
      libsm6 \
      libxext6 \
      libxrender1 \
      libxcb1 \
 && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/vision-venv \
 && pip install \
      torch==2.13.0 torchvision==0.28.0 \
      --index-url https://download.pytorch.org/whl/cu130 \
      --extra-index-url https://pypi.org/simple \
 && pip install \
      ultralytics==8.4.128 'rfdetr[train,loggers]==1.9.4' \
      --extra-index-url https://pypi.org/simple \
 && pip uninstall -y opencv-python \
 && pip install --force-reinstall --no-deps opencv-python-headless==5.0.0.93 \
 && python -c "import torch, torchvision, ultralytics, rfdetr, pytorch_lightning, cv2; \
print('torch', torch.__version__, 'cuda', torch.version.cuda); \
print('ultralytics', ultralytics.__version__); print('opencv', cv2.__version__)"

WORKDIR /tmp

# The runner script is mounted from a ConfigMap at /runner by kube.py, so it is not baked in.
CMD ["python", "-c", "import ultralytics, rfdetr; print('ok')"]
