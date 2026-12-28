-- Fines at Rs 5 per day late, as of the report date 2026-12-28.
DELETE FROM fines;

INSERT INTO fines (loan_id, days_late, amount_inr)
SELECT loan_id, days_late, days_late * 5
FROM (
    SELECT loan_id,
           CAST(julianday(COALESCE(returned_on, '2026-12-28')) - julianday(due_on) AS INTEGER) AS days_late
    FROM loans
)
WHERE days_late > 0;
