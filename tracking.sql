-- =====================================================================
--  CashHaiTo  -  website traffic tracking (used by the admin dashboard)
--  Lives in the main database. Safe to run again.
--  No IP addresses are stored: only a random visitor id, the page and device type.
-- =====================================================================
USE cashhaito;

CREATE TABLE IF NOT EXISTS page_views (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  visitor     CHAR(24)        NOT NULL,                 -- random id kept in the visitor's browser
  user_id     INT UNSIGNED    NULL,                     -- set when the visitor is logged in
  path        VARCHAR(160)    NOT NULL,
  referrer    VARCHAR(120)    NULL,
  device      ENUM('mobile','tablet','desktop') NOT NULL DEFAULT 'desktop',
  created_at  TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_pv_created (created_at),
  KEY idx_pv_visitor (visitor, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
