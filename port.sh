#!/bin/bash


#Port that we listening on.
PORT=8080

#Filen där data sparas i containern
LOG_FILE="/app/data.log"

echo "Start listener on port $PORT" >> $LOG_FILE 2>&1

while true; do
	nc -lp $PORT

