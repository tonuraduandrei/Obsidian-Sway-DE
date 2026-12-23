#!/usr/bin/env bash
rofi -dmenu -password -p "Sudo Password" \
  -theme-str 'window {width: 400px;} listview {enabled: false;} entry {placeholder: "Enter password...";}'
