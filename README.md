

![Library Project Dashboard](https://github.com/DataGuru24434/Library_Project_One/blob/master/library_img.png?raw=true)

📚 Library Management System using SQL
📌 Project Overview
Project Title: Library Management System
Level: Intermediate
Database: library_db
This project demonstrates the implementation of a Library Management System using SQL. It covers database design, table creation, CRUD operations, stored procedures, and advanced SQL queries. The goal is to simulate real-world library operations, such as issuing and returning books, tracking overdue items, and generating reports.
 
________________________________________
🎯 Objectives
1.	Database Setup – Create and populate tables for branches, employees, members, books, issued status, and return status.
2.	CRUD Operations – Perform Create, Read, Update, and Delete operations on all tables.
3.	Stored Procedures – Automate book issuance and return processes.
4.	Advanced Queries – Analyze data to generate insights (e.g., overdue books, branch performance).
5.	Reports – Generate branch performance and member activity summaries.
________________________________________
🏗️ Project Structure
1️⃣ Database Setup
CREATE DATABASE library_db;

CREATE TABLE branch (
  branch_id VARCHAR(10) PRIMARY KEY,
  manager_id VARCHAR(10),
  branch_address VARCHAR(30),
  contact_no VARCHAR(15)
);

CREATE TABLE employees (
  emp_id VARCHAR(10) PRIMARY KEY,
  emp_name VARCHAR(30),
  position VARCHAR(30),
  salary DECIMAL(10,2),
  branch_id VARCHAR(10),
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE members (
  member_id VARCHAR(10) PRIMARY KEY,
  member_name VARCHAR(30),
  member_address VARCHAR(30),
  reg_date DATE
);

CREATE TABLE books (
  isbn VARCHAR(50) PRIMARY KEY,
  book_title VARCHAR(80),
  category VARCHAR(30),
  rental_price DECIMAL(10,2),
  status VARCHAR(10),
  author VARCHAR(30),
  publisher VARCHAR(30)
);

CREATE TABLE issued_status (
  issued_id VARCHAR(10) PRIMARY KEY,
  issued_member_id VARCHAR(30),
  issued_book_name VARCHAR(80),
  issued_date DATE,
  issued_book_isbn VARCHAR(50),
  issued_emp_id VARCHAR(10),
  FOREIGN KEY (issued_member_id) REFERENCES members(member_id),
  FOREIGN KEY (issued_emp_id) REFERENCES employees(emp_id),
  FOREIGN KEY (issued_book_isbn) REFERENCES books(isbn)
);

CREATE TABLE return_status (
  return_id VARCHAR(10) PRIMARY KEY,
  issued_id VARCHAR(30),
  return_book_name VARCHAR(80),
  return_date DATE,
  return_book_isbn VARCHAR(50),
  FOREIGN KEY (return_book_isbn) REFERENCES books(isbn)
);

![ER Diagram]( https://github.com/DataGuru24434/Library_Project_One/blob/master/ER%20Diagram%20image.jpg?raw=true)


________________________________________
2️⃣ CRUD Operations
Create – Add a New Book
INSERT INTO books (isbn, book_title, category, rental_price, status, author, publisher)
VALUES ('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
Read – View All Books
SELECT * FROM books;
Update – Change Member Address
UPDATE members
SET member_address = '125 Oak St'
WHERE member_id = 'C103';
Delete – Remove Issued Record
DELETE FROM issued_status
WHERE issued_id = 'IS121';
________________________________________
3️⃣ Stored Procedures
📌 Issue a Book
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
            issued_id, issued_member_id, issued_date,
            issued_book_isbn, issued_emp_id
        )
        VALUES (
            p_issued_id, p_member_id, CURRENT_DATE,
            p_issued_book_isbn, p_issued_emp_id
        );

        UPDATE books
        SET status = 'no'
        WHERE isbn = p_issued_book_isbn;

        SELECT CONCAT('Book issued successfully: ', p_issued_book_isbn) AS message;
    ELSE
        SELECT CONCAT('Book unavailable. ISBN: ', p_issued_book_isbn) AS message;
    END IF;
END $$

DELIMITER ;
📌 Return a Book
DELIMITER $$

CREATE PROCEDURE add_return_records (
    IN v_isbn VARCHAR(20),
    IN v_book_name VARCHAR(80),
    IN p_return_id VARCHAR(10),
    IN p_issued_id VARCHAR(10),
    IN p_book_quality VARCHAR(20)
)
BEGIN
    INSERT INTO return_status (return_id, issued_id, return_date, book_quality)
    VALUES (p_return_id, p_issued_id, CURRENT_DATE, p_book_quality);

    SELECT issued_book_isbn, issued_book_name
    INTO v_isbn, v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    SELECT CONCAT('Thank you for returning the book: ', v_book_name) AS message;
END $$

DELIMITER ;
________________________________________
4️⃣ Advanced Queries
🔍 Identify Overdue Books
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
📊 Branch Performance Report
SELECT 
    b.branch_id,
    COUNT(ist.issued_id) AS books_issued,
    COUNT(rs.return_id) AS books_returned,
    SUM(bk.rental_price) AS total_revenue
FROM issued_status AS ist
JOIN employees AS e ON e.emp_id = ist.issued_emp_id
JOIN branch AS b ON e.branch_id = b.branch_id
LEFT JOIN return_status AS rs ON rs.issued_id = ist.issued_id
JOIN books AS bk ON ist.issued_book_isbn = bk.isbn
GROUP BY b.branch_id;
 
________________________________________
📊 Key Insights
•	Overdue Tracking: Identify members with books overdue beyond 30 days.
•	Branch Performance: View branch-wise book issues, returns, and total revenue.
•	Employee Productivity: Find top employees who issued the most books.
________________________________________
🚀 How to Use
1.	Clone the repository
git clone https://github.com/DataGuru24434/Library_Project_One.git
2.	Import SQL scripts into MySQL/MariaDB.
3.	Run queries to interact with the database.
4.	Call stored procedures to issue and return books.
________________________________________
👤 Author
Akinyemi Taiwo Hassan
📧 Email: akinyemitaiwo646@gmail.com
🔗 LinkedIn
💻 GitHub

