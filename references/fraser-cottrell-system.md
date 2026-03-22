# Fraser Cottrell System Notes

Source URL: `https://x.com/sourfraser/status/2035454870204100810`

This reference distills the fetched post into reusable system guidance for this skill.

## Core claim

AI becomes materially more useful when it stops starting from zero on every conversation. The missing ingredient is persistent context plus permission to write structured updates back into that context.

For this repository, that idea is necessary but not sufficient. A one-person company also needs a repeatable improvement loop that turns context into better offers, follow-up, delivery, and revenue. That is where the local `autoresearch` scripts come in.

## Architecture

The post describes a lightweight stack:

1. Obsidian as the markdown knowledge base
2. A detailed `Memory` file that acts like an onboarding document
3. Call transcripts landing in a synced folder
4. Claude with MCP access to the vault and adjacent tools
5. Standing instructions that force vault lookup before answering

## Durable objects to maintain

- `Memory`: operator identity, business model, team, tools, goals, preferences, routing rules
- `Home`: top-level navigation and current priorities
- `Client roster`: active accounts, health, owners, recent state
- `Action tracker`: open tasks with owner and due date
- `Decision log`: durable decisions and rationale
- `Templates`: repeatable note formats
- `Session summaries`: what happened in a given AI work session

## Important operating ideas

- The vault should be the assistant's long-lived memory, not just a note archive.
- Each new transcript should be converted into structured updates instead of remaining raw text.
- The assistant should read context before replying and write durable updates after important work.
- Syncing the vault across machines keeps the assistant's context stable across environments.
- The system can start simple. A folder full of markdown files is enough if the naming and routing are consistent.

## Recommended extraction flow

When a transcript arrives, the assistant should:

1. summarize the meeting
2. list explicit decisions
3. list concrete action items with owner and due date
4. update the relevant client note if applicable
5. append actions to the global tracker
6. append durable decisions to the decision log

## Constraints to keep

- Human review is still required for client commitments and high-stakes decisions.
- Do not scatter actions across many notes without also updating the canonical tracker.
- Avoid hidden memory. Durable context belongs in the vault, not only in chat history.
