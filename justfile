# https://github.com/casey/just
set dotenv-load
set shell := ["powershell.exe", "-NoLogo", "-Command"]

image := "stt_ukrainian_docker"
# the API container finds the app by this name in this network, see the justfile of stt_ukrainian_api
container := "stt_ukrainian_gradio"
network := "stt_ukrainian"
# the submodule with the code of the app
space := "w2v-bert-uk-v6"
# the lock files are for the Python version and the system of the image
compile := "uv pip compile --upgrade --python-version 3.14 --python-platform x86_64-manylinux_2_40 --only-binary :all: --no-annotate --quiet --no-config --custom-compile-command 'just upgrade' " + space + "/requirements.txt"
# the models, the packages and the uv cache stay here between containers. It is the folder next to the repository
data := env("STT_DATA_DIR", replace(parent_directory(justfile_directory()), "\\", "/") + "/stt_data")
port := env("GRADIO_SERVER_PORT", "7860")

# A new clone has no code of the app. An update of a filled submodule would drop a commit that is not committed here yet
_space:
    if (-not (Test-Path {{space}}/app.py)) { git submodule update --init {{space}} }

# Take the newest commit of the app and the newest package versions. Then build and test the image before you commit them
upgrade:
    git submodule update --init --remote {{space}}
    {{compile}} -o requirements-cpu.lock
    {{compile}} requirements-gpu.txt -o requirements-gpu.lock

# Build the image with wslc. Each build takes the newest uv image
build: _space
    wslc build --pull -t {{image}} .

# Start the app on the CPU in the background. The file .env sets the container variables when it exists
run: (_run "")

# Start the app on the NVIDIA GPU in the background
run-cuda: (_run "--gpus all")

_run gpus: _network
    New-Item -ItemType Directory -Force '{{data}}' | Out-Null; \
    $envFile = if (Test-Path .env) { @('--env-file', '.env') } else { @() }; \
    wslc run -d --name {{container}} --network {{network}} {{gpus}} @envFile \
        -e GRADIO_SERVER_PORT=7860 -p {{port}}:7860 -v '{{data}}:/data' {{image}}

_network:
    if ((wslc network list --format json | ConvertFrom-Json).Name -notcontains '{{network}}') { wslc network create {{network}} | Out-Null }

# Stop and remove the container. The data folder with the models stays
stop:
    wslc rm -f {{container}}

# Build the image and start it again on the CPU
restart: build stop run

# Build the image and start it again on the GPU
restart-cuda: build stop run-cuda

# Follow the log of the running container
logs:
    wslc logs -f {{container}}

# A shell inside the running container
shell:
    wslc exec -it {{container}} bash

# Show if the app answers: starting, healthy or unhealthy
health:
    (wslc inspect --format json {{container}} | ConvertFrom-Json).State.Health.Status

# Memory of each process in the container (the page cache is not counted)
rss:
    wslc exec {{container}} sh -c "grep -H VmRSS /proc/[0-9]*/status"

# Show available commands
help:
    @just --list
