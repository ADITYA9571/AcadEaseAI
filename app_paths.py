import os
import sys
from pathlib import Path


def get_module_dir(module_name):
    if getattr(sys, "frozen", False):
        local_app_data = Path(
            os.environ.get(
                "LOCALAPPDATA",
                Path.home() / "AppData" / "Local",
            )
        )
        base_dir = local_app_data / "AcadEaseAI"
    else:
        base_dir = Path(__file__).resolve().parent

    module_dir = base_dir / module_name

    if getattr(sys, "frozen", False):
        module_dir.mkdir(parents=True, exist_ok=True)

    return module_dir