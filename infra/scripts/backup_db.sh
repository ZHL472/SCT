#!/bin/bash
set -euo pipefail

BACKUP_DIR="/data/backups/mysql/$(date +%Y%m%d)"
mkdir -p $BACKUP_DIR

DATABASES="kyk_order kyk_user kyk_file"
for db in $DATABASES; do
    echo "Backing up $db..."
    mysqldump -h ${MYSQL_HOST} -u ${MYSQL_USER} -p${MYSQL_PWD} \
        --single-transaction --routines --triggers \
        $db | gzip > $BACKUP_DIR/${db}.sql.gz
done

# 清理30天前的备份
find /data/backups/mysql -type d -mtime +30 -exec rm -rf {} +
echo "Backup complete: $BACKUP_DIR"
