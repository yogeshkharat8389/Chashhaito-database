-- =====================================================================
--  CashHaiTo  -  MySQL schema
--  Run in MySQL Workbench: File > Open SQL Script > this file,
--  then press the lightning button (Ctrl+Shift+Enter).
--  Safe to run again: it never deletes existing data.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS cashhaito
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cashhaito;

-- ---------- users ----------
CREATE TABLE IF NOT EXISTS users (
  id             INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  phone          CHAR(10)      NOT NULL,
  name           VARCHAR(100)  NOT NULL,
  password_hash  VARCHAR(100)  NOT NULL,            -- bcrypt hash, never the real password
  photo          MEDIUMBLOB    NULL,                -- profile photo (small JPEG)
  photo_mime     VARCHAR(20)   NULL,
  photo_version  INT UNSIGNED  NOT NULL DEFAULT 0,  -- bumps on every change (cache busting)
  location       VARCHAR(255)  NULL,
  lat            DECIMAL(9,6)  NULL,
  lng            DECIMAL(9,6)  NULL,
  created_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- exchange requests ----------
CREATE TABLE IF NOT EXISTS requests (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id     INT UNSIGNED NOT NULL,
  type        ENUM('cash','phonepe') NOT NULL,       -- cash = "has cash, needs PhonePe"
  amount      INT UNSIGNED NOT NULL,
  area        VARCHAR(255) NOT NULL,
  note        VARCHAR(500) NULL,
  lat         DECIMAL(9,6) NULL,
  lng         DECIMAL(9,6) NULL,
  status      ENUM('open','completed') NOT NULL DEFAULT 'open',
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_requests_status_created (status, created_at),
  KEY idx_requests_user (user_id, status),
  CONSTRAINT fk_requests_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT chk_requests_amount CHECK (amount > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- wallet history ----------
CREATE TABLE IF NOT EXISTS transactions (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id     INT UNSIGNED NOT NULL,
  request_id  INT UNSIGNED NULL,
  kind        ENUM('sent','received') NOT NULL,
  amount      INT UNSIGNED NOT NULL,
  status      ENUM('completed') NOT NULL DEFAULT 'completed',
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_tx_user_created (user_id, created_at),
  CONSTRAINT fk_tx_user    FOREIGN KEY (user_id)    REFERENCES users (id)    ON DELETE CASCADE,
  CONSTRAINT fk_tx_request FOREIGN KEY (request_id) REFERENCES requests (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- messages from the Contact page ----------
CREATE TABLE IF NOT EXISTS contact_messages (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(100)  NOT NULL,
  email       VARCHAR(254)  NOT NULL,
  message     VARCHAR(2000) NOT NULL,
  ip          VARCHAR(45)   NULL,
  read_at     TIMESTAMP     NULL,                 -- when the admin opened it
  reply       VARCHAR(5000) NULL,                 -- the admin's e-mail reply
  replied_at  TIMESTAMP     NULL,
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- OPTIONAL (recommended on a real server): a dedicated MySQL user instead of root.
-- Uncomment, change the password, then put the same values in .env
--
-- CREATE USER IF NOT EXISTS 'cashhaito_app'@'localhost' IDENTIFIED BY 'a-strong-password';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON cashhaito.* TO 'cashhaito_app'@'localhost';
-- FLUSH PRIVILEGES;
-- ---------------------------------------------------------------------
