---
title: "Household helpers"
kind: "Team"
categories: ["home","productivity"]
labels: {"audience":"household","category":"home","domain":"personal-productivity","kind":"team","needs.model":"true","origin":"ragentic","tested":"validated"}
---
# Household helpers

A team of four agents for running a home: a coordinator you talk to, a chore rota maker, a budget helper that does the sums exactly, and a shopping list keeper that keeps one shared list in your graph so everyone in the household sees the same list.

Install: `ragentic install household-helpers` (version 1.0.0, publisher ragentic).

## Contents

- Agent `agents/home-coordinator`
- Agent `agents/chore-rota-maker`
- Agent `agents/household-budget-helper`
- Agent `agents/shopping-list-keeper`
- Team `agents/household-helpers`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `chore-rota-maker` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `home-coordinator` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `household-budget-helper` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `shopping-list-keeper` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/household-helpers.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
