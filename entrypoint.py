from typing import TYPE_CHECKING

from gpu_model import use_gpu_if_present

use_gpu_if_present()

from app import create_demo, concurrency_limit  # noqa: E402 the app loads its model during the import

if TYPE_CHECKING:
    import gradio as gr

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
