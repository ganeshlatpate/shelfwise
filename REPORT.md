# Shelfwise librarian report

Results as of 2026-12-28. Members and loans are generated sample data, so the insights show how to read the results and say nothing about a real library.

## 1. Which 5 months were the busiest?

```sql
SELECT substr(loaned_on, 1, 7) AS month, COUNT(*) AS loans
FROM loans
GROUP BY month
ORDER BY loans DESC, month DESC
LIMIT 5;
```

| month | loans |
|---|---|
| 2026-07 | 23 |
| 2026-11 | 22 |
| 2026-01 | 18 |
| 2026-05 | 17 |
| 2026-10 | 16 |

**Insight:** July (23 loans) and November (22) were the busiest months, so plan extra help at the desk then.

## 2. Which 5 books are borrowed most?

```sql
SELECT b.title, COUNT(*) AS loans
FROM books AS b
JOIN loans AS l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY loans DESC, b.title
LIMIT 5;
```

| title | loans |
|---|---|
| The Alchemist | 21 |
| Nineteen Eighty-Four | 20 |
| Pride and Prejudice | 19 |
| Midnight's Children | 18 |
| The Hound of the Baskervilles | 18 |

**Insight:** The Alchemist leads with 21 loans; a second copy of the top titles may be worth buying.

## 3. Which genres are borrowed least, per book held?

```sql
SELECT b.genre,
       COUNT(DISTINCT b.book_id) AS books,
       COUNT(l.loan_id) AS loans,
       ROUND(COUNT(l.loan_id) * 1.0 / COUNT(DISTINCT b.book_id), 1) AS loans_per_book
FROM books AS b
LEFT JOIN loans AS l ON l.book_id = b.book_id
GROUP BY b.genre
ORDER BY loans_per_book, b.genre;
```

| genre | books | loans | loans_per_book |
|---|---|---|---|
| Classic | 4 | 30 | 7.5 |
| Fantasy | 4 | 35 | 8.8 |
| Historical | 2 | 18 | 9.0 |
| Science Fiction | 5 | 54 | 10.8 |
| Fiction | 3 | 35 | 11.7 |
| Non-fiction | 1 | 14 | 14.0 |
| Short Stories | 1 | 15 | 15.0 |
| Mystery | 3 | 49 | 16.3 |

**Insight:** Classics move slowest at 7.5 loans per book, so they could use a display or reading list.

## 4. Which 5 members borrow the most?

```sql
SELECT full_name, total_loans, books_out, last_loan_on
FROM member_activity
ORDER BY total_loans DESC, full_name
LIMIT 5;
```

| full_name | total_loans | books_out | last_loan_on |
|---|---|---|---|
| Aarav Sharma | 29 | 1 | 2026-12-08 |
| Priya Kulkarni | 26 | 1 | 2026-12-23 |
| Rohan Mehta | 25 | 0 | 2026-11-16 |
| Sara Khan | 25 | 1 | 2026-12-07 |
| Ananya Iyer | 24 | 0 | 2026-09-22 |

**Insight:** Aarav Sharma is the most active borrower with 29 loans.

## 5. Which members have the most late or overdue loans?

```sql
SELECT m.full_name,
       COUNT(*) AS late_loans,
       SUM(f.days_late) AS total_days_late
FROM fines AS f
JOIN loans   AS l ON l.loan_id = f.loan_id
JOIN members AS m ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
ORDER BY late_loans DESC, total_days_late DESC
LIMIT 5;
```

| full_name | late_loans | total_days_late |
|---|---|---|
| Vikram Rao | 8 | 57 |
| Aarav Sharma | 7 | 26 |
| Rohan Mehta | 6 | 16 |
| Arjun Das | 5 | 16 |
| Neel Joshi | 5 | 11 |

**Insight:** Vikram Rao has the most late loans (8, adding up to 57 days) and would benefit from reminders.

## 6. What share of returned loans came back late?

```sql
SELECT COUNT(*) AS returned_loans,
       SUM(returned_on > due_on) AS late,
       ROUND(100.0 * SUM(returned_on > due_on) / COUNT(*), 1) AS late_percent
FROM loans
WHERE returned_on IS NOT NULL;
```

| returned_loans | late | late_percent |
|---|---|---|
| 244 | 41 | 16.8 |

**Insight:** About 1 in 6 returned loans (16.8%) came back late.

## 7. Which books are overdue, and who has them?

```sql
SELECT b.title, m.full_name, l.due_on,
       CAST(julianday('2026-12-28') - julianday(l.due_on) AS INTEGER) AS days_overdue
FROM loans AS l
JOIN books   AS b ON b.book_id = l.book_id
JOIN members AS m ON m.member_id = l.member_id
WHERE l.returned_on IS NULL AND l.due_on < '2026-12-28'
ORDER BY days_overdue DESC;
```

| title | full_name | due_on | days_overdue |
|---|---|---|---|
| Midnight's Children | Vikram Rao | 2026-11-23 | 35 |
| The Da Vinci Code | Sara Khan | 2026-12-14 | 14 |
| Project Hail Mary | Aarav Sharma | 2026-12-22 | 6 |

**Insight:** Midnight's Children is the most urgent to chase, at 35 days overdue.

## 8. Which books have never been borrowed?

```sql
SELECT b.title, a.author_name, b.genre
FROM books AS b
JOIN authors AS a ON a.author_id = b.author_id
LEFT JOIN loans AS l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.title;
```

| title | author_name | genre |
|---|---|---|
| A Suitable Boy | Vikram Seth | Historical |
| Frankenstein | Mary Shelley | Science Fiction |
| Good Omens | Terry Pratchett | Fantasy |
| Great Expectations | Charles Dickens | Classic |
| The Great Gatsby | F. Scott Fitzgerald | Classic |
| The White Tiger | Aravind Adiga | Fiction |

**Insight:** Six books have never been borrowed and are candidates for promotion.

## 9. Which cities borrow the most per member?

```sql
SELECT m.city,
       COUNT(DISTINCT m.member_id) AS members,
       COUNT(l.loan_id) AS loans,
       ROUND(COUNT(l.loan_id) * 1.0 / COUNT(DISTINCT m.member_id), 1) AS loans_per_member
FROM members AS m
LEFT JOIN loans AS l ON l.member_id = m.member_id
GROUP BY m.city
ORDER BY loans_per_member DESC, m.city;
```

| city | members | loans | loans_per_member |
|---|---|---|---|
| Pune | 4 | 98 | 24.5 |
| Chennai | 1 | 24 | 24.0 |
| Mumbai | 2 | 45 | 22.5 |
| Kolkata | 1 | 20 | 20.0 |
| Bengaluru | 1 | 17 | 17.0 |
| Delhi | 2 | 33 | 16.5 |
| Kochi | 1 | 13 | 13.0 |

**Insight:** Pune members borrow the most per person (24.5) and Kochi the least (13.0), though each city has very few members.

## 10. How much does each member owe in fines?

```sql
SELECT m.full_name, SUM(f.amount_inr) AS owed_inr
FROM fines AS f
JOIN loans   AS l ON l.loan_id = f.loan_id
JOIN members AS m ON m.member_id = l.member_id
WHERE f.paid_on IS NULL
GROUP BY m.member_id, m.full_name
ORDER BY owed_inr DESC;
```

| full_name | owed_inr |
|---|---|
| Vikram Rao | 285 |
| Aarav Sharma | 130 |
| Sara Khan | 110 |
| Rohan Mehta | 80 |
| Arjun Das | 80 |
| Neel Joshi | 55 |
| Diya Patel | 40 |
| Kabir Singh | 20 |
| Priya Kulkarni | 15 |
| Isha Verma | 15 |
| Meera Nair | 5 |

**Insight:** Unpaid fines total Rs 835, and about a third (Rs 285) is owed by Vikram Rao.
