# Phase 3 · Knowledge (`rag/`)

Answers questions about the regulations (validity of a statement on origin, registration thresholds, tolerances…) from a corpus of 29 legal documents, with citations that are checked against the retrieved text.

**Result:** 8% → **83%** correct answers on a 64-question gold set. Without the corpus the model gets 0 of the 58 answerable questions right.

## Pipeline

1. **Corpus.** `download.py` fetches EUR-Lex, European Commission and AEAT documents and checks them against `sources.lock.json`, so the corpus is reproducible.
2. **Chunking.** Four strategies (`chunking.py`, `strategies.py`), including structural chunking that follows the articles of each agreement.
3. **Retrieval.** BM25, dense embeddings and a hybrid of both (`retriever.py`, `embed.py`). `agreements.py` tags each passage with its agreement and filters by the one named in the question. That filter raises Recall@5 from 0.84 to 0.91, because the agreements' texts are almost identical.
4. **Generation.** `generate.py` answers with citations to the retrieved passages.
5. **Evaluation.** `evaluate.py` (retrieval), `evaluate_generation.py` (answers, with a no-RAG baseline), `ablations.py` and `rerank.py` (a reranker that was measured and left off).

## Run

The full sequence is in [`docs/fase3_reproducir.md`](../docs/fase3_reproducir.md) (in Spanish):

```bash
uv run python -m rag.download
uv run python -m rag.evaluate
uv run python -m rag.evaluate_generation --retriever hybrid
```
