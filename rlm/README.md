# Phase 1 · Reasoning (`rlm/`)

Trains Qwen3-1.7B to reason about rules of origin: given a product, its bill of materials and a trade agreement, decide whether the product is originating and under which criterion.

**Result:** 29.7% → **67.3%** accuracy on 300 unseen problems (200 in-distribution, 100 out-of-distribution). Valid answer format goes from 19.7% to 91.3%.

## How it works

1. **Verifiable problems.** `generate_problems.py` builds origin cases. `origin_engine.py` computes the correct answer with the official rule logic, and `verifier.py` checks any model answer against it, so nothing is labelled by hand.
2. **Distillation + SFT.** `distill.py` collects reasoning traces from a larger teacher (Qwen3-4B). `train_sft.py` fine-tunes the 1.7B student on them with LoRA.
3. **GRPO.** `train_grpo.py` continues from the SFT adapter with three verifiable rewards (`rewards.py`): answer format, origin accuracy and domain consistency. `grpo_step.py` is a hand-written GRPO step, with tests, used to check the algorithm.
4. **Evaluation.** `evaluate.py` and `analyze_eval.py` score every model on the same test sets and break errors down by rule.

## Run

The full sequence, from data generation to the `/reasoning` endpoint, is in [`docs/fase1_reproducir.md`](../docs/fase1_reproducir.md) (in Spanish). For example:

```bash
uv run python -m rlm.generate_problems --n 200 --split test --seed 0 --out rlm/data/test.jsonl
uv run --extra train python -m rlm.train_sft --data rlm/data/sft_traces.jsonl ...
uv run --extra train python -m rlm.evaluate --data rlm/data/test.jsonl ...
```

Every experiment and decision is logged in [`EXPERIMENTS.md`](../EXPERIMENTS.md).
