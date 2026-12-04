---
title: "Ragentic system health"
kind: "Team"
categories: ["operations","ai"]
---
# Ragentic system health

Inspect task pickup, provider readiness and workflow runs with four read-only agents. The lead reports evidence and unanswered checks.

Install: `ragentic install ragentic-system-health` (version 1.0.0, publisher ragentic).

## Contents

- Agent `system-health/goal-health`
- Agent `system-health/provider-health`
- Agent `system-health/workflow-health`
- Agent `system-health/health-lead`
- Team `system-health/ragentic-health`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `goal-health` | small+tools |  |
| `health-lead` | medium+tools |  |
| `provider-health` | small+tools |  |
| `workflow-health` | small+tools |  |

## Source

ragentic-io/ragentic `examples/packs/ragentic-health.yaml` at ``. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
