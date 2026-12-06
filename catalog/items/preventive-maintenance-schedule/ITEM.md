---
title: "Preventive maintenance schedule"
kind: "Workflow"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"workflow","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Preventive maintenance schedule

Every Monday morning it raises the preventive maintenance work orders that fall due that week, from a task list you keep in the workflow (task, machine, every how many weeks). Orders are WorkOrder nodes, so they show on the maintenance work orders board; running it twice in a week raises nothing new.

Install: `ragentic install preventive-maintenance-schedule` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `plant/pm-schedule`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/preventive-maintenance-schedule.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
