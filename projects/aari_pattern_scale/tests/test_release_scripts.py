"""Minor 8/9 re-graded Important: release/upload scripts must never touch paths outside their folder."""
import os, subprocess
import pytest
from conftest import PROJ


@pytest.mark.parametrize("script,args", [
    ("upload_to_copyparty.sh", ["../x"]), ("upload_to_copyparty.sh", [".."]),
    ("upload_to_copyparty.sh", ["v0.1", "../../secret"]),
    ("make_release.sh", ["../x", "coupon"]), ("make_release.sh", ["v1.0/../..", "coupon"]),
])
def test_rejects_bad_paths(script, args):
    env = dict(os.environ, CPP_PW="dummy", CPP_URL="http://127.0.0.1:9/never/")
    r = subprocess.run(["bash", os.path.join(PROJ, script)] + args, capture_output=True, text=True, env=env, timeout=30)
    assert r.returncode != 0
    assert "invalid" in (r.stdout + r.stderr).lower()
