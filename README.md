[![Stand With Ukraine](https://raw.githubusercontent.com/vshymanskyy/StandWithUkraine/main/banner-direct-single.svg)](https://stand-with-ukraine.pp.ua)
[![Made in Ukraine](https://img.shields.io/badge/made_in-Ukraine-ffd700.svg?labelColor=0057b7)](https://stand-with-ukraine.pp.ua)
[![Stand With Ukraine](https://raw.githubusercontent.com/vshymanskyy/StandWithUkraine/main/badges/StandWithUkraine.svg)](https://stand-with-ukraine.pp.ua)
[![Russian Warship Go Fuck Yourself](https://raw.githubusercontent.com/vshymanskyy/StandWithUkraine/main/badges/RussianWarship.svg)](https://stand-with-ukraine.pp.ua)

# THIS PROJECT MOVED TO [HA-UKRAINIAN-STT](https://github.com/ALERTua/ha-ukrainian-stt)

> [!WARNING]
> THIS PROJECT IS ARCHIVED AND GETS NO MORE UPDATES. USE [HA-UKRAINIAN-STT](https://github.com/ALERTua/ha-ukrainian-stt) INSTEAD. READ THE [MIGRATION GUIDE](https://github.com/ALERTua/ha-ukrainian-stt/blob/main/docs/migrating-from-the-two-containers.md).
>
> The new server runs the same w2v-bert-v6 model. It replaces this container and the API container of stt-ukrainian-api with one container. It has its own web page (`WEB_UI=1`), an OpenAI API, and a Wyoming server for Home Assistant.


## Docker container for Ukrainian Speech to Text inference Gradio app

Repository: https://github.com/ALERTua/stt_ukrainian_docker

GitHub Docker Registry: https://github.com/ALERTua/stt_ukrainian_docker/pkgs/container/stt_ukrainian_docker

Docker Hub: https://hub.docker.com/r/alertua/stt_ukrainian_docker


### Description

Docker image for a gradio app that produces text from Ukrainian speech.

Used with https://github.com/ALERTua/stt-ukrainian-api to provide an OpenAI STT API endpoint to use it with Home Assistant.

I'll try to base this image on the most modern and effective SST model.
This image is currently based on the Space [Yehor/w2v-bert-uk-v6](https://huggingface.co/spaces/Yehor/w2v-bert-uk-v6).
The Space runs the model [speech-uk/w2v-bert-v6](https://huggingface.co/speech-uk/w2v-bert-v6), which recognizes Ukrainian.

If the container has an NVIDIA GPU, the full model runs on the GPU. Without a GPU, the smaller int8 model runs on the CPU.
Both give the same accuracy. To give the GPU to the container, add `--gpus all` to `docker run`, or uncomment the `deploy` block of the compose file.


### Deployment

The best way is to use the [docker-compose.yml](https://github.com/ALERTua/stt_ukrainian_docker/blob/main/docker-compose.yml)

Or run directly with Docker:
```bash
docker run -d \
  -p 7860:7860 \
  -v ./docker_volumes/stt/data:/data \
  --name stt_ukrainian \
  ghcr.io/alertua/stt_ukrainian_docker:latest
```

Image tags: `latest` is the newest release, and `edge` is the newest commit of `main`.


#### Gradio Web UI

You can access the Gradio Web UI at `http://{container_ip}:7860`


### /data volume structure
After the first run the data directory will look like this:

- `.cache` - contains models downloaded from HuggingFace Hub. ~1.2GB on the CPU, ~1.8GB on a GPU
- `uv_cache` - cache for installing prerequisites
- `venv` - working environment. A GPU adds ~5GB for PyTorch


### Resources usage
- on the CPU: ~2.1 GiB of RAM
- on a GPU: ~2.3 GiB of RAM and ~2 GB of GPU memory


### Things to do that I have no knowledge on (help appreciated)

- [ ] Make this use less RAM


### Things to do that depend on the author's code

- [ ] dummy


### Caveats

- The first start is slow as the models are downloaded and the prerequisites get installed.

### Overriding Packages (e.g., for older/newer GPUs)

If you need to override packages (like PyTorch for a GPU the default build
does not support):

1. Copy [`user_requirements.txt.example`](user_requirements.txt.example) into
   your data volume as `user_requirements.txt` and uncomment the section you
   need (there are examples for GTX 10xx / RTX 50xx / CPU-only inside).

2. Run the container with two environment variables — `UV_OVERRIDE` is the
   path to the file **inside the container**, `UV_EXTRA_INDEX_URL` points to
   the PyTorch wheel index matching your CUDA build:
   ```bash
   docker run \
     -v ./docker_volumes/stt/data:/data \
     -e UV_OVERRIDE=/data/user_requirements.txt \
     -e UV_EXTRA_INDEX_URL=https://download.pytorch.org/whl/cu126 \
     -p 7860:7860 \
     ghcr.io/alertua/stt_ukrainian_docker:latest
   ```

Without an override, the container installs the exact versions from
`requirements-cpu.lock` or `requirements-gpu.lock` of the image. With an
override, uv resolves `requirements.txt` again, and every version pin in your
file overrides the corresponding pin. Packages are installed once, with no
reinstall churn on restarts. If the file is missing, the container logs a
warning and starts with the versions of the image.

### uv cache (`UV_CACHE_DIR`)

`UV_CACHE_DIR` is the uv download cache directory **inside the container**.
It defaults to `/data/uv_cache`, i.e. it lives in the data volume and
survives container re-creation — no extra configuration needed.

To share one uv cache between several containers/projects, bind a host
directory over the default location:

```yaml
    volumes:
      - /path/to/shared/uv_cache:/data/uv_cache
```
