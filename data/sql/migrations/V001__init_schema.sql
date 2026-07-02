-- V001 初始化核心表结构
-- 2024-03-12

CREATE TABLE IF NOT EXISTS `t_user` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `openid` VARCHAR(64) NOT NULL,
  `union_id` VARCHAR(64) DEFAULT NULL,
  `nickname` VARCHAR(128) DEFAULT NULL,
  `avatar_url` VARCHAR(512) DEFAULT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `session_key` VARCHAR(128) DEFAULT NULL,
  `status` TINYINT NOT NULL DEFAULT 1,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_openid` (`openid`),
  KEY `idx_phone` (`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `t_scenic` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `province` VARCHAR(32) DEFAULT NULL,
  `city` VARCHAR(32) DEFAULT NULL,
  `address` VARCHAR(256) DEFAULT NULL,
  `lng` DECIMAL(10,7) DEFAULT NULL,
  `lat` DECIMAL(10,7) DEFAULT NULL,
  `geofence` JSON DEFAULT NULL COMMENT 'GeoJSON polygon',
  `status` TINYINT NOT NULL DEFAULT 1,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_city` (`city`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `t_drone` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `sn` VARCHAR(64) NOT NULL,
  `model` VARCHAR(64) NOT NULL,
  `hangar_id` BIGINT DEFAULT NULL,
  `scenic_id` BIGINT NOT NULL,
  `battery_level` INT DEFAULT 100,
  `status` VARCHAR(20) NOT NULL DEFAULT 'IDLE',
  `lng` DECIMAL(10,7) DEFAULT NULL,
  `lat` DECIMAL(10,7) DEFAULT NULL,
  `alt` DECIMAL(8,2) DEFAULT 0,
  `firmware_ver` VARCHAR(32) DEFAULT NULL,
  `total_flights` INT DEFAULT 0,
  `success_flights` INT DEFAULT 0,
  `last_heartbeat` DATETIME DEFAULT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_sn` (`sn`),
  KEY `idx_scenic_status` (`scenic_id`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `t_route` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `scenic_id` BIGINT NOT NULL,
  `waypoints` JSON NOT NULL COMMENT 'waypoint array [{lng,lat,alt,speed,gimbal_pitch,actions}]',
  `est_duration` INT NOT NULL COMMENT 'seconds',
  `est_distance` INT NOT NULL COMMENT 'meters',
  `min_battery` INT NOT NULL DEFAULT 40 COMMENT 'minimum battery pct required',
  `status` TINYINT NOT NULL DEFAULT 0 COMMENT '0=draft 1=tested 2=published',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_scenic` (`scenic_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `t_combo` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `scenic_id` BIGINT NOT NULL,
  `route_id` BIGINT NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `duration` INT NOT NULL COMMENT 'minutes',
  `description` TEXT DEFAULT NULL,
  `cover_url` VARCHAR(512) DEFAULT NULL,
  `sort_order` INT DEFAULT 0,
  `status` TINYINT NOT NULL DEFAULT 1,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_scenic_status` (`scenic_id`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
