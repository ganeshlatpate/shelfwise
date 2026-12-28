-- Shelfwise: a small library database (final schema)
-- Safe to re-run: existing tables are dropped first.

PRAGMA foreign_keys = ON;

-- Tables that point at other tables are dropped first
DROP TABLE IF EXISTS fines;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS book_authors;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS authors;
DROP TABLE IF EXISTS members;

-- Each author's name is stored once
CREATE TABLE authors (
    author_id   INTEGER PRIMARY KEY,
    author_name TEXT NOT NULL UNIQUE
);

-- One row per physical book in the library
CREATE TABLE books (
    book_id        INTEGER PRIMARY KEY,
    title          TEXT    NOT NULL,
    author_id      INTEGER NOT NULL,           -- main author
    genre          TEXT    NOT NULL,
    published_year INTEGER NOT NULL,
    FOREIGN KEY (author_id) REFERENCES authors (author_id)
);

-- Links books and authors, so one book can have several authors
CREATE TABLE book_authors (
    book_id   INTEGER NOT NULL,
    author_id INTEGER NOT NULL,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id)   REFERENCES books (book_id),
    FOREIGN KEY (author_id) REFERENCES authors (author_id)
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
    book_id     INTEGER NOT NULL,
    member_id   INTEGER NOT NULL,
    loaned_on   TEXT    NOT NULL,        -- YYYY-MM-DD
    due_on      TEXT    NOT NULL,        -- 14 days after loaned_on
    returned_on TEXT,                    -- NULL means not returned yet
    CHECK (due_on >= loaned_on),
    CHECK (returned_on IS NULL OR returned_on >= loaned_on),
    FOREIGN KEY (book_id)   REFERENCES books (book_id),
    FOREIGN KEY (member_id) REFERENCES members (member_id)
);

-- At most one fine per late loan
CREATE TABLE fines (
    fine_id    INTEGER PRIMARY KEY,
    loan_id    INTEGER NOT NULL UNIQUE,
    days_late  INTEGER NOT NULL CHECK (days_late > 0),
    amount_inr INTEGER NOT NULL CHECK (amount_inr > 0),
    paid_on    TEXT,                     -- NULL means still owed
    FOREIGN KEY (loan_id) REFERENCES loans (loan_id)
);
