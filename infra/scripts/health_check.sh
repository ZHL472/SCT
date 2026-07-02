#!/bin/bash
# 服务健康检查 + 告警
ENDPOINTS=(
    "http://localhost:8080/actuator/health|gateway"
    "http://localhost:8081/actuator/health|order-service"
    "http://localhost:8082/actuator/health|scheduler-service"
)
WEBHOOK=${ALERT_WEBHOOK:-""}

for ep in "${ENDPOINTS[@]}"; do
    IFS='|' read -r url name <<< "$ep"
    status=$(curl -sf -o /dev/null -w "%{http_code}" --max-time 5 "$url" || echo "000")
    if [ "$status" != "200" ]; then
        msg="[KYK-ALERT] $name health check failed (HTTP $status)"
        echo "$msg"
        if [ -n "$WEBHOOK" ]; then
            curl -s -X POST "$WEBHOOK" -H 'Content-Type: application/json' \
                -d "{\"msgtype\":\"text\",\"text\":{\"content\":\"$msg\"}}"
        fi
    fi
done
