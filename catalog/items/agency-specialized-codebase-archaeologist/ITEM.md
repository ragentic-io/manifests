---
title: "Codebase Archaeologist"
kind: "Agent"
categories: ["business","operations"]
labels: {"audience":"small-business","category":"business","domain":"business-operations","kind":"agent","needs.model":"true","origin":"agency-agents","role":"codebase-archaeologist","tested":"exercised"}
---
# Codebase Archaeologist

Multi-session, multi-tool drift detection specialist who audits codebases touched by several AI coding tools (Claude, Cursor, Copilot, Windsurf, etc.) over time, finding silent logic mismatches, dead code, and doc-vs-code divergence that no single session would ever notice on its own.

Install: `ragentic install agency-specialized-codebase-archaeologist` (version 1.0.1, publisher agency-agents).

## Contents

- Agent `agency/specialized-codebase-archaeologist`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `specialized-codebase-archaeologist` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `specialized/specialized-codebase-archaeologist.md` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
