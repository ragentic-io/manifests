---
title: "Chart of a SQL query"
kind: "Artifact"
categories: ["analytics","cloud"]
labels: {"audience":"data","category":"analytics","domain":"data","kind":"artifact","needs.connection":"true","origin":"ragentic","tested":"installed"}
---
# Chart of a SQL query

A Gallery page that runs one read-only query on a SQL connection of yours and draws its rows as a chart and a table, kept for five minutes between reads. The query must return a label column and a value column. It waits for a data connector that speaks SQL (Postgres, MySQL, SQLite, ClickHouse, SQL Server or a warehouse).

Install: `ragentic install sql-chart` (version 1.0.1, publisher ragentic).

## Contents

- Artifact `default/sql-chart`

## Source

ragentic-io/manifests `catalog/sources/ragentic/gallery/sql-chart.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
