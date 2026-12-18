-- =====================================================================
--  CashHaiTo CHAT  -  separate MySQL database  (cashhaito_chat)
--  Run in MySQL Workbench: File > Open SQL Script > this file, press the
--  lightning button.  Safe to run again: it never deletes existing data.
--
--  End-to-end encryption: the browser encrypts every message BEFORE it is
--  sent. This database only ever stores ciphertext (unreadable bytes) and
--  public keys. Nobody with database access - including the admin - can
--  read a chat.
--  Users live in the main database (cashhaito); chat only stores their id.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS cashhaito_chat
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cashhaito_chat;

-- ---------- one row per user: public key + password-wrapped private-key backup ----------
CREATE TABLE IF NOT EXISTS chat_keys (
  user_id      INT UNSIGNED   NOT NULL,
  public_key   VARBINARY(100) NOT NULL,   -- ECDH P-256 public key (65 bytes)
  wrapped_key  BLOB           NOT NULL,   -- private key, AES-GCM encrypted in the browser with the user's password
  wrap_salt    VARBINARY(32)  NOT NULL,
  wrap_iv      VARBINARY(16)  NOT NULL,
  kdf_iter     INT UNSIGNED   NOT NULL,
  created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- a conversation between exactly two users (user_lo < user_hi) ----------
CREATE TABLE IF NOT EXISTS conversations (
  id               INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  user_lo          INT UNSIGNED    NOT NULL,
  user_hi          INT UNSIGNED    NOT NULL,
  last_message_id  BIGINT UNSIGNED NULL,
  last_message_at  TIMESTAMP       NULL DEFAULT NULL,
  created_at       TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_pair (user_lo, user_hi),
  KEY idx_lo (user_lo, last_message_at),
  KEY idx_hi (user_hi, last_message_at),
  CONSTRAINT chk_pair CHECK (user_lo < user_hi)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- messages: ciphertext only ----------
CREATE TABLE IF NOT EXISTS messages (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  conversation_id  INT UNSIGNED    NOT NULL,
  sender_id        INT UNSIGNED    NOT NULL,
  ciphertext       BLOB            NOT NULL,        -- AES-256-GCM output, unreadable without the users' keys
  iv               VARBINARY(16)   NOT NULL,
  created_at       TIMESTAMP(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  delivered_at     TIMESTAMP(3)    NULL DEFAULT NULL,
  read_at          TIMESTAMP(3)    NULL DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_conv (conversation_id, id),
  KEY idx_unread (conversation_id, sender_id, read_at),
  KEY idx_created (created_at),
  CONSTRAINT fk_msg_conv FOREIGN KEY (conversation_id) REFERENCES conversations (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- "last seen": when each user was last connected (no message data) ----------
CREATE TABLE IF NOT EXISTS chat_presence (
  user_id    INT UNSIGNED NOT NULL,
  last_seen  TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
