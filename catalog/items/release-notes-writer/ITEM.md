---
title: "Release notes writer"
kind: "Agent"
categories: ["software-development","product"]
labels: {"audience":"developer","category":"software-development","domain":"continuous-delivery","kind":"agent","needs.model":"true","origin":"ragentic","role":"release-notes","tested":"exercised"}
---
# Release notes writer

Give it the commits, merged pull request titles or changelog entries since the last release and get release notes for the people who use the software: what is new, what changed, what was fixed, and what they must do to upgrade.

Install: `ragentic install release-notes-writer` (version 1.0.1, publisher ragentic).

## Contents

- Agent `engineering/release-notes-writer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `release-notes-writer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/release-notes-writer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
