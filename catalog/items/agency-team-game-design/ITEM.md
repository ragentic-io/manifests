---
title: "Agency game design team"
kind: "Team"
categories: ["media","software-development"]
labels: {"audience":"developer","category":"media","domain":"game-development","kind":"team","needs.model":"true","origin":"agency-agents","tested":"validated"}
---
# Agency game design team

Designs a game before and during production: core loop and mechanics, levels, story and dialogue, in-game economy, audio and the art-to-engine budgets.

Install: `ragentic install agency-team-game-design` (version 1.0.0, publisher agency-agents).

## Contents

- Agent `agency/game-designer`
- Agent `agency/economy-designer`
- Agent `agency/game-audio-engineer`
- Agent `agency/level-designer`
- Agent `agency/narrative-designer`
- Agent `agency/technical-artist`
- Team `agency/game-design`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `economy-designer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `game-audio-engineer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `game-designer` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `level-designer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `narrative-designer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `technical-artist` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `game-development` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
