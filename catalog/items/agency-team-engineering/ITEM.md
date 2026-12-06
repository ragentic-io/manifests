---
title: "Agency software delivery team"
kind: "Team"
categories: ["engineering","software-development"]
labels: {"audience":"developer","category":"engineering","domain":"software-engineering","kind":"team","needs.model":"true","origin":"agency-agents","tested":"exercised"}
---
# Agency software delivery team

Designs, builds and ships a web application: architecture and backend, the frontend, code review, the deploy pipeline and the developer docs.

Install: `ragentic install agency-team-engineering` (version 1.0.2, publisher agency-agents).

## Contents

- Agent `agency/engineering-software-architect`
- Agent `agency/engineering-backend-architect`
- Agent `agency/engineering-code-reviewer`
- Agent `agency/engineering-devops-automator`
- Agent `agency/engineering-frontend-developer`
- Agent `agency/engineering-technical-writer`
- Team `agency/engineering`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `engineering-backend-architect` | large+tools | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `engineering-code-reviewer` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `engineering-devops-automator` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `engineering-frontend-developer` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `engineering-software-architect` | large+tools | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `engineering-technical-writer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `engineering` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
