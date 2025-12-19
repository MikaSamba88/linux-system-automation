#basImage med en liten Alpine Linux
FROM alpine:latest

#Installera Bash
RUN apk add --no-cache bash netcat-openbsd

#arbetskatalog för scriptet och för loggfilen
WORKDIR /app

#kopiera skriptet till katalogen app
COPY port.sh /app/

#gör scriptet så att det blir körbart
RUN chmod +x /app/port.sh

#exponera porten så vi kan få information
EXPOSE 8080

#scriptet ska va entrypoint
ENTRYPOINT ["/app/port.sh"]

