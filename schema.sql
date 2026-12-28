-- Shelfwise: a small library database (Week 1)
-- Safe to re-run: existing tables are dropped first.

PRAGMA foreign_keys = ON;

-- loans points at the other two tables, so it is dropped first
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;

-- One row per physical book in the library
CREATE TABLE books (
    book_id        INTEGER PRIMARY KEY,
    title          TEXT    NOT NULL,
    author         TEXT    NOT NULL,
    genre          TEXT    NOT NULL,
    published_year INTEGER NOT NULL
);

CREATE TABLE members (
    member_id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    email     TEXT NOT NULL UNIQUE,
    city      TEXT NOT NULL,
    joined_on TEXT NOT NULL              -- YYYY-MM-DD
);

-- One row each time a member borrows a book
CREATE TABLE loans (
    loan_id     INTEGER PRIMARY KEY,
    book_id     INTEGER NOT NULL REFERENCES books (book_id),
    member_id   INTEGER NOT NULL REFERENCES members (member_id),
    loaned_on   TEXT    NOT NULL,        -- YYYY-MM-DD
    due_on      TEXT    NOT NULL,        -- 14 days after loaned_on
    returned_on TEXT,                    -- NULL means not returned yet
    CHECK (due_on >= loaned_on),
    CHECK (returned_on IS NULL OR returned_on >= loaned_on)
);
