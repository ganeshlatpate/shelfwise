"""Builds REPORT.md from report.sql: python make_report.py (run build.py first)."""
import sqlite3
from pathlib import Path

here = Path(__file__).parent
INSIGHTS = [
    "July (23 loans) and November (22) were the busiest months, so plan extra help at the desk then.",
    "The Alchemist leads with 21 loans; a second copy of the top titles may be worth buying.",
    "Classics move slowest at 7.5 loans per book, so they could use a display or reading list.",
    "Aarav Sharma is the most active borrower with 29 loans.",
    "Vikram Rao has the most late loans (8, adding up to 57 days) and would benefit from reminders.",
    "About 1 in 6 returned loans (16.8%) came back late.",
    "Midnight's Children is the most urgent to chase, at 35 days overdue.",
    "Six books have never been borrowed and are candidates for promotion.",
    "Pune members borrow the most per person (24.5) and Kochi the least (13.0), though each city has very few members.",
    "Unpaid fines total Rs 835, and about a third (Rs 285) is owed by Vikram Rao.",
]

db = sqlite3.connect(here / "shelfwise.db")
blocks = [b.strip() for b in (here / "report.sql").read_text().split(";\n") if "SELECT" in b]
out = ["# Shelfwise librarian report", "",
       "Results as of 2026-12-28. Members and loans are generated sample data, so the insights "
       "show how to read the results and say nothing about a real library.", ""]
for i, (block, insight) in enumerate(zip(blocks, INSIGHTS), 1):
    lines = block[block.index("-- Q"):].splitlines()
    question = lines[0].split(". ", 1)[1]
    query = "\n".join(lines[1:]) + ";"
    cur = db.execute(query)
    cols = [c[0] for c in cur.description]
    out += [f"## {i}. {question}", "", "```sql", query, "```", "",
            "| " + " | ".join(cols) + " |", "|" + "---|" * len(cols)]
    out += ["| " + " | ".join(map(str, row)) + " |" for row in cur.fetchall()]
    out += ["", f"**Insight:** {insight}", ""]
(here / "REPORT.md").write_text("\n".join(out), encoding="utf-8")
