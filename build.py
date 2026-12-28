"""Rebuilds shelfwise.db from the SQL files: python build.py"""
import sqlite3
from pathlib import Path

here = Path(__file__).parent
db = sqlite3.connect(here / "shelfwise.db")
for name in ["schema.sql", "seed.sql", "seed_more.sql", "views.sql", "indexes.sql", "fines.sql"]:
    db.executescript((here / name).read_text(encoding="utf-8"))
    print("ran", name)
db.commit()
db.close()
