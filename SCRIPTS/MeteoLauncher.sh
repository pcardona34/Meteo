#!/bin/bash

LOCATION="$1"
LANGOPTION="$2"

QUERY="wttr.in/${LOCATION}?lang=${LANGOPTION}"

#echo "$0 is launched"
#echo "LOCATION: ${LOCATION}"
#echo "LANGOPTION: ${LANGOPTION}"
#echo "QUERY: ${QUERY}"
#sleep 3

/usr/bin/curl "${QUERY}"
