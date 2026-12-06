---
title: "Page accessibility reviewer"
kind: "Agent"
categories: ["design","testing"]
labels: {"audience":"developer","category":"design","domain":"design","kind":"agent","needs.model":"true","origin":"ragentic","role":"accessibility-reviewer","tested":"validated"}
---
# Page accessibility reviewer

Name one of your site's pages and it reads the page's manifest for accessibility problems: missing labels and descriptions, headings out of order, meaning carried only by colour, unclear button text. It lists each problem with the changed lines.

Install: `ragentic install page-accessibility-reviewer` (version 1.0.0, publisher ragentic).

## Contents

- Agent `agents/page-accessibility-reviewer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `page-accessibility-reviewer` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/page-accessibility-reviewer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
