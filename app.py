"""Small dashboard: python -m streamlit run app.py"""
import sqlite3
from pathlib import Path

import pandas as pd
import streamlit as st

DB = Path(__file__).parent / "shelfwise.db"


def query(sql):
    with sqlite3.connect(DB) as db:
        return pd.read_sql(sql, db)


st.title("Shelfwise library report")

if not DB.exists():
    st.error("shelfwise.db not found. Run: python build.py")
    st.stop()

st.subheader("Loans per month")
st.bar_chart(query("""
    SELECT substr(loaned_on, 1, 7) AS month, COUNT(*) AS loans
    FROM loans GROUP BY month ORDER BY month"""), x="month", y="loans")

st.subheader("Most borrowed books")
st.dataframe(query("""
    SELECT b.title, COUNT(*) AS loans
    FROM books AS b JOIN loans AS l ON l.book_id = b.book_id
    GROUP BY b.book_id, b.title ORDER BY loans DESC, b.title LIMIT 5"""), hide_index=True)

st.subheader("Overdue today")
st.dataframe(query("SELECT * FROM overdue_loans ORDER BY due_on"), hide_index=True)

st.subheader("Unpaid fines (Rs, as of 2026-12-28)")
st.dataframe(query("""
    SELECT m.full_name, SUM(f.amount_inr) AS owed
    FROM fines AS f
    JOIN loans AS l ON l.loan_id = f.loan_id
    JOIN members AS m ON m.member_id = l.member_id
    WHERE f.paid_on IS NULL
    GROUP BY m.member_id, m.full_name ORDER BY owed DESC"""), hide_index=True)
