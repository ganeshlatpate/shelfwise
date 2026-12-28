-- Week 1 queries (updated for the authors table). Run one at a time in DB Browser's "Execute SQL" tab.

-- Q1. Which books were published from 2000 onwards, newest first?
-- Expect 5 rows, starting with Project Hail Mary.
SELECT b.title, a.author_name, b.published_year
FROM books AS b
JOIN authors AS a ON a.author_id = b.author_id
WHERE published_year >= 2000
ORDER BY published_year DESC, title;

-- Q2. What are the 5 oldest books in the library?
-- Expect 5 rows, starting with Pride and Prejudice.
SELECT title, published_year
FROM books
ORDER BY published_year
LIMIT 5;

-- Q3. Which book titles start with "The"?
-- Expect 8 rows.
SELECT b.title, a.author_name
FROM books AS b
JOIN authors AS a ON a.author_id = b.author_id
WHERE title LIKE 'The %'
ORDER BY title;

-- Q4. Which members live in Pune, in the order they joined?
-- Expect 4 rows: Aarav, Rohan, Priya, Neel.
SELECT full_name, joined_on
FROM members
WHERE city = 'Pune'
ORDER BY joined_on;

-- Q5. Who joined during 2026?
-- Expect 4 rows.
SELECT full_name, city, joined_on
FROM members
WHERE joined_on LIKE '2026-%'
ORDER BY joined_on;

-- Q6. Which loans have not been returned yet?
-- Expect 6 rows. NULL is tested with IS NULL, never with = NULL.
SELECT loan_id, book_id, member_id, loaned_on, due_on
FROM loans
WHERE returned_on IS NULL
ORDER BY due_on;

-- Q7. Which loans were overdue on 2026-12-28?
-- Expect 3 rows (loans 20, 22, 23). The date is fixed so the result never changes.
SELECT loan_id, book_id, member_id, due_on
FROM loans
WHERE returned_on IS NULL
  AND due_on < '2026-12-28'
ORDER BY due_on;

-- Q8. What are the 5 most recent loans?
-- Expect loans 27, 26, 25, 24, 23.
SELECT loan_id, book_id, member_id, loaned_on
FROM loans
ORDER BY loaned_on DESC
LIMIT 5;

-- Stretch goal: all Science Fiction books, sorted by publication year.
-- Expect 5 rows, from Frankenstein to Project Hail Mary.
SELECT b.title, a.author_name, b.published_year
FROM books AS b
JOIN authors AS a ON a.author_id = b.author_id
WHERE genre = 'Science Fiction'
ORDER BY published_year;
