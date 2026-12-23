#!/usr/bin/env bash
set -e

if [[ ! -d "$UV_PROJECT_ENVIRONMENT" ]]; then
  uv venv "$UV_PROJECT_ENVIRONMENT"
fi
source "$UV_PROJECT_ENVIRONMENT"/bin/activate

# UV_OVERRIDE is read by uv natively: version pins in that file override
# requirements.txt pins during resolution (see README "Overriding Packages")
if [[ -n "${UV_OVERRIDE}" && ! -f "${UV_OVERRIDE}" ]]; then
  echo "WARNING: UV_OVERRIDE file not found: ${UV_OVERRIDE} - ignoring"
  unset UV_OVERRIDE
fi

cd "$APP_DIR"
# the NVIDIA GPU of the container: a device of WSL2 or of Linux
if [[ -e /dev/dxg || -e /dev/nvidiactl ]]; then
  LOCK=requirements-gpu.lock
  REQUIREMENTS=(-r requirements.txt -r requirements-gpu.txt)
else
  LOCK=requirements-cpu.lock
  REQUIREMENTS=(-r requirements.txt)
fi
# the lock file has the versions that this image was tested with. An override needs a new resolution,
# because another PyTorch also needs other versions of its own dependencies
if [[ -z "${UV_OVERRIDE}" ]]; then
  REQUIREMENTS=(-r "$LOCK")
fi
uv pip install "${REQUIREMENTS[@]}"
exec uv run --no-config entrypoint.py
