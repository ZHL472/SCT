-- V003 媒体和成品表
-- 2024-03-18

CREATE TABLE IF NOT EXISTS `t_media_raw` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `drone_sn` VARCHAR(64) NOT NULL,
  `file_key` VARCHAR(256) NOT NULL COMMENT 'OSS object key',
  `file_size` BIGINT DEFAULT 0,
  `duration` INT DEFAULT NULL COMMENT 'seconds',
  `resolution` VARCHAR(16) DEFAULT NULL,
  `fps` INT DEFAULT NULL,
  `codec` VARCHAR(16) DEFAULT NULL,
  `upload_status` TINYINT DEFAULT 0,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_order` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `t_product` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `template_id` BIGINT DEFAULT NULL,
  `file_key` VARCHAR(256) NOT NULL,
  `thumbnail_key` VARCHAR(256) DEFAULT NULL,
  `duration` INT DEFAULT NULL,
  `resolution` VARCHAR(16) DEFAULT NULL,
  `quality_score` DECIMAL(5,3) DEFAULT NULL,
  `processing_ms` BIGINT DEFAULT NULL,
  `status` TINYINT NOT NULL DEFAULT 0 COMMENT '0=processing 1=done 2=failed',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_order` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `t_template` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(64) NOT NULL,
  `scenic_id` BIGINT DEFAULT NULL,
  `slots` JSON NOT NULL COMMENT '[{slot_idx, semantic_tag, min_dur, max_dur}]',
  `bgm_key` VARCHAR(256) DEFAULT NULL,
  `transition_type` VARCHAR(32) DEFAULT 'crossfade',
  `resolution` VARCHAR(16) DEFAULT '1920x1080',
  `status` TINYINT NOT NULL DEFAULT 1,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
