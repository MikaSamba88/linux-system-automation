#!/bin/bash


#Port that we listening on.
PORT=8080

#Filen där data sparas i containern
LOG_FILE="/app/data/data.log"

echo "Start listener on port $PORT" >> "$LOG_FILE" 2>&1

while true; do
	nc -lk -p $PORT | while read -r line; do
		TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
		echo "[$TIMESTAMP] $line" | tee -a "$LOG_FILE"
	done
	sleep 1
done

