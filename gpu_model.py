"""The full w2v-bert-v6 on an NVIDIA GPU, in place of the int8 model that the app of the Space runs on the CPU."""

import os

import numpy as np
import onnxruntime

MODEL = "speech-uk/w2v-bert-v6"


class GpuSession:
    """The one method of onnxruntime.InferenceSession that the app calls, answered by PyTorch."""

    def __init__(self) -> None:
        import torch  # noqa: PLC0415 the packages are installed only where a GPU is present
        from transformers import AutoModelForCTC  # noqa: PLC0415

        if not torch.cuda.is_available():
            raise RuntimeError("PyTorch cannot use this GPU")
        self._torch = torch
        self._dtype = torch.bfloat16 if torch.cuda.is_bf16_supported(including_emulation=False) else torch.float32
        self._model = AutoModelForCTC.from_pretrained(MODEL, dtype=self._dtype).to("cuda").eval()
        # one second of silence: a GPU that this build of PyTorch does not support fails here and not in a request
        self.run(None, {"input_features": np.zeros((1, 50, 160), np.float32)})
        print(f"Acoustic model: {MODEL} on {torch.cuda.get_device_name()}, {self._dtype}")

    def run(self, _outputs: None, inputs: dict[str, np.ndarray]) -> list[np.ndarray]:
        features = self._torch.from_numpy(inputs["input_features"]).to("cuda", self._dtype)
        with self._torch.inference_mode():
            return [self._model(features).logits.float().cpu().numpy()]


def use_gpu_if_present() -> None:
    """Call it before the import of the app: the app loads its model during the import."""
    try:
        session = GpuSession()
    except Exception as error:  # noqa: BLE001 without a working GPU the app runs on the CPU
        print(f"The model runs on the CPU: {error}")
        return
    os.environ["ASR_ONNX"] = "replaced by gpu_model.py"  # else the app downloads the int8 model
    onnxruntime.InferenceSession = lambda *_args, **_options: session
