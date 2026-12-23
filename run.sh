python -m pip install -q --upgrade pip; pip install -q -e ".[dev]"
rc=0
ruff check . || rc=1
python scripts/add_spdx_headers.py --check --root "$PWD" | tail -2 || rc=1
mypy src/agentleak/ | tail -2 || rc=1
pytest -q --cov=agentleak --cov-fail-under=85 2>&1 | grep -vE "^src/|^\.|^$" | tail -25 || rc=1
python scripts/detection_quality.py > /tmp/q.txt 2>&1 || rc=1; python scripts/detection_quality_secrets.py > /tmp/s.txt 2>&1 || rc=1
git diff --name-only
git stash -q 2>/dev/null || true
git checkout -q HEAD~1
python scripts/detection_quality.py > /tmp/q0.txt 2>&1 || true; python scripts/detection_quality_secrets.py > /tmp/s0.txt 2>&1 || true
echo "=== quality before/after"; diff /tmp/q0.txt /tmp/q.txt && echo same; echo "=== secrets before/after"; diff /tmp/s0.txt /tmp/s.txt && echo same
exit $rc
