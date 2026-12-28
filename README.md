# Shelfwise

A small library database in SQLite: books, members and loans.

## Files

| File | What it does |
|---|---|
| `schema.sql` | Creates the three tables |
| `seed.sql` | Adds 22 books, 12 members and 27 loans |
| `queries_week1.sql` | 8 practice queries and 1 stretch query |
| `shelfwise.db` | The ready-built database |

## Run it

In DB Browser for SQLite:

1. Create or open `shelfwise.db`.
2. In **Execute SQL**, run `schema.sql`, then `seed.sql`.
3. Click **Write Changes**.
4. Check the rows in **Browse Data**.
5. Run the queries one at a time.

## Tables

- `books`: one row per physical book (`book_id`)
- `members`: one row per person (`member_id`)
- `loans`: one row per borrowing (`loan_id`), linked to a book and a member

## Design choices

- Every table has an `INTEGER PRIMARY KEY`, so each row can be identified even if two names or titles match.
- Dates are text in `YYYY-MM-DD` format, so they sort correctly.
- A `NULL` in `returned_on` means the book is still out.
- Each book has a single `genre`, which keeps the table simple.

Members and loans are fictional.
