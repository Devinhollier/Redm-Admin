CREATE TABLE IF NOT EXISTS strp_admin (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,

    steam_id   VARCHAR(64) NOT NULL,
    steam_name VARCHAR(100) NOT NULL,
    license VARCHAR(100) NOT NULL,
    ip VARCHAR(64) NOT NULL,
    discord_id VARCHAR(32) DEFAULT NULL

    jail JSON DEFAULT NULL,
    ban  JSON DEFAULT NULL,

    warns        JSON NOT NULL DEFAULT (JSON_ARRAY()),
    ban_history  JSON NOT NULL DEFAULT (JSON_ARRAY()),
    warn_history JSON NOT NULL DEFAULT (JSON_ARRAY()),

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY uq_admin_steam (steam_id)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci;


ALTER TABLE characters
ADD COLUMN custom_mask_id INT NULL,
ADD COLUMN alias_in_queue VARCHAR(255) NULL,
ADD COLUMN alias_granted TINYINT(1) NOT NULL DEFAULT 0;

/*
  jail { startTime, endTime, duration, reason }
  ban { startTime, endTime, duration, reason }
  warns {warn1{date, reason}, warn2{date, reason}}
  historyBans { ban1{startTime, endTime, duration, reason }, ban2{start, end, duration, reason}
  historyWarns {warn1{date, reason}, warn2{date, reason}}
*/