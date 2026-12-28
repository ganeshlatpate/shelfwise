-- Views store the query, not the data.
DROP VIEW IF EXISTS overdue_loans;
CREATE VIEW overdue_loans AS
SELECT l.loan_id, m.full_name, b.title, l.due_on
FROM loans AS l
JOIN members AS m ON m.member_id = l.member_id
JOIN books   AS b ON b.book_id   = l.book_id
WHERE l.returned_on IS NULL
  AND l.due_on < date('now', 'localtime');

DROP VIEW IF EXISTS member_activity;
CREATE VIEW member_activity AS
SELECT m.member_id,
       m.full_name,
       COUNT(l.loan_id) AS total_loans,
       COUNT(l.loan_id) - COUNT(l.returned_on) AS books_out,
       MAX(l.loaned_on) AS last_loan_on
FROM members AS m
LEFT JOIN loans AS l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name;
