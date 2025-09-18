-- View Records in Key Tables
SELECT * FROM books WHERE isbn = "978-0-330-25864-8";
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM issued_status;
SELECT * FROM return_status;

-- ==============================
-- PROJECT TASKS
-- ==============================

-- Task 1: Create a New Book Record
INSERT INTO books (isbn, book_title, category, rental_price, status, author, publisher)
VALUES
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');

-- Task 2: Update an Existing Member's Address
UPDATE members
SET member_address = '125 Main St'
WHERE member_id = 'C101';
SELECT * FROM members;

-- Task 3: Delete a Record from Issued Status Table
-- Objective: Delete the record with issued_id = 'IS107'
SELECT * FROM issued_status WHERE issued_book_isbn = "978-0-330-25864-8";

DELETE FROM return_status WHERE issued_id = 'IS107';
DELETE FROM issued_status WHERE issued_id = 'IS107';

-- Task 4: Retrieve All Books Issued by a Specific Employee
SELECT * FROM issued_status WHERE issued_emp_id = 'E101';

-- Task 5: List Employees Who Have Issued More Than One Book
SELECT 
    issued_emp_id,
    COUNT(issued_id) AS total_books_issued
FROM issued_status
GROUP BY issued_emp_id
HAVING COUNT(issued_id) > 1;

-- Task 6: Create Summary Table of Books and Issue Counts
CREATE TABLE book_cnts AS
SELECT 
    b.isbn,
    b.book_title,
    COUNT(ist.issued_id) AS no_issued
FROM books AS b
JOIN issued_status AS ist ON ist.issued_book_isbn = b.isbn
GROUP BY b.isbn, b.book_title;

SELECT * FROM book_cnts;

-- Task 7: Retrieve All Books in a Specific Category
SELECT * FROM books WHERE category = 'Classic';

-- Task 8: Find Total Rental Income by Category
SELECT 
    b.category,
    SUM(b.rental_price) AS total_rental_income,
    COUNT(*) AS total_books
FROM books AS b
JOIN issued_status AS ist ON ist.issued_book_isbn = b.isbn
GROUP BY b.category;

-- List Members Registered in the Last 180 Days
SELECT * 
FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL 180 DAY;

-- Add New Members
INSERT INTO members (member_id, member_name, member_address, reg_date)
VALUES
('C122', 'salex', '145 Main St', '2025-01-23'),
('C123', 'fred', '145 Main St', '2025-01-23');

-- Task 9: List Employees with Branch Details and Manager's Name
SELECT 
    e1.*,
    b.manager_id,
    e2.emp_name AS manager
FROM employees AS e1
JOIN branch AS b ON b.branch_id = e1.branch_id
JOIN employees AS e2 ON b.manager_id = e2.emp_id;

-- Task 11: Create Table of Books with Rental Price > $7
CREATE TABLE books_price_greater_than_seven AS
SELECT * FROM books WHERE rental_price > 7;

SELECT * FROM books_price_greater_than_seven;

-- Task 12: Retrieve List of Books Not Yet Returned
SELECT DISTINCT ist.issued_book_name
FROM issued_status AS ist
LEFT JOIN return_status AS rs ON ist.issued_id = rs.issued_id
WHERE rs.return_id IS NULL;

-- ==============================
-- TASK 13: Identify Overdue Books
-- Assume 30-day return period
-- ==============================
SELECT 
    ist.issued_member_id,
    m.member_name,
    bk.book_title,
    ist.issued_date,
    DATEDIFF(CURRENT_DATE(), ist.issued_date) AS days_overdue
FROM issued_status AS ist
JOIN members AS m ON m.member_id = ist.issued_member_id
JOIN books AS bk ON bk.isbn = ist.issued_book_isbn
LEFT JOIN return_status AS rs ON rs.issued_id = ist.issued_id
WHERE rs.return_date IS NULL
  AND DATEDIFF(CURRENT_DATE(), ist.issued_date) > 30
ORDER BY ist.issued_member_id;

-- ==============================
-- TASK 14: Update Book Status on Return
-- ==============================
UPDATE books 
SET status = 'no'
WHERE isbn = '978-0-451-52994-2';

INSERT INTO return_status (return_id, issued_id, return_date, book_quality)
VALUES ('RS135','IS130', CURRENT_DATE,'Good');

DELETE FROM return_status WHERE return_id = 'RS135';

UPDATE books
SET status = "yes"
WHERE isbn = "978-0-451-52994-2";

-- Stored Procedure to Add Return Records
DELIMITER $$

DROP PROCEDURE IF EXISTS add_return_records $$
CREATE PROCEDURE add_return_records (
    IN v_isbn VARCHAR(20),
    IN v_book_name VARCHAR(80),
    IN p_return_id VARCHAR(10),
    IN p_issued_id VARCHAR(10),
    IN p_book_quality VARCHAR(20)
)
BEGIN
    -- Insert into return_status table
    INSERT INTO return_status (return_id, issued_id, return_date, book_quality)
    VALUES (p_return_id, p_issued_id, CURRENT_DATE, p_book_quality);

    -- Fetch book details from issued_status
    SELECT issued_book_isbn, issued_book_name
    INTO v_isbn, v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    -- Update book status to available
    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    -- Confirmation message
    SELECT CONCAT('Thank you for returning the book: ', v_book_name) AS message;
END $$
DELIMITER ;

-- Task 15: Branch Performance Report
CREATE TABLE branch_reports AS
SELECT 
    b.branch_id,
    b.manager_id,
    COUNT(ist.issued_id) AS number_books_issued,
    COUNT(rs.return_id) AS number_books_returned,
    SUM(bk.rental_price) AS total_revenue
FROM issued_status AS ist
JOIN employees AS e ON e.emp_id = ist.issued_emp_id
JOIN branch AS b ON e.branch_id = b.branch_id
LEFT JOIN return_status AS rs ON rs.issued_id = ist.issued_id
JOIN books AS bk ON ist.issued_book_isbn = bk.isbn
GROUP BY b.branch_id, b.manager_id;

-- Task 16: Create Table of Active Members (Issued at least 1 book in last 6 months)
CREATE TABLE active_members AS
SELECT * 
FROM members
WHERE member_id IN (
    SELECT DISTINCT issued_member_id
    FROM issued_status
    WHERE issued_date >= CURRENT_DATE - INTERVAL 6 MONTH
);

-- Task 17: Find Top 3 Employees with Most Book Issues
SELECT  
    e.emp_name,
    b.branch_name,
    COUNT(ist.issued_id) AS no_books_issued
FROM issued_status AS ist
JOIN employees AS e ON e.emp_id = ist.issued_emp_id
JOIN branch AS b ON e.branch_id = b.branch_id
GROUP BY e.emp_name, b.branch_name
ORDER BY no_books_issued DESC
LIMIT 3;

-- Task 18: Stored Procedure to Manage Book Status on Issue
DELIMITER $$
CREATE PROCEDURE issue_book (
    IN p_issued_id VARCHAR(10),
    IN p_member_id VARCHAR(30),
    IN p_issued_book_isbn VARCHAR(30),
    IN p_issued_emp_id VARCHAR(10)
)
BEGIN
    DECLARE v_status VARCHAR(10);

    SELECT status INTO v_status
    FROM books
    WHERE isbn = p_issued_book_isbn;

    IF v_status = 'yes' THEN
        INSERT INTO issued_status (
            issued_id,
            issued_member_id,
            issued_date,
            issued_book_isbn,
            issued_emp_id
        )
        VALUES (
            p_issued_id,
            p_member_id,
            CURRENT_DATE(),
            p_issued_book_isbn,
            p_issued_emp_id
        );

        UPDATE books
        SET status = 'no'
        WHERE isbn = p_issued_book_isbn;

        SELECT CONCAT('Book issued successfully: ', p_issued_book_isbn) AS message;
    ELSE
        SELECT CONCAT('Sorry, book is unavailable. ISBN: ', p_issued_book_isbn) AS message;
    END IF;
END $$
DELIMITER ;
