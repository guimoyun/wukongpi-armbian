#!/bin/bash

RELEASE=$1
LINUXFAMILY=$2
BOARD=$3
BUILD_DESKTOP=$4

if [[ "$BOARD" == "wukongpih3" ]]; then
    install -d -m 0755 /lib/firmware/xr819
    install -m 0644 /tmp/overlay/lib/firmware/xr819/*.bin /lib/firmware/xr819/
fi
