# Shelfwise

A small library database in SQLite, with a librarian's analytics report.

- [Report: 10 questions and insights](REPORT.md)
- Tables: `authors`, `books`, `book_authors`, `members`, `loans`, `fines`

![ER diagram](er_diagram.png)

## Build the database

You need either Python 3 or DB Browser for SQLite.

**With Python:**

```
git clone https://github.com/ganeshlatpate/shelfwise.git
cd shelfwise
python build.py
```

**With DB Browser:** open a new database, run these files in order, then click **Write Changes**:
`schema.sql`, `seed.sql`, `seed_more.sql`, `views.sql`, `indexes.sql`, `fines.sql`.

Then run the queries in `report.sql` one at a time.

## Optional dashboard

```
pip install -r requirements.txt
python -m streamlit run app.py
```

## Files

| File | What it does |
|---|---|
| `schema.sql`, `seed.sql`, `seed_more.sql` | Tables and sample data (250 loans) |
| `views.sql`, `indexes.sql`, `fines.sql` | Views, index and fines |
| `report.sql`, `REPORT.md` | Librarian questions and answers |
| `queries_week1.sql` to `queries_week3.sql` | Practice queries. Row counts noted in weeks 1 and 2 apply before `seed_more.sql` |
| `fk_test.sql`, `query_plan.sql` | Foreign key test and query plan demo |
| `generate_loans.py`, `make_report.py` | Regenerate the extra loans and the report |

## Design notes

- Author names are stored once in `authors`. `books.author_id` is the main author, and `book_authors` lists all authors, so the two must be kept in step.
- Fines are Rs 5 per late day, saved as a snapshot on 2026-12-28.
- The `overdue_loans` view uses today's date, so its results change over time.
- Members and loans are fictional.

### Query plan for `SELECT * FROM loans WHERE member_id = 3`

| | Plan |
|---|---|
| Before index | `SCAN loans` |
| After index | `SEARCH loans USING INDEX idx_loans_member (member_id=?)` |

`SCAN` reads every row. `SEARCH` uses the index to go to the matching rows.

### When an index is not worth adding

An index on `members.city` would not help here. The table has only 12 rows, so reading all of them is already quick, and the index takes space and must be updated on every insert or change.
