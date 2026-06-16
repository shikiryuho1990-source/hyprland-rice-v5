#!/bin/bash
killall waybar 2>/dev/null || true
sleep 0.5
waybar &>/dev/null &
