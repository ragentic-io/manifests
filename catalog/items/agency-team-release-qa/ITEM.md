---
title: "Agency release QA team"
kind: "Team"
categories: ["testing"]
labels: {"audience":"developer","category":"testing","domain":"quality-assurance","kind":"team","needs.model":"true","origin":"agency-agents","tested":"exercised"}
---
# Agency release QA team

Tests a web product before release: automated end-to-end and API tests, accessibility checks and screenshot evidence, then an evidence-based go or no-go call on production readiness.

Install: `ragentic install agency-team-release-qa` (version 1.0.1, publisher agency-agents).

## Contents

- Agent `agency/testing-reality-checker`
- Agent `agency/testing-accessibility-auditor`
- Agent `agency/testing-api-tester`
- Agent `agency/testing-evidence-collector`
- Agent `agency/testing-test-automation-engineer`
- Team `agency/release-qa`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `testing-accessibility-auditor` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `testing-api-tester` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `testing-evidence-collector` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `testing-reality-checker` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `testing-test-automation-engineer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `testing` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
