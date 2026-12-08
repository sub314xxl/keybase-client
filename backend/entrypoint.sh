#!/bin/sh
set -e
cd /opt/pgpbase

if [ -z "$(ls -A tls 2>/dev/null)" ]; then
    make certs
fi

make run

tail -F logs/*.log
