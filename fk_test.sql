-- This insert SHOULD FAIL: member 999 does not exist.
-- Expected error: FOREIGN KEY constraint failed
PRAGMA foreign_keys = ON;

INSERT INTO loans (book_id, member_id, loaned_on, due_on)
VALUES (1, 999, '2026-12-28', '2027-01-11');
