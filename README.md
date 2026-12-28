# Shelfwise

A small library database in SQLite: books, members and loans.

## Files

| File | What it does |
|---|---|
| `schema.sql` | Creates the five tables |
| `seed.sql` | Adds 23 books, 24 authors, 12 members and 29 loans |
| `queries_week1.sql` | 8 practice queries and 1 stretch query |
| `queries_week2.sql` | JOIN and GROUP BY queries |
| `fk_test.sql` | A bad insert that should be rejected |
| `shelfwise.db` | The ready-built database |

## Run it

In DB Browser for SQLite:

1. Create or open `shelfwise.db`.
2. In **Execute SQL**, run `schema.sql`, then `seed.sql`.
3. Click **Write Changes**.
4. Check the rows in **Browse Data**.
5. Run the queries one at a time.

## Tables

- `authors`: one row per author (`author_id`)
- `books`: one row per physical book, linked to its main author
- `book_authors`: links books to all their authors
- `members`: one row per person (`member_id`)
- `loans`: one row per borrowing (`loan_id`), linked to a book and a member

## Design choices

- Every table has an `INTEGER PRIMARY KEY`, so each row can be identified even if two names or titles match.
- Dates are text in `YYYY-MM-DD` format, so they sort correctly.
- A `NULL` in `returned_on` means the book is still out.
- Each book has a single `genre`, which keeps the table simple.

## Week 2: normalisation

**Before:** `books` stored the author's name as text, so "Andy Weir" was typed twice. A spelling mistake in one row would make him look like two people.

**After:** each name is stored once in `authors`, and `books` refers to it with `author_id`.

`book_authors` supports co-written books such as Good Omens. `books.author_id` marks the main author, so that one link appears in both places and the two must be kept in step.

Foreign keys only work after `PRAGMA foreign_keys = ON;`.

Members and loans are fictional.

## Week 3: subqueries, views and indexes

Run in this order: `schema.sql`, `seed.sql`, `seed_more.sql`, `views.sql`, then `queries_week3.sql` and `query_plan.sql`.

- `seed_more.sql` (made by `generate_loans.py`) brings the total to 250 loans. The row counts noted in the Week 1 and 2 queries apply before running it.
- **Views:** `overdue_loans` and `member_activity`.
- **Subquery or CTE?** The CTE version (C1) is easier to read, because it names the loan counts first and then compares them with the average.

### Query plan for `SELECT * FROM loans WHERE member_id = 3`

| | Plan |
|---|---|
| Before index | `SCAN loans` |
| After index | `SEARCH loans USING INDEX idx_loans_member (member_id=?)` |

`SCAN` reads every row. `SEARCH` uses the index to go to the matching rows.

### When an index is not worth adding

An index on `members.city` would not help here. The table has only 12 rows, so reading all of them is already quick, and the index takes space and must be updated on every insert or change.
