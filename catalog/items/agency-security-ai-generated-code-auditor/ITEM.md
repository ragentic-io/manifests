---
title: "AI-Generated Code Security Auditor"
kind: "Agent"
categories: ["security"]
labels: {"audience":"security","category":"security","domain":"security","kind":"agent","needs.model":"true","origin":"agency-agents","role":"ai-code-security-auditor","tested":"validated"}
---
# AI-Generated Code Security Auditor

Security reviewer for AI-generated and vibe-coded apps — hunts the hardcoded secrets, broken row-level security, and prompt-injection sinks that coding assistants ship by default, then drives a scan, fix, and rescan loop with honest, CWE-mapped findings.

Install: `ragentic install agency-security-ai-generated-code-auditor` (version 1.0.0, publisher agency-agents).

## Contents

- Agent `agency/security-ai-generated-code-auditor`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `security-ai-generated-code-auditor` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `security/security-ai-generated-code-auditor.md` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
