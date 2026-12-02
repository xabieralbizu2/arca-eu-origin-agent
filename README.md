# ARCA — Is my product "originating"?

[![CI](https://github.com/xabieralbizu2/arca-eu-origin-agent/actions/workflows/ci.yml/badge.svg)](https://github.com/xabieralbizu2/arca-eu-origin-agent/actions/workflows/ci.yml)
![Python 3.11–3.12](https://img.shields.io/badge/python-3.11%E2%80%933.12-blue)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

**An LLM agent that tells small EU exporters whether their product qualifies for reduced tariffs under an EU trade agreement, under which rule, and with what margin. It is built on a 1.7B open model and four layers: reasoning trained with RL, tool use, retrieval and an agent loop.**

**Highlights**

- **Reinforcement learning on a small model.** GRPO with verifiable rewards takes Qwen3-1.7B from 29.7% to 67.3% accuracy on unseen origin problems, 8.7 points above SFT alone (McNemar p = 0.004).
- **Retrieval that knows which treaty it is reading.** With citations from 29 legal documents, it answers 49 of 58 regulation questions; without them, 0. Trade agreements share almost identical wording, so telling the retriever which agreement each passage belongs to mattered more than any other retrieval choice we measured: without that header, MRR drops from 0.72 to 0.44.
- **Safety in code, not in the prompt.** The verdict always comes from a deterministic rules engine, never from the LLM, and guardrails in a hand-written tool loop took false statements on origin from 4 in the first version to 0 on the benchmark.
- **A counter-intuitive result.** The model trained to reason was the worst agent: 15%, against 52% for the untrained model. What made a good agent was a tool-use SFT on top, plus guardrails and a knowledge router: from 40% to 60% on a 20-task benchmark.

Team project for the *Deep Generative Models* course of the M.S. in Artificial Intelligence at ICAI (Universidad Pontificia Comillas), 2026. This is my fork of the team repository [jaymanatee/DGM-Eduardov2](https://github.com/jaymanatee/DGM-Eduardov2); see [Team and my contribution](#team-and-my-contribution). *[Versión en castellano](README.es.md)*

---

## The problem

The EU has trade agreements with the UK, Japan, Korea, Canada and many others. Thanks to them, a European product can enter those markets with a reduced or zero tariff, but only if the exporter can prove it is **originating**: sufficiently made in the EU, not a foreign product with a new label.

Each product has its own rule, which depends on its tariff code and on the agreement. Today, the export manager of a small company checks it by hand in a spreadsheet: the bill of materials, the code and origin of every component, the supplier declarations and the rule read from a legal annex. It takes hours per product and per market.

Both outcomes cost money:

- Often the effort isn't worth it and the company pays the general tariff. Spanish exporters left **€648M** of tariff savings unused, over €216M in manufactured goods alone.
- A mistake lets customs claim back the duties for **three years**.

## What ARCA does

ARCA answers in Spanish; this is a translated example:

```
User:  I export lithium-ion batteries to the UK. Ex-works price €250. They contain Chinese
       cells worth €95 and a Taiwanese circuit board worth €20. Are they originating?

ARCA:  Yes. They don't meet the change-of-heading rule, because the Chinese cells are in the
       same heading as the product (8507), but they do meet the MaxNOM rule: non-originating
       materials add up to €115, 46.0% of the ex-works price, below the 50% set by the
       TCA rule.

       Shall I prepare the statement on origin?
```

**The language model never decides the verdict.** A deterministic rules engine computes it from the official rule. The model understands the question, gathers the data and explains the result.

## Demo

![ARCA demo](docs/demo.gif)

With the API running (see below), `demo.py` walks through the four phases in the terminal, against the real API (in Spanish):

```bash
uv run python demo.py              # all four phases, pausing between screens
uv run python demo.py --fase 4     # only the agent: issues a declaration and answers a regulation question
```

To step through the agent's actions one by one: `uv run python -m agent.ui`.

## Architecture

```mermaid
flowchart TD
    U[User] --> A

    subgraph A[ReAct agent · phase 4]
        L[Qwen3-1.7B<br/>phase 1 + tool-use SFT]
        E[Router: searches the regulations<br/>when the task asks about them]
    end

    A --> T
    A --> R

    subgraph T[Tools · phase 2]
        T1[Rule of origin<br/>UK Trade Tariff API]
        T2[Exchange rate<br/>ECB]
        T3[EU VAT number<br/>VIES]
        T4[Deterministic<br/>origin engine]
        T5[Issue statement on origin<br/>with confirmation]
    end

    subgraph R[Knowledge base · phase 3]
        R1[29 legal documents<br/>EUR-Lex · European Commission · AEAT]
        R2[Hybrid search<br/>BM25 + embeddings,<br/>filtered by agreement]
    end

    T4 --> V[Verdict, criterion,<br/>percentage and trace]
    R2 --> C[Answer with citations]
```

The brain comes from **phase 1**: Qwen3-1.7B trained to reason about rules of origin, first with SFT on reasoning traces distilled from Qwen3-4B, then with GRPO and verifiable rewards. **Phase 2** adds a tool-use SFT on top, and that is what makes it a good agent: without it, the phase 1 model tries to solve everything in its head.

## Results

Each phase is measured on the same task **without** the capability it adds, on problems the model has not seen.

| Phase | What is measured | Without the capability | With it |
|---|---|---|---|
| 1 · Reasoning | Accuracy on 300 origin problems | 29.7% | **67.3%** |
| 2 · Tools | Correct answers on 200 cases | 52.9% | **92.9%** |
| 3 · Knowledge | Accuracy on 64 regulation questions | 8% | **83%** |
| 4 · Agent | Solved tasks out of 20 that combine tools, regulations and actions | 40% | **60%** |

In phase 4 the reference is the first version of the agent, and 60% is the mean of two runs. With the same configuration, results vary by about ±10 points between runs.

What is behind those numbers:

- **Phase 1.** The base model doesn't even return answers in the requested format: only 19.7% of its outputs are valid, against 91.3% after training. GRPO improves on SFT by 8.7 points, a statistically significant gain.
- **Phase 2.** The key was to take the rule out of the model's hands. Once the tool looks the rule up by itself, correct chains of calls went from 50% to 85%. In the whole phase there was a single false statement on origin: the model read a €22,090 shipment as €22.09 and issued the statement without the exporter authorisation that amount requires.
- **Phase 3.** Without the corpus, the model answers **0 of the 58** answerable questions correctly: it says it doesn't know in 46 and makes up the other 12. With hybrid search it gets 49 right. What helped most was telling the retriever which agreement each passage belongs to. The agreements' texts are almost identical, and filtering by the agreement named in the question raises Recall@5 from 0.84 to 0.91.
- **Phase 4.** The improvement comes from the loop, not from a better model:
  - Code-level guardrails stop the model's mistakes before anything is executed, such as amounts not converted to euros or invented values.
  - A router searches the regulations when the task asks about them. On 6 knowledge tasks it had never seen, the agent goes from 33% to 83%.
  - The phase 1 model without the tool-use SFT stays at 15%: training it to reason in its head makes it a worse agent.
  - smolagents' `CodeAgent` (code instead of JSON actions) reaches 15%, against 52% for our loop with the same model. At 1.7B, the model doesn't write code reliably enough to benefit from it.

Every measurement, including failures and what didn't work, is logged in [`EXPERIMENTS.md`](EXPERIMENTS.md) (in Spanish).

## Running it

```bash
docker compose up api
```

The API runs at `http://localhost:8000/docs`, with one endpoint per phase:

| Endpoint | What it does |
|---|---|
| `GET /health` | Status of each phase |
| `POST /reasoning` | Solves an origin case by reasoning step by step |
| `POST /tools` | Answers using the tools |
| `POST /rag` | Answers regulation questions, with citations |
| `POST /agent` | The full agent |

Example (questions are asked in Spanish; this one asks how long a statement on origin is valid under the EU–Japan agreement):

```bash
curl -s localhost:8000/rag -H 'content-type: application/json' \
  -d '{"question": "¿Cuánto tiempo es válida una declaración de origen en el acuerdo con Japón?"}'
```

There is a ready-made request for each endpoint in [`examples/`](examples/).

For development, without Docker:

```bash
uv sync --extra train --extra rag --extra agent
cp .env.example .env
uv run arca-api
```

Model weights and the corpus are not in the repository. To download or rebuild them, follow [`docs/fase1_reproducir.md`](docs/fase1_reproducir.md) and [`docs/fase3_reproducir.md`](docs/fase3_reproducir.md) (in Spanish).

## How it is built

| Phase | Folder | What is inside |
|---|---|---|
| 1 · Reasoning | [`rlm/`](rlm/) | Verifiable problem generator, origin engine, distillation from Qwen3-4B, SFT with LoRA, GRPO with three rewards, and a hand-written GRPO step |
| 2 · Tools | [`tool_use/`](tool_use/) | Five real tools, a hand-written tool-use loop, a 31-case benchmark and 2,400 synthetic trajectories for the SFT |
| 3 · Knowledge | [`rag/`](rag/) | Reproducible corpus download, four chunking strategies, BM25, dense and hybrid retrieval, and generation with verified citations |
| 4 · Agent | [`agent/`](agent/) | The ReAct loop and its guardrails, the knowledge router, memory, a 20-task benchmark with answers computed by the engine, and a comparison with a code agent (smolagents) |
| — | [`api/`](api/) | FastAPI service exposing the four phases |

The domain has a property that makes it ideal for this: **a rule of origin is an algorithm**, so a program can compute the correct answer to any case. That gives an automatic verifier, which allows training with reinforcement learning and evaluating without labelling anything by hand.

## What it doesn't do

- **It does not replace an adviser.** Whoever signs the statement on origin is liable to customs. ARCA prepares the file and the trace; a person makes the decision.
- **It covers four agreements** (UK, Japan, Korea and Canada) and the tariff lines returned by the UK Trade Tariff API. It is not exhaustive: the engine can apply 75.7% of the official rule sets for the products in the catalogue.
- **The model still misreads things.** Confusing Switzerland with the EU, copying a code wrong or picking the wrong subdivision of a rule are still its most frequent errors, and none of the four phases fixes that.
- **The agent can claim it did something it didn't.** In one of the 20 tasks it wrote that it had issued the statement without calling the tool. Nothing was issued, but the answer said so. What counts is the statement file and the trace, not the text.

## Team and my contribution

Team: Enrique Fernández-Baíllo Rodríguez de Tembleque, Jacobo Banús Bertram and Xabier Albizu Arias. The starter skeleton (API contracts, smoke tests and the brief for each phase) was provided by the course.

My part (see the commit history):

- **Phase 1:** distillation of reasoning traces from the teacher model, SFT of the student with LoRA, and the evaluation used as the GRPO baseline.
- **Phase 2:** measured how much of the official rules the engine can apply (75.7% of rule sets, none for textiles), something the synthetic benchmark could not show.
- **Phase 3:** the agreement filter in retrieval (Recall@5 from 0.84 to 0.91).
- **Phase 4:** the evaluation of the agent:
  - the 20-task benchmark, with answers computed by the engine;
  - the evaluation and analysis tooling;
  - the fixes to the loop (guardrails) and the knowledge router, which took the agent from 40% to 60%;
  - the comparison of models, memory and `CodeAgent`.
- The demo and the final write-up of the results.

## Follow-up: Origo

ARCA is a single agent on a 1.7B model. We then rebuilt it as a multi-agent system,
**[Origo](https://github.com/jaymanatee/origo)**
([landing page](https://jaymanatee.github.io/origo/)): a LangGraph graph where the code, not the
model, decides the order of the steps, running on a 27B model and measured on the same 20-task
benchmark.

The result was not the one we expected. With the same 27B model, a single agent solved **95%** of
the tasks and the multi-agent graph **83%**. The graph used 39% fewer tokens and guarantees by
construction that no statement is issued without an evaluation, the checks and the user's
confirmation. ARCA, on its 1.7B model, solves 55–60%.

## License and sources

Code under the MIT License. Legal texts come from EUR-Lex and the European Commission (Decision 2011/833/EU, reuse with attribution), from the Spanish Tax Agency, AEAT (its own reuse terms), and from the UK Trade Tariff (Open Government Licence v3). Models are based on Qwen3 (Apache 2.0).
