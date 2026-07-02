#!/bin/bash
# 模拟主库宕机触发failover
set -euo pipefail

MASTER_CONTAINER=${1:-"kyk-mysql-master"}

echo "[$(date)] Stopping MySQL master: $MASTER_CONTAINER"
docker stop $MASTER_CONTAINER
echo "[$(date)] Waiting 30s for failover detection..."
sleep 30
echo "[$(date)] Verifying slave promotion..."
docker exec kyk-mysql-slave mysql -u root -p${MYSQL_ROOT_PWD} -e "SHOW SLAVE STATUS\G" | grep -E "Slave_IO|Slave_SQL"
echo "[$(date)] Restarting original master as new slave"
docker start $MASTER_CONTAINER
