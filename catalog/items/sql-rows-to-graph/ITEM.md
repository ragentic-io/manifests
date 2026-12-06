---
title: "SQL query rows to graph nodes"
kind: "Workflow"
categories: ["analytics","cloud"]
labels: {"audience":"data","category":"analytics","domain":"data","kind":"workflow","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# SQL query rows to graph nodes

Runs one SELECT on a SQL connection every hour and keeps each row as a node in the workspace graph, so agents and pages can use the data without the database. The connection, query, label and key are settings; the test ran it against a SQLite connection with two different queries.

Install: `ragentic install sql-rows-to-graph` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/sql-rows-to-graph`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/sql-rows-to-graph.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
