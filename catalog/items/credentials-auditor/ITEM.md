---
title: "Credentials auditor"
kind: "Agent"
categories: ["security"]
labels: {"audience":"security","category":"security","domain":"secrets-management","kind":"agent","needs.model":"true","origin":"ragentic","role":"credentials-auditor","tested":"exercised"}
---
# Credentials auditor

Lists the credentials your workspaces hold by name and type, which connectors use each, which are missing their secret or expire soon, and which nothing uses. It works from names and conditions only and never sees or asks for a secret.

Install: `ragentic install credentials-auditor` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/credentials-auditor`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `credentials-auditor` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/credentials-auditor.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
