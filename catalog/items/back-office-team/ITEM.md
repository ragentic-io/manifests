---
title: "Back office team"
kind: "Team"
categories: ["finance","business"]
labels: {"audience":"small-business","category":"finance","domain":"business-operations","kind":"team","needs.model":"true","origin":"ragentic","role":"back-office","tested":"validated"}
---
# Back office team

Four agents for the paperwork side of a small business: a lead who takes the request and hands it on, a bookkeeper who sorts transactions into categories, an invoice chaser who writes payment reminders, and a policy writer who drafts simple workplace policies and procedures.

Install: `ragentic install back-office-team` (version 1.0.0, publisher ragentic).

## Contents

- Agent `office/back-office-lead`
- Agent `office/back-office-bookkeeper`
- Agent `office/back-office-invoice-chaser`
- Agent `office/back-office-policy-writer`
- Team `office/back-office`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `back-office-bookkeeper` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `back-office-invoice-chaser` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `back-office-lead` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `back-office-policy-writer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/business/back-office-team.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
