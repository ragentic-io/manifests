---
title: "Invoice reminder writer"
kind: "Agent"
categories: ["finance","business"]
labels: {"audience":"small-business","category":"finance","domain":"finance","kind":"agent","needs.model":"true","origin":"ragentic","role":"invoice-chaser","tested":"validated"}
---
# Invoice reminder writer

Give it the facts of an unpaid invoice and it writes three payment reminders that get firmer in turn: a friendly nudge, a firm reminder and a final notice. It uses only the amounts, dates and terms you give it and marks anything missing in brackets.

Install: `ragentic install invoice-chaser` (version 1.0.0, publisher ragentic).

## Contents

- Agent `office/invoice-chaser`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `invoice-chaser` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/business/invoice-chaser.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
