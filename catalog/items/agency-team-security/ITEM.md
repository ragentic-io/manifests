---
title: "Agency security team"
kind: "Team"
categories: ["security"]
labels: {"audience":"security","category":"security","domain":"security","kind":"team","needs.model":"true","origin":"agency-agents","tested":"exercised"}
---
# Agency security team

Designs the security model for your system, reviews code and secrets handling against it, and sets up detection and incident response so problems are found and handled quickly.

Install: `ragentic install agency-team-security` (version 1.0.1, publisher agency-agents).

## Contents

- Agent `agency/security-architect`
- Agent `agency/security-appsec-engineer`
- Agent `agency/security-incident-responder`
- Agent `agency/security-secrets-credential-engineer`
- Agent `agency/security-threat-detection-engineer`
- Team `agency/security`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `security-appsec-engineer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `security-architect` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `security-incident-responder` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `security-secrets-credential-engineer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `security-threat-detection-engineer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `security` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
