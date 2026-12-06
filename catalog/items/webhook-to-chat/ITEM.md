---
title: "Webhook to a chat channel"
kind: "Workflow"
categories: ["communication","operations"]
labels: {"audience":"operations","category":"communication","domain":"communication","kind":"workflow","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Webhook to a chat channel

Gives you a webhook address and posts each JSON payload it receives to one channel, as a line of text you write with the payload's fields in it. The chat connection and channel are settings, so the same workflow posts to Slack, Discord or Microsoft Teams; the test ran it with an in-memory bus standing in for the chat connection. It waits for something to post to it.

Install: `ragentic install webhook-to-chat` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/webhook-to-chat`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/webhook-to-chat.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
