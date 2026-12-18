-- =====================================================================
--  CashHaiTo  -  notifications (bell icon) + contact-message replies
--  Lives in the main database. Safe to run again.
-- =====================================================================
USE cashhaito;

-- bell notifications for normal users (message text is NEVER stored here: chat is end-to-end encrypted)
CREATE TABLE IF NOT EXISTS notifications (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id     INT UNSIGNED    NOT NULL,
  type        VARCHAR(20)     NOT NULL,                -- message | system
  ref         INT UNSIGNED    NULL,                    -- conversation id for type=message
  title       VARCHAR(120)    NOT NULL,
  link        VARCHAR(120)    NULL,
  cnt         INT UNSIGNED    NOT NULL DEFAULT 1,      -- how many new messages are grouped in this notification
  read_at     TIMESTAMP       NULL,
  created_at  TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_n_user (user_id, read_at, updated_at),
  KEY idx_n_ref (user_id, type, ref, read_at),
  CONSTRAINT fk_n_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- bell notifications for the admin panel
CREATE TABLE IF NOT EXISTS admin_notifications (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  type        VARCHAR(20)     NOT NULL,                -- contact | user | request
  title       VARCHAR(160)    NOT NULL,
  body        VARCHAR(255)    NULL,
  tab         VARCHAR(20)     NOT NULL,                -- admin tab to open
  read_at     TIMESTAMP       NULL,
  created_at  TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_an_read (read_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
