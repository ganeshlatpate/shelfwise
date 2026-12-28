-- Highlight and run ONE statement at a time, top to bottom.

-- 1. Start without the index
DROP INDEX IF EXISTS idx_loans_member;

-- 2. Plan before: SCAN loans
EXPLAIN QUERY PLAN SELECT * FROM loans WHERE member_id = 3;

-- 3. Add the index
CREATE INDEX idx_loans_member ON loans (member_id);

-- 4. Plan after: SEARCH loans USING INDEX idx_loans_member
EXPLAIN QUERY PLAN SELECT * FROM loans WHERE member_id = 3;
