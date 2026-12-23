-- Experiment 12: library_lab.books
-- Assumed columns: book_id, title, price, stock.
-- Run DESCRIBE books; and rename in this file if yours differ.
USE library_lab;
DESCRIBE books;
-- Change 1 to an ID that exists in your table. Keep one connection.
SET @bid = 1;
SET @missing = 999999;

-- TASK 1
SET @title = NULL, @price = NULL, @stock = NULL;
SELECT title, price, stock INTO @title, @price, @stock
FROM books WHERE book_id = @bid;
SELECT @bid AS book_id, @title AS title, @price AS price, @stock AS stock;

-- TASK 2
DROP PROCEDURE IF EXISTS e12_book_lookup;
DELIMITER //
CREATE PROCEDURE e12_book_lookup(IN p_id INT)
BEGIN
  DECLARE v_title VARCHAR(255);
  DECLARE v_price DECIMAL(10,2);
  DECLARE v_stock INT;
  DECLARE v_found BOOLEAN DEFAULT TRUE;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = FALSE;

  SELECT title, price, stock INTO v_title, v_price, v_stock
  FROM books WHERE book_id = p_id;

  IF v_found THEN
    SELECT p_id AS book_id, v_title AS title, v_price AS price, v_stock AS stock;
  ELSE
    SELECT p_id AS book_id, 'Book not found' AS message;
  END IF;
END //
DELIMITER ;
CALL e12_book_lookup(@bid);
CALL e12_book_lookup(@missing);

-- TASK 3
DROP PROCEDURE IF EXISTS e12_book_totals;
DELIMITER //
CREATE PROCEDURE e12_book_totals()
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE v_stock INT;
  DECLARE titles INT DEFAULT 0;
  DECLARE copies INT DEFAULT 0;
  DECLARE cur CURSOR FOR SELECT stock FROM books;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  OPEN cur;
  read_books: LOOP
    FETCH cur INTO v_stock;
    IF done THEN
      LEAVE read_books;
    END IF;
    SET titles = titles + 1;
    SET copies = copies + COALESCE(v_stock, 0);
  END LOOP;
  CLOSE cur;
  SELECT titles AS number_of_titles, copies AS total_copies;
END //
DELIMITER ;
CALL e12_book_totals();
-- Check: both results must match the procedure
SELECT COUNT(*) AS number_of_titles, COALESCE(SUM(stock), 0) AS total_copies
FROM books;

-- TASK 5 (optional)
DROP PROCEDURE IF EXISTS e12_change_stock;
DELIMITER //
CREATE PROCEDURE e12_change_stock(IN p_id INT, IN p_delta INT)
BEGIN
  DECLARE affected INT;
  UPDATE books SET stock = stock + p_delta
  WHERE book_id = p_id AND CAST(stock AS SIGNED) + p_delta >= 0;
  SET affected = ROW_COUNT();
  SELECT p_delta AS requested_change, affected AS affected_rows,
         stock AS stock_now
  FROM books WHERE book_id = p_id;
END //
DELIMITER ;
SELECT stock INTO @before FROM books WHERE book_id = @bid;
SET @increase = 5;
SET @decrease = -(@before + @increase + 1);
START TRANSACTION;
CALL e12_change_stock(@bid, @increase);
CALL e12_change_stock(@bid, @decrease);
ROLLBACK;
SELECT @before AS original_stock, stock AS stock_after_rollback
FROM books WHERE book_id = @bid;

-- TASK 6 (optional)
DROP PROCEDURE IF EXISTS e12_price_count;
DELIMITER //
CREATE PROCEDURE e12_price_count(IN p_limit DECIMAL(10,2))
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE v_price DECIMAL(10,2);
  DECLARE below INT DEFAULT 0;
  DECLARE at_or_above INT DEFAULT 0;
  DECLARE cur CURSOR FOR SELECT price FROM books WHERE price IS NOT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  OPEN cur;
  read_prices: LOOP
    FETCH cur INTO v_price;
    IF done THEN
      LEAVE read_prices;
    END IF;
    IF v_price < p_limit THEN
      SET below = below + 1;
    ELSE
      SET at_or_above = at_or_above + 1;
    END IF;
  END LOOP;
  CLOSE cur;
  SELECT p_limit AS threshold, below AS below_threshold,
         at_or_above AS at_or_above_threshold;
END //
DELIMITER ;
-- Threshold equal to an existing price
SELECT price INTO @threshold FROM books
WHERE price IS NOT NULL ORDER BY book_id LIMIT 1;
CALL e12_price_count(@threshold);
