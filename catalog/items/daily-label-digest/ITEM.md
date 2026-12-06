---
title: "Daily digest of a label to a chat channel"
kind: "Bundle"
categories: ["communication","ai"]
labels: {"audience":"operations","category":"communication","domain":"communication","kind":"bundle","needs.connection":"true","needs.model":"true","origin":"ragentic","tested":"installed"}
---
# Daily digest of a label to a chat channel

Every evening it collects the nodes of one label written in the last day, has an agent write a short digest of them and posts it to a channel; on a quiet day it posts one line saying so. The label, time field, chat connection and channel are settings, so it reports on whatever another item keeps, in Slack, Discord or Teams. It needs a model and a chat connection.

Install: `ragentic install daily-label-digest` (version 1.0.2, publisher ragentic).

## Contents

- Agent `automation/label-digest-writer`
- Workflow `automation/daily-label-digest`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `label-digest-writer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/daily-label-digest.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
