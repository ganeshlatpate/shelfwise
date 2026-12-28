-- Week 3. Run schema.sql, seed.sql, seed_more.sql and views.sql first.

-- S1. Which members borrowed more books than the average member?
SELECT m.full_name, COUNT(*) AS loan_count
FROM members AS m
JOIN loans AS l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
HAVING COUNT(*) > (SELECT COUNT(*) * 1.0 / (SELECT COUNT(*) FROM members) FROM loans)
ORDER BY loan_count DESC;

-- S2. Which books have never been borrowed?
SELECT title
FROM books
WHERE book_id NOT IN (SELECT book_id FROM loans)
ORDER BY title;

-- S3. Which members have a book out right now?
SELECT full_name
FROM members
WHERE member_id IN (SELECT member_id FROM loans WHERE returned_on IS NULL)
ORDER BY full_name;

-- C1. S1 rewritten with a CTE: count first, then compare with the average.
WITH loan_counts AS (
    SELECT m.member_id, m.full_name, COUNT(l.loan_id) AS loan_count
    FROM members AS m
    LEFT JOIN loans AS l ON l.member_id = m.member_id
    GROUP BY m.member_id, m.full_name
)
SELECT full_name, loan_count
FROM loan_counts
WHERE loan_count > (SELECT AVG(loan_count) FROM loan_counts)
ORDER BY loan_count DESC;

-- V1. Overdue books (changes as dates pass).
SELECT * FROM overdue_loans ORDER BY due_on;

-- V2. Activity of each member.
SELECT * FROM member_activity ORDER BY total_loans DESC;

-- Stretch. Rank members by number of loans within each month.
WITH monthly AS (
    SELECT substr(loaned_on, 1, 7) AS month, member_id, COUNT(*) AS loan_count
    FROM loans
    GROUP BY month, member_id
)
SELECT month,
       m.full_name,
       loan_count,
       RANK() OVER (PARTITION BY month ORDER BY loan_count DESC) AS month_rank
FROM monthly
JOIN members AS m ON m.member_id = monthly.member_id
ORDER BY month, month_rank, m.full_name;
