# Phase 2 · Tool use (`tool_use/`)

Lets the model act on the real world through five tools, with a tool-use loop written by hand (no agent framework).

**Result:** 52.9% → **92.9%** correct answers on 200 cases.

## Tools (`tools.py`)

| Tool | Source |
|---|---|
| Rule of origin for a tariff code and agreement | UK Trade Tariff API |
| Exchange rate | European Central Bank |
| EU VAT number check | VIES |
| Origin verdict | Deterministic rules engine |
| Issue the statement on origin | Writes the file, only after confirmation |

The parser, registry and executor (`parser.py`, `registry.py`, `executor.py`) turn the model's JSON calls into validated tool calls. A failing outside service is reported as such, so the model never makes up a figure.

## Training and evaluation

- `bench/cases.jsonl`: a 31-case benchmark of real requests.
- `sft/`: generates 2,400 synthetic trajectories (lookups, verdicts, declarations and no-tool answers) rendered through the real loop, then trains the tool-use LoRA adapters.
- `evaluate.py` and `sft/evaluate_synthetic.py`: compare the base model, the phase 1 model and the SFT adapters.
- `rule_coverage.py`: measures how many official rule sets the engine can apply (75.7%).

```bash
uv run python -m tool_use.rule_coverage
sh tool_use/sft/run_evaluations.sh
```

Details in [`EXPERIMENTS.md`](../EXPERIMENTS.md).
