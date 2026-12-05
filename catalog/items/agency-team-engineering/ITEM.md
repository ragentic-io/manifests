---
title: "Agency software delivery team"
kind: "Team"
categories: ["engineering","software-development"]
labels: {"audience":"developer","category":"engineering","domain":"software-engineering","kind":"team","origin":"agency-agents"}
---
# Agency software delivery team

Plan a change with the software architect, develop the interface, review the diff and document how it works. Four focused Agency Agents for handing off a software change.

Install: `ragentic install agency-team-engineering` (version 2.0.0, publisher agency-agents).

## Contents

- Agent `agency/engineering-software-architect`
- Agent `agency/engineering-code-reviewer`
- Agent `agency/engineering-frontend-developer`
- Agent `agency/engineering-technical-writer`
- Team `agency/engineering`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `engineering-code-reviewer` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `engineering-frontend-developer` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `engineering-software-architect` | large+tools | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `engineering-technical-writer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `engineering` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
