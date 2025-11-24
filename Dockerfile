FROM maven:3.9.6-amazoncorretto-17 AS build

WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mvn clean package -DskipTests

FROM amazoncorretto:17-alpine

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

RUN apk add --no-cache python3 py3-pip \
    && pip install --no-cache-dir --break-system-packages mcp-proxy \
    && printf '%s\n' \
        '#!/bin/sh' \
        'set -e' \
        'HOST="${MCP_PROXY_HOST:-0.0.0.0}"' \
        'PORT="${MCP_PROXY_PORT:-8085}"' \
        'exec mcp-proxy --host="${HOST}" --port="${PORT}" --pass-environment -- java -jar /app/app.jar' \
        > /usr/local/bin/start-proxied-server.sh \
    && chmod +x /usr/local/bin/start-proxied-server.sh

ENV DISCORD_TOKEN=""
ENV DISCORD_GUILD_ID=""
ENV MCP_PROXY_HOST="0.0.0.0"
ENV MCP_PROXY_PORT="8085"

EXPOSE 8085

ENTRYPOINT ["/usr/local/bin/start-proxied-server.sh"]
