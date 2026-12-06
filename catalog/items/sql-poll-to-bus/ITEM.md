---
title: "New SQL rows to a bus"
kind: "Stream"
categories: ["analytics","cloud"]
labels: {"audience":"data","category":"analytics","domain":"data","kind":"stream","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# New SQL rows to a bus

Polls a SQL connection with a query that has a cursor and publishes each new row once on a bus subject, so a database table becomes a feed other streams and workflows can follow. The SQL connection, query, cursor, bus connection and subject are settings; the test ran it with a SQLite connection and an in-memory bus.

Install: `ragentic install sql-poll-to-bus` (version 1.0.0, publisher ragentic).

## Contents

- Stream `automation/sql-poll-to-bus`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/sql-poll-to-bus.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
