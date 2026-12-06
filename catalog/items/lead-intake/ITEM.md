---
title: "Lead intake from your website form"
kind: "Bundle"
categories: ["sales","business"]
labels: {"audience":"small-business","category":"sales","domain":"sales","kind":"bundle","needs.model":"true","origin":"ragentic","tested":"validated"}
---
# Lead intake from your website form

Point your website's contact form at a webhook and every enquiry is kept as a lead, with a two-line summary written by an agent: who they are, what they want and how soon. A page lists the leads newest first and has a form for ones that come in by phone. It waits for your form to send its first enquiry.

Install: `ragentic install lead-intake` (version 1.0.0, publisher ragentic).

## Contents

- Agent `office/lead-summariser`
- Workflow `office/lead-intake`
- Workflow `office/lead-status`
- Site `office/leads`
- Page `office/leads-list`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `lead-summariser` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/business/lead-intake.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
