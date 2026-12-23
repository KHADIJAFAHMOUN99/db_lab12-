# db_lab12-
# Experiment 12: MySQL variables, procedures and cursors

SQL practice using the `library_lab.books` table.

## Files

- `Experiment_12.sql`: the SQL script for the tasks below

## What the script does

- Looks up a book by ID with `SELECT INTO`
- Uses a procedure to show the book details or a "Book not found" message
- Counts titles and copies with a cursor, checked with `COUNT` and `SUM`
- Changes stock only if the result stays nonnegative, then rolls back (optional task)
- Counts books below, and at or above, a price threshold (optional task)

## How to run

Run the script block by block in MySQL Workbench on one connection. It expects the columns `book_id`, `title`, `price` and `stock`. Set `@bid` to an ID that exists in your table.
