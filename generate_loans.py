"""Writes seed_more.sql with extra returned loans (loan_id 30 to 250).

Run after changing: python generate_loans.py
"""
import random
import sqlite3
from datetime import date, timedelta

random.seed(3)  # same output every run

db = sqlite3.connect(":memory:")
db.executescript(open("schema.sql").read())
db.executescript(open("seed.sql").read())

joined = {m: date.fromisoformat(d) for m, d in
          db.execute("SELECT member_id, joined_on FROM members")}
# (start, end) of every period each borrowed book is already out
busy = {}
for book, start, end in db.execute("SELECT book_id, loaned_on, returned_on FROM loans"):
    busy.setdefault(book, []).append(
        (date.fromisoformat(start), date.fromisoformat(end) if end else date.max))

books = sorted(busy)            # never-borrowed books stay that way
last_day = date(2026, 12, 27)
rows = []
loan_id = 30
while loan_id <= 250:
    book = random.choice(books)
    member = random.choice(list(joined))
    start = joined[member] + timedelta(random.randrange((last_day - joined[member]).days))
    end = start + timedelta(random.randint(3, 18))
    if end > last_day or any(start <= e and s <= end for s, e in busy[book]):
        continue                # clashes with another loan, try again
    busy[book].append((start, end))
    rows.append(f"({loan_id}, {book}, {member}, '{start}', '{start + timedelta(14)}', '{end}')")
    loan_id += 1

with open("seed_more.sql", "w") as f:
    f.write("-- Made by generate_loans.py. Run after seed.sql.\n")
    f.write("INSERT INTO loans (loan_id, book_id, member_id, loaned_on, due_on, returned_on) VALUES\n")
    f.write(",\n".join(rows) + ";\n")
