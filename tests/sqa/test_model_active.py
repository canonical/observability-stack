"""Runs the model-active smoke check as a pytest target for JUnit reporting."""

import subprocess
from pathlib import Path


def test_model_active():
    script = Path(__file__).parent / "model-active"
    result = subprocess.run([str(script)], check=False)
    assert result.returncode == 0, f"model-active exited {result.returncode}"
