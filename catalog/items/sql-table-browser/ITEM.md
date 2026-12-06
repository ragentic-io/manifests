---
title: "Table browser for a SQL connection"
kind: "Bundle"
categories: ["analytics","cloud"]
labels: {"audience":"data","category":"analytics","domain":"data","kind":"bundle","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Table browser for a SQL connection

A page that shows how many rows one table of a SQL connection has and the first fifty of them, read when the page opens and kept for a minute. The connection and the table are settings; the test rendered it over SQLite's own schema table under two connection names. It uses LIMIT, so it suits SQLite, Postgres, MySQL, ClickHouse and the warehouses, not SQL Server.

Install: `ragentic install sql-table-browser` (version 1.0.0, publisher ragentic).

## Contents

- Site `automation/table-browser`
- Page `automation/table-browser-rows`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/sql-table-browser.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
