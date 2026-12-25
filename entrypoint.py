from typing import TYPE_CHECKING

from gpu_model import use_gpu_if_present

use_gpu_if_present()

from app import create_demo, concurrency_limit, lm_decoder  # noqa: E402 the app loads its model during the import

if TYPE_CHECKING:
    import gradio as gr

# The values of the app drop short words of live speech: a meeting lost 14 words of 100, and now it loses 8
if lm_decoder is not None:
    lm_decoder.lm.reset_params(alpha=0.3, beta=2.5, unk_score_offset=-4.0)

if __name__ == "__main__":
    demo: gr.TabbedInterface = create_demo()
    demo.queue(
        api_open=True,
        max_size=concurrency_limit,
        default_concurrency_limit=concurrency_limit,
    )
    demo.launch(
        max_threads=concurrency_limit,
    )
