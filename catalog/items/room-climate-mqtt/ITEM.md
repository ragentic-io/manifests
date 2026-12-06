---
title: "Room temperature and humidity from MQTT sensors"
kind: "Bundle"
categories: ["iot","home"]
labels: {"audience":"household","category":"iot","domain":"home-automation","kind":"bundle","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Room temperature and humidity from MQTT sensors

Keeps the latest temperature, humidity and battery of each room sensor that publishes to your MQTT broker, such as Zigbee sensors through Zigbee2MQTT, and shows them on a page with the last readings drawn as a chart. It waits for an MQTT connection in Ragentic and for your sensors to publish.

Install: `ragentic install room-climate-mqtt` (version 1.0.0, publisher ragentic).

## Contents

- Stream `home/room-climate`
- Site `home/rooms`
- Page `home/rooms-climate`

## Source

ragentic-io/manifests `catalog/sources/ragentic/household/room-climate-mqtt.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
