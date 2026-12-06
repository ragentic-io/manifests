---
title: "Commit message writer"
kind: "Agent"
categories: ["software-development"]
labels: {"audience":"developer","category":"software-development","domain":"source-control","kind":"agent","needs.model":"true","origin":"ragentic","role":"commit-messages","tested":"exercised"}
---
# Commit message writer

Paste the output of git diff --staged and get a commit message: a subject line of at most 72 characters in the imperative and a short body saying why. Say if you want Conventional Commits and it uses them.

Install: `ragentic install commit-message-writer` (version 1.0.1, publisher ragentic).

## Contents

- Agent `engineering/commit-message-writer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `commit-message-writer` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/commit-message-writer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
