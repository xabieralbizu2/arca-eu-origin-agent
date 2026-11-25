# `smoke/` · GPU smoke tests

Checks that the training environment works before running anything long: `check_gpu.py` confirms the GPU and libraries, and `smoke_grpo.py` runs a tiny GRPO training to see it starts and learns. Provided by the course skeleton.

```bash
uv run arca-check-gpu
uv run arca-smoke
```
