#!/bin/env bash


#Port that we listening on.
PORT=6622

#Filen där data sparas i containern
LOG_FILE="/app/data.log"

echo "Start listener on port $PORT" >> $LOG_FILE 2>&1

while true; do
	nc -lp $PORT | while read line; do
		TIMESTAMP=$(+%Y-%m-%d %H:%M:%S)
		echo "[$TIMESTAMP] $line" | tee -a $LOG_FILE
	done
	sleep 1
done

