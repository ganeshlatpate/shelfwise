-- Librarian report. "Today" is fixed at 2026-12-28 so results do not change.

-- Q1. Which 5 months were the busiest?
SELECT substr(loaned_on, 1, 7) AS month, COUNT(*) AS loans
FROM loans
GROUP BY month
ORDER BY loans DESC, month DESC
LIMIT 5;

-- Q2. Which 5 books are borrowed most?
SELECT b.title, COUNT(*) AS loans
FROM books AS b
JOIN loans AS l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY loans DESC, b.title
LIMIT 5;

-- Q3. Which genres are borrowed least, per book held?
SELECT b.genre,
       COUNT(DISTINCT b.book_id) AS books,
       COUNT(l.loan_id) AS loans,
       ROUND(COUNT(l.loan_id) * 1.0 / COUNT(DISTINCT b.book_id), 1) AS loans_per_book
FROM books AS b
LEFT JOIN loans AS l ON l.book_id = b.book_id
GROUP BY b.genre
ORDER BY loans_per_book, b.genre;

-- Q4. Which 5 members borrow the most?
SELECT full_name, total_loans, books_out, last_loan_on
FROM member_activity
ORDER BY total_loans DESC, full_name
LIMIT 5;

-- Q5. Which members have the most late or overdue loans?
SELECT m.full_name,
       COUNT(*) AS late_loans,
       SUM(f.days_late) AS total_days_late
FROM fines AS f
JOIN loans   AS l ON l.loan_id = f.loan_id
JOIN members AS m ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
ORDER BY late_loans DESC, total_days_late DESC
LIMIT 5;

-- Q6. What share of returned loans came back late?
SELECT COUNT(*) AS returned_loans,
       SUM(returned_on > due_on) AS late,
       ROUND(100.0 * SUM(returned_on > due_on) / COUNT(*), 1) AS late_percent
FROM loans
WHERE returned_on IS NOT NULL;

-- Q7. Which books are overdue, and who has them?
SELECT b.title, m.full_name, l.due_on,
       CAST(julianday('2026-12-28') - julianday(l.due_on) AS INTEGER) AS days_overdue
FROM loans AS l
JOIN books   AS b ON b.book_id = l.book_id
JOIN members AS m ON m.member_id = l.member_id
WHERE l.returned_on IS NULL AND l.due_on < '2026-12-28'
ORDER BY days_overdue DESC;

-- Q8. Which books have never been borrowed?
SELECT b.title, a.author_name, b.genre
FROM books AS b
JOIN authors AS a ON a.author_id = b.author_id
LEFT JOIN loans AS l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.title;

-- Q9. Which cities borrow the most per member?
SELECT m.city,
       COUNT(DISTINCT m.member_id) AS members,
       COUNT(l.loan_id) AS loans,
       ROUND(COUNT(l.loan_id) * 1.0 / COUNT(DISTINCT m.member_id), 1) AS loans_per_member
FROM members AS m
LEFT JOIN loans AS l ON l.member_id = m.member_id
GROUP BY m.city
ORDER BY loans_per_member DESC, m.city;

-- Q10. How much does each member owe in fines?
SELECT m.full_name, SUM(f.amount_inr) AS owed_inr
FROM fines AS f
JOIN loans   AS l ON l.loan_id = f.loan_id
JOIN members AS m ON m.member_id = l.member_id
WHERE f.paid_on IS NULL
GROUP BY m.member_id, m.full_name
ORDER BY owed_inr DESC;
