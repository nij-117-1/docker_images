# docker_images

Container images for the AI Studio fine-tuning stack. Each image is built from
`images/<name>.Dockerfile` by `.github/workflows/build-ghcr.yml` and pushed to GHCR:

| Image | Purpose |
| --- | --- |
| `ghcr.io/<owner>/llamafactory-train` | LoRA SFT training with the LLaMA-Factory engine (CUDA) |
| `ghcr.io/<owner>/nemo-train` | LoRA SFT training with NeMo Automodel (CUDA) |
| `ghcr.io/<owner>/nemo-export` | CPU image that merges a LoRA adapter into its base model |
| `ghcr.io/<owner>/model-downloader` | Hugging Face model import and dataset staging Jobs |
| `ghcr.io/<owner>/vision-train` | Vision Studio training Jobs: Ultralytics YOLO, RT-DETR and RF-DETR (CUDA) |

Each image is tagged `latest` and with the commit SHA. Versions are pinned to
those used by `nemo_finetune/kubernetes_runner.py` in the backend.

Local build (needs Docker):

```bash
docker build -f images/nemo-train.Dockerfile -t nemo-train images
```
