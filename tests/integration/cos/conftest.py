"""Use the checked-out COS module for development-track integration tests."""

from pathlib import Path

import pytest
from helpers import TfDirManager

REPO_ROOT = Path(__file__).resolve().parents[3]


@pytest.fixture(scope="module")
def tf_manager(request, tmp_path_factory):
    base = tmp_path_factory.mktemp("terraform_base")
    # Mirror the checkout layout so staged track-dev.tf files can resolve their local COS source.
    (base / "terraform").symlink_to(REPO_ROOT / "terraform", target_is_directory=True)
    return TfDirManager(base, workdir=request.path.parent.relative_to(REPO_ROOT))
