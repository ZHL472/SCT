-- V005: partition telemetry_log by month for query performance
CREATE TABLE IF NOT EXISTS `telemetry_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `drone_sn` varchar(32) NOT NULL,
  `msg_type` tinyint NOT NULL COMMENT '0=position 1=battery 2=event',
  `payload` json NOT NULL,
  `received_at` datetime(3) NOT NULL,
  PRIMARY KEY (`id`, `received_at`),
  KEY `idx_sn_time` (`drone_sn`, `received_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
PARTITION BY RANGE (TO_DAYS(`received_at`)) (
  PARTITION p202405 VALUES LESS THAN (TO_DAYS('2024-06-01')),
  PARTITION p202406 VALUES LESS THAN (TO_DAYS('2024-07-01')),
  PARTITION p202407 VALUES LESS THAN (TO_DAYS('2024-08-01')),
  PARTITION p202408 VALUES LESS THAN (TO_DAYS('2024-09-01')),
  PARTITION p_future VALUES LESS THAN MAXVALUE
);
