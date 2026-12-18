-- =====================================================================
--  OPTIONAL demo listings so the Browse page is not empty.
--  These demo people cannot log in (no real password). Skip on production.
--  Safe to run more than once.
-- =====================================================================
USE cashhaito;

INSERT IGNORE INTO users (phone, name, password_hash, created_at) VALUES
  ('9876543210', 'Rahul Sharma', '!demo-account-no-login', '2024-04-10 10:00:00'),
  ('9822012345', 'Priya Patil',  '!demo-account-no-login', '2025-01-12 10:00:00'),
  ('9890011223', 'Amit Kumar',   '!demo-account-no-login', '2025-06-05 10:00:00'),
  ('9765432100', 'Sneha Desai',  '!demo-account-no-login', '2025-03-18 10:00:00'),
  ('9811122233', 'Vikram Singh', '!demo-account-no-login', '2025-02-22 10:00:00');

INSERT INTO requests (user_id, type, amount, area, note)
SELECT u.id, 'cash', 15000, 'FC Road, Shivajinagar, Pune', 'Need PhonePe balance urgently. Can meet nearby.'
FROM users u WHERE u.phone = '9876543210' AND NOT EXISTS (SELECT 1 FROM requests r WHERE r.user_id = u.id);

INSERT INTO requests (user_id, type, amount, area, note)
SELECT u.id, 'phonepe', 20000, 'Kothrud, Pune', 'Need cash today evening.'
FROM users u WHERE u.phone = '9822012345' AND NOT EXISTS (SELECT 1 FROM requests r WHERE r.user_id = u.id);

INSERT INTO requests (user_id, type, amount, area, note)
SELECT u.id, 'cash', 8500, 'Hinjewadi, Pune', 'Can meet at a public place.'
FROM users u WHERE u.phone = '9890011223' AND NOT EXISTS (SELECT 1 FROM requests r WHERE r.user_id = u.id);

INSERT INTO requests (user_id, type, amount, area, note)
SELECT u.id, 'phonepe', 12000, 'Baner, Pune', 'Prefer morning hours.'
FROM users u WHERE u.phone = '9765432100' AND NOT EXISTS (SELECT 1 FROM requests r WHERE r.user_id = u.id);

INSERT INTO requests (user_id, type, amount, area, note)
SELECT u.id, 'cash', 25000, 'Viman Nagar, Pune', 'Cash ready, PhonePe transfer needed.'
FROM users u WHERE u.phone = '9811122233' AND NOT EXISTS (SELECT 1 FROM requests r WHERE r.user_id = u.id);
