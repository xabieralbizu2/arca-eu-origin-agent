# `api/` · FastAPI service

Exposes the four phases as one endpoint each:

| Endpoint | What it does |
|---|---|
| `GET /health` | Status of each phase |
| `POST /reasoning` | Phase 1: solves an origin case by reasoning step by step |
| `POST /tools` | Phase 2: answers using the tools |
| `POST /rag` | Phase 3: answers regulation questions, with citations |
| `POST /agent` | Phase 4: the full agent |

Request and response models are in `schemas.py`, and the model backends in `backends.py`. A single model is loaded and shared across the phases.

```bash
uv run arca-api            # or: docker compose up api
# then open http://localhost:8000/docs
```
