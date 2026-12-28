-- Week 2 queries. Run one at a time.

-- J1. Who borrowed which book? (29 rows)
SELECT l.loan_id, m.full_name, b.title, l.loaned_on
FROM loans AS l
INNER JOIN members AS m ON m.member_id = l.member_id
INNER JOIN books   AS b ON b.book_id   = l.book_id
ORDER BY l.loaned_on;

-- J2. Which books are out now, and who has them? (6 rows)
SELECT b.title, m.full_name, l.due_on
FROM loans AS l
INNER JOIN members AS m ON m.member_id = l.member_id
INNER JOIN books   AS b ON b.book_id   = l.book_id
WHERE l.returned_on IS NULL
ORDER BY l.due_on;

-- J3. Who is the main author of each book? (23 rows)
SELECT b.title, a.author_name
FROM books AS b
INNER JOIN authors AS a ON a.author_id = b.author_id
ORDER BY a.author_name, b.title;

-- J4. Which books were returned late, and by whom? (4 rows)
SELECT m.full_name, b.title, l.due_on, l.returned_on
FROM loans AS l
INNER JOIN members AS m ON m.member_id = l.member_id
INNER JOIN books   AS b ON b.book_id   = l.book_id
WHERE l.returned_on > l.due_on
ORDER BY l.returned_on;

-- L1. Which books have never been borrowed? (6 rows)
SELECT b.book_id, b.title
FROM books AS b
LEFT JOIN loans AS l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.book_id;

-- G1. How many books are in each genre?
SELECT genre, COUNT(*) AS book_count
FROM books
GROUP BY genre
ORDER BY book_count DESC, genre;

-- G2. How many loans has each member made? (12 rows)
SELECT m.full_name, COUNT(l.loan_id) AS loan_count
FROM members AS m
LEFT JOIN loans AS l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
ORDER BY loan_count DESC, m.full_name;

-- G3. Which members have more than 3 loans? (2 rows)
SELECT m.full_name, COUNT(*) AS loan_count
FROM members AS m
INNER JOIN loans AS l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
HAVING COUNT(*) > 3
ORDER BY m.full_name;

-- G4. How many loans were made in each month?
SELECT substr(loaned_on, 1, 7) AS month, COUNT(*) AS loan_count
FROM loans
GROUP BY month
ORDER BY month;

-- Stretch. Which books have more than one author, and who are they? (2 rows)
SELECT b.title, a.author_name
FROM books AS b
INNER JOIN book_authors AS ba ON ba.book_id = b.book_id
INNER JOIN authors      AS a  ON a.author_id = ba.author_id
WHERE b.book_id IN (SELECT book_id FROM book_authors
                    GROUP BY book_id HAVING COUNT(*) > 1)
ORDER BY b.title, a.author_name;
