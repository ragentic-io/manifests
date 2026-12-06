---
title: "Agency project delivery team"
kind: "Team"
categories: ["operations"]
labels: {"audience":"operations","category":"operations","domain":"project-management","kind":"team","needs.model":"true","origin":"agency-agents","tested":"validated"}
---
# Agency project delivery team

Runs a project from spec to delivery: breaks the spec into tasks, keeps the plan, risks and stakeholders in step, ties every change to a ticket and records decisions and action items from each meeting.

Install: `ragentic install agency-team-delivery` (version 1.0.0, publisher agency-agents).

## Contents

- Agent `agency/project-management-project-shepherd`
- Agent `agency/project-management-jira-workflow-steward`
- Agent `agency/project-management-meeting-notes-specialist`
- Agent `agency/project-manager-senior`
- Team `agency/delivery`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `project-management-jira-workflow-steward` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `project-management-meeting-notes-specialist` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `project-management-project-shepherd` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `project-manager-senior` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `project-management` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
