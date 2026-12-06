---
title: "Blameless postmortem writer"
kind: "Agent"
categories: ["operations","software-development"]
labels: {"audience":"developer","category":"operations","domain":"incident-management","kind":"agent","needs.model":"true","origin":"ragentic","role":"postmortem","tested":"validated"}
---
# Blameless postmortem writer

Give it an incident's timeline, chat log or notes and get a blameless postmortem draft: summary, impact, timeline, causes, what went well and badly, and follow-up actions. It keeps to the facts it was given and lists what is still unknown.

Install: `ragentic install postmortem-writer` (version 1.0.0, publisher ragentic).

## Contents

- Agent `engineering/postmortem-writer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `postmortem-writer` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/postmortem-writer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
