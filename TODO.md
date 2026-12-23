external repo must be changed in these places when needed:
- `.github/workflows/docker-image.yml`
- submodule name and origin url
- `Dockerfile` `SOURCE_DIR_NAME`
- `justfile` `space`, then `just upgrade`
- `gpu_model.py` `MODEL`
- `README.md`
- remomve hardcode from `/v1/audio/transcriptions` endpoint
