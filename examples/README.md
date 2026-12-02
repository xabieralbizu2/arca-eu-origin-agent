# Example requests

One request body per endpoint, ready to send to a running API (`uv run arca-api` or
`docker compose up api`). The requests are in Spanish, like ARCA's users.

| File | Endpoint | What it asks |
|---|---|---|
| [`requests/reasoning.json`](requests/reasoning.json) | `POST /reasoning` | A packaging machine exported to Korea: is it originating under a MaxNOM 40 % rule? |
| [`requests/tools.json`](requests/tools.json) | `POST /tools` | The official rule of origin of heading 8507.60 under the EU–UK agreement |
| [`requests/rag.json`](requests/rag.json) | `POST /rag` | How long a statement on origin is valid under the EU–Japan agreement |
| [`requests/agent.json`](requests/agent.json) | `POST /agent` | Electric ovens exported to Japan: are they originating, and up to what value can a small package enter without proof of origin? |

```bash
curl -s localhost:8000/agent -H 'content-type: application/json' -d @examples/requests/agent.json
```

`/reasoning` and `/agent` take from a few seconds to a couple of minutes: the model reasons step
by step, and the agent calls several tools.
