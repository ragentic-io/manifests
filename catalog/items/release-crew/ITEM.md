---
title: "Release crew"
kind: "Team"
categories: ["software-development","ai"]
labels: {"audience":"developer","category":"software-development","domain":"agent-teams","kind":"team","needs.model":"true","origin":"ragentic","role":"release-crew","tested":"validated"}
---
# Release crew

A team of four agents that prepares a software release from the list of changes going into it: a lead who runs the release checklist, a notes writer, a risk checker and a smoke-test writer. Ask the lead with the changes, or give the team a release goal, and get notes, risks and a test plan back in one answer.

Install: `ragentic install release-crew` (version 1.0.0, publisher ragentic).

## Contents

- Agent `engineering/release-crew-lead`
- Agent `engineering/release-crew-notes`
- Agent `engineering/release-crew-checker`
- Agent `engineering/release-crew-tests`
- Team `engineering/release-crew`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `release-crew-checker` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `release-crew-lead` | large+tools | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `release-crew-notes` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `release-crew-tests` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/release-crew.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
