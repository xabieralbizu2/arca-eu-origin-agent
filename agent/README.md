# Phase 4 · Agent (`agent/`)

Puts the three previous phases together in a ReAct loop: the model thinks, calls a tool or searches the regulations, reads the result and repeats until it answers.

**Result:** 40% → **60%** of the tasks solved on a 20-task benchmark (mean of two runs; about ±10 points of noise between runs). The gain comes from the loop, not from a better model.

## What is inside

- `react_agent.py`: the loop. It uses JSON actions, a timeout per tool and blocks repeated calls. Guardrails stop the model's mistakes before anything is executed: amounts not converted to euros, invented values, malformed calls…
- `router.py`: decides, sentence by sentence, whether the task asks about the regulations, and searches them before the first step if so. On 6 unseen knowledge tasks: 33% → 83%.
- `memory.py`: keeps the context within a token budget, first trimming retrieved passages and then summarising.
- `code_agent.py`: the same tools wrapped for smolagents' `CodeAgent`, for comparison.
- `bench/`: 20 tasks whose answers are computed by the origin engine. Most contain a trap: currencies, tolerances, impossible requests, missing data… There are 6 more knowledge tasks in `tasks_knowledge.jsonl`.
- `evaluate.py`, `analyze.py`: scoring with resume, and analysis that also checks whether the arguments of the key tool call are exactly right.
- `ui.py`: a step-by-step viewer of the agent's actions.

## Main findings

| Same Qwen3-1.7B, as… | First loop (v1, mean of 3) | Final loop (mean of 2) |
|---|---|---|
| Base model, JSON actions | 52% | 57.5% |
| Phase 1 + tool-use SFT (default) | 55% | **60%**, with the most fully correct calls |
| Phase 1 only (trained to reason, not to use tools) | 15% | — |
| Base model, smolagents `CodeAgent` (code actions) | 15% | — |

Training the model only to reason makes it a worse agent, and at 1.7B, code actions do much worse than JSON actions.

## Run

```bash
sh agent/run_evaluations.sh           # all configurations (needs the trained adapters)
uv run python -m agent.analyze reports/phase4_eval.json
uv run python -m agent.ui
```

Details in [`EXPERIMENTS.md`](../EXPERIMENTS.md).
