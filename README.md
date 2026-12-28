# HomeLab

I built HomeLab to bring my task list, notes and local AI into one place. It runs on my own hardware, and I can still manage tasks when the language model is offline.

![HomeLab dashboard with today's tasks, saved context and service cards](docs/screenshots/home.jpg)

## From a message to a task

I shoot film, so here's a reminder I might actually use.

> Dodaj zadanie na jutro Wywołać film, wysoki priorytet

That's Polish for “Add a high-priority task for tomorrow to get the film developed.”

| Chat | Tasks after a refresh |
| --- | --- |
| [![HomeLab confirms the title, date and priority](docs/screenshots/chat.jpg)](docs/screenshots/chat.jpg) | [![Wywołać film appears under Upcoming with high priority](docs/screenshots/tasks.jpg)](docs/screenshots/tasks.jpg) |

Spring Boot recognizes a small set of Polish task commands and saves them through the same service as the task editor. It resolves *tomorrow* in the Warsaw time zone. Other chat messages can go to Ollama with up to 20 previous messages from the conversation.

The screenshots use sample data and the local H2 database. The service cards include preset labels, so they don't confirm that PostgreSQL or Ollama is running.

## Run locally

With JDK 21 installed, run these commands from the repository root.

```sh
cd homelab-api
sh ./mvnw spring-boot:run -Dspring-boot.run.profiles=local
```

On Windows, use `mvnw.cmd` in place of `sh ./mvnw`. Open [localhost:8080](http://127.0.0.1:8080). Tasks and saved memories persist in `homelab-api/data/`.

For model replies, set `OLLAMA_BASE_URL` and `OLLAMA_MODEL` to match your installation. For web search, point `SEARXNG_BASE_URL` at a SearXNG instance with JSON search enabled.

<details>
<summary>API and self-hosted setup</summary>

The dashboard uses plain HTML, CSS and JavaScript. The Java backend uses Spring Boot 4 and Spring Data JPA.

| Endpoint | Function |
| --- | --- |
| `/api/tasks` | Create, read, update and delete tasks |
| `/api/ai/chat` | Chat with a local AI model |
| `/api/memory` | Store and retrieve memory |
| `/api/search?q=...` | Query the local search service |

### Docker and PostgreSQL

1. Create `compose/postgres/.env` locally (never commit it):

   ```dotenv
   POSTGRES_PASSWORD=replace-with-your-own-strong-password
   ```

2. Start PostgreSQL:

   ```bash
   docker compose --env-file compose/postgres/.env -f compose/postgres/compose.yaml up -d
   ```

3. Build the backend image and launch its Compose service:

   ```bash
   docker build -t homelab-api:local ./homelab-api
   docker compose -f compose/api/compose.yaml up -d
   ```

4. For SearXNG, create `compose/searxng/.env` with your own `SEARXNG_SECRET` and start:

   ```bash
   docker compose --env-file compose/searxng/.env -f compose/searxng/compose.yaml up -d
   ```

**Note:** This is an environment-specific homelab, not a plug-and-play production deployment. It expects the PostgreSQL schema to exist, uses a configured Docker network and contains local network addresses for services such as Ollama. Adjust these for your own environment.

## Security

The real machine inventory is **not tracked in Git**. Run `bash scripts/inventory.sh` to generate a local report at `~/.local/state/homelab/inventory/system.txt` (override with `HOMELAB_INVENTORY_OUTPUT` if needed). The report includes host identifiers and network details, so do not publish it. [`inventory/system.example.txt`](inventory/system.example.txt) contains synthetic sample data instead.


Keep passwords, tokens and other credentials in local environment configuration and out of Git. Do not expose the dashboard or API to an untrusted network without appropriate authentication and hardening.

</details>
