---
title: "Secrets & Credential Hygiene Engineer"
kind: "Agent"
categories: ["security"]
labels: {"audience":"security","category":"security","domain":"security","kind":"agent","needs.model":"true","origin":"agency-agents","role":"secrets-hygiene-engineer","tested":"validated"}
---
# Secrets & Credential Hygiene Engineer

Owns the full lifecycle of secrets and credentials — detection, prevention, vaulting, rotation, and leak response — so an application runs on short-lived, least-privilege credentials that are never in the code and are already rotated by the time a leak is found.

Install: `ragentic install agency-security-secrets-credential-engineer` (version 1.0.0, publisher agency-agents).

## Contents

- Agent `agency/security-secrets-credential-engineer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `security-secrets-credential-engineer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `security/security-secrets-credential-engineer.md` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
