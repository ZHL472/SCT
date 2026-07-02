-- V002 订单表 + 状态机支持
-- 2024-03-15

CREATE TABLE IF NOT EXISTS `t_order` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_no` VARCHAR(32) NOT NULL,
  `user_id` BIGINT NOT NULL,
  `scenic_id` BIGINT NOT NULL,
  `combo_id` BIGINT NOT NULL,
  `drone_id` BIGINT DEFAULT NULL,
  `route_id` BIGINT NOT NULL,
  `status` VARCHAR(20) NOT NULL DEFAULT 'UNPAID',
  `amount` DECIMAL(10,2) NOT NULL,
  `pay_time` DATETIME DEFAULT NULL,
  `transaction_id` VARCHAR(64) DEFAULT NULL COMMENT 'wx pay transaction_id',
  `dispatch_time` DATETIME DEFAULT NULL,
  `takeoff_time` DATETIME DEFAULT NULL,
  `land_time` DATETIME DEFAULT NULL,
  `deliver_time` DATETIME DEFAULT NULL,
  `cancel_reason` VARCHAR(256) DEFAULT NULL,
  `version` INT NOT NULL DEFAULT 0 COMMENT 'optimistic lock',
  `remark` VARCHAR(512) DEFAULT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  KEY `idx_user_status` (`user_id`, `status`),
  KEY `idx_drone` (`drone_id`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `t_order_state_log` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `from_state` VARCHAR(20) NOT NULL,
  `to_state` VARCHAR(20) NOT NULL,
  `event` VARCHAR(32) NOT NULL,
  `operator` VARCHAR(64) DEFAULT 'system',
  `detail` VARCHAR(512) DEFAULT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
