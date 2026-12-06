---
title: "Pull request reviewer"
kind: "Agent"
categories: ["software-development","engineering"]
labels: {"audience":"developer","category":"software-development","domain":"code-quality","kind":"agent","needs.model":"true","origin":"ragentic","role":"code-reviewer","tested":"validated"}
---
# Pull request reviewer

Paste a diff, with a line on what the change is for, and get a review: the problems that would break something first, then risks and smaller points, each tied to a file and line. It says when the diff alone is not enough to judge.

Install: `ragentic install pr-reviewer` (version 1.0.0, publisher ragentic).

## Contents

- Agent `engineering/pr-reviewer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `pr-reviewer` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/pr-reviewer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
