-- Solving Problems

/***Task 1. Create a New Book Record**
-- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
*/

SELECT *
FROM books;

INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
VALUES ('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');


/***Task 2: Update an Existing Member's Address**
*/

SELECT *
FROM members;

UPDATE members
SET member_name = 'Tosin Akande'
WHERE member_id = 'C101';


/***Task 3: Delete a Record from the Issued Status Table**
-- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.
*/

SELECT *
FROM issued_status;

DELETE FROM issued_status
WHERE issued_id = 'IS121';


/***Task 4: Retrieve All Books Issued by a Specific Employee**
-- Objective: Select all books issued by the employee with emp_id = 'E101'.
*/

SELECT emp.emp_id,
		bk.book_title
FROM issued_status ist
JOIN books bk 
ON ist.issued_book_isbn = bk.isbn
JOIN employees emp
ON emp.emp_id = ist.issued_emp_id
WHERE emp.emp_id = 'E101'


/***Task 5: List Members Who Have Issued More Than One Book**
-- Objective: Use GROUP BY to find members who have issued more than one book.
*/

SELECT m.member_id,
		COUNT(ist.issued_id) AS books_issued
FROM members m
JOIN issued_status ist
ON ist.issued_member_id = m.member_id
GROUP BY 1
HAVING COUNT(ist.issued_id) > 1;


/*
- **Task 6: Create Summary Tables**: Used CTAS to generate 
new tables based on query results - each book and total book_issued_cnt**
*/

CREATE TABLE total_book_issued
AS
SELECT bk.book_title,
		COUNT(ist.issued_id) AS book_issued
FROM books bk
JOIN issued_status ist
ON ist.issued_book_isbn = bk.isbn
GROUP BY 1;

SELECT *
FROM total_book_issued;


/*Task 7. **Retrieve All Books in a Specific Category*Classic*:
*/

SELECT book_title,
		category
FROM books
WHERE category = 'Classic';


/*8. **Task 8: Find Total Rental Income by Category**:
*/

SELECT category,
		SUM(rental_price) AS total_rental_income
FROM books
GROUP BY 1;


/*9. **List Members Who Registered in the Last 3 years**:
*/

SELECT *		
FROM members
WHERE reg_date > CURRENT_DATE - INTERVAL '3 YEAR';


/*10. **List Employees with Their Branch Manager's Name and their branch details**:
*/

SELECT b.manager_id,
		emp.emp_name,
		b.*
FROM branch b
JOIN employees emp
ON emp.branch_id = b.branch_id
ORDER BY 1;


/*Task 11. **Create a Table of Books with Rental Price Above a Certain Threshold*7usd*:
*/

SELECT *
FROM books
WHERE rental_price > 7;


/*Task 12: **Retrieve the List of Books Not Yet Returned**
*/

SELECT DISTINCT bk.book_title
FROM books bk
JOIN issued_status ist
ON ist.issued_book_isbn = bk.isbn
LEFT JOIN return_status rs
ON rs.issued_id = ist.issued_id
WHERE return_date IS NULL;


/***Task 13: Identify Members with Overdue Books**  
Write a query to identify members who have overdue books (assume a 30-day return period). 
Display the member's_id, member's name, book title, issue date, and days overdue.
*/

SELECT m.member_id,
		m.member_name,
		bk.book_title,
		ist.issued_date,
		rs.return_date,
		CURRENT_DATE - issued_date AS days_overdue
FROM issued_status ist
JOIN members m
ON ist.issued_member_id = m.member_id
JOIN books bk
ON bk.isbn = ist.issued_book_isbn
LEFT JOIN return_status rs
ON rs.issued_id = ist.issued_id
WHERE rs.return_date IS NULL
	AND 
	(CURRENT_DATE - issued_date) > 30;


/*
**Task 14: Update Book Status on Return**  
Write a query to update the status of books in the books table to "Yes"
when they are returned (based on entries in the return_status table).
*/

-- In this scenario, i used a stored procedure to update books status on return.


-- Phase 1: Testing which books haven't been returned

SELECT *
FROM books
WHERE isbn = '978-0-375-41398-8';
-- ISBN = "978-0-375-41398-8"
-- issued_id = IS134
SELECT *
FROM issued_status
WHERE issued_book_isbn = '978-0-375-41398-8';

SELECT *
FROM return_status
WHERE issued_id = 'IS134';

SELECT *
FROM books
WHERE isbn = '978-0-375-41398-8';

SELECT *
FROM return_status;
-- WHERE issued_id = 'IS134';

-- Creating Stored Procedure

CREATE OR REPLACE PROCEDURE add_records(p_return_id VARCHAR(10), p_issued_id VARCHAR(10), p_return_book_name VARCHAR(50), 
										p_return_date DATE, p_return_book_isbn VARCHAR(50))
LANGUAGE plpgsql
AS $$

DECLARE
	v_status VARCHAR(10);

BEGIN

	INSERT INTO return_status(return_id, issued_id, return_book_name, return_date, return_book_isbn)
	VALUES (p_return_id, p_issued_id, p_return_book_name, CURRENT_DATE, p_return_book_isbn);

	SELECT status
		INTO
		v_status
	FROM books 
	WHERE isbn = p_return_book_isbn;

	UPDATE books
	SET status = 'Yes'
	WHERE isbn = p_return_book_isbn;

END;
$$


CALL add_records('RS120', 'IS134', 'The Diary of a Young Girl', CURRENT_DATE, '978-0-375-41398-8');


/* **Task 15: Branch Performance Report**  
Create a query that generates a performance report for each branch, showing the number
of books issued, the number of books returned, and the total revenue generated from book rentals.
*/

-- REQUIREMENTS
-- branch details
-- books issued
-- book returned
-- total revenue from book rental

-- CHECKING RELATIONSHIPS
SELECT *
FROM books;

SELECT *
FROM branch;

SELECT *
FROM issued_status;

SELECT *
FROM return_status;

SELECT *
FROM employees;


CREATE TABLE branch_performance_report
AS
SELECT br.*,
		COUNT(ist.issued_id) AS no_of_books_issued,
		COUNT(rs.return_id) AS return_books,
		SUM(bk.rental_price) AS total_revenue_rental
FROM issued_status ist
JOIN books bk
ON bk.isbn = ist.issued_book_isbn
JOIN employees emp
ON emp.emp_id = ist.issued_emp_id
LEFT JOIN return_status rs
ON rs.issued_id = ist.issued_id
JOIN branch br
ON br.branch_id = emp.branch_id
GROUP BY 1
ORDER BY 1, 7 DESC;

-- Checking if exists
SELECT *
FROM branch_performance_report;


/***Task 16: CTAS: Create a Table of Active Members**  
Use the CREATE TABLE AS (CTAS) statement to create a
new table active_members containing members who have issued at least two book in the last 2 years.
*/

-- Checking relationships
SELECT
*
FROM members;

SELECT
*
FROM issued_status;

-- solve query 

CREATE TABLE active_members
AS
SELECT
		mem.member_id, 
		COUNT(ist.issued_id) AS books_issued	
FROM issued_status ist
JOIN members mem
ON mem.member_id = ist.issued_member_id
WHERE ist.issued_date > CURRENT_DATE - INTERVAL '2 YEAR'
GROUP BY 1
HAVING COUNT(ist.issued_id) >= 2;

SELECT *
FROM active_members;


/*
**Task 17: Find Employees with the Most Book Issues Processed**  
Write a query to find the top 3 employees who have processed the most book issues.
Display the employee name, number of books processed, and their branch.
*/

SELECT *
FROM
(
	SELECT emp.emp_id,
			emp.emp_name,
			br.branch_id,
			COUNT(issued_id) AS books_issued,
			RANK() OVER(ORDER BY COUNT(issued_id) DESC) AS rank
	FROM issued_status ist
	JOIN employees emp
	ON emp.emp_id = ist.issued_emp_id
	JOIN books bk
	ON bk.isbn = ist.issued_book_isbn
	JOIN branch br
	ON emp.branch_id = br.branch_id
	GROUP BY 1, 2, 3
	ORDER BY 4 DESC
)
WHERE rank <= 3;


/***Task 18: Stored Procedure**
Objective:
Create a stored procedure to manage the status of books in a library system.
Description:
Write a stored procedure that updates the status of a book in the library 
based on its issuance. The procedure should function as follows:
The stored procedure should take the book_id as an input parameter.
The procedure should first check if the book is available (status = 'yes').
If the book is available, it should be issued, and the status in the books 
table should be updated to 'no'.
If the book is not available (status = 'no'), the procedure should 
return an error message indicating that the book is currently not available.
*/

-- stored procedure on book parameter,
-- if book is available, the status should indicate 'yes' and it should be issued, otherwise 
-- if book is not available,
-- status should indicate 'no and should bring error message'the book is currently unavailable'

CREATE OR REPLACE PROCEDURE manage_book_status(p_issued_id VARCHAR(10), p_issued_member_id VARCHAR(10), 
												p_issued_book_isbn VARCHAR(50), p_issued_emp_id VARCHAR(10))
LANGUAGE plpgsql
AS $$

DECLARE
	v_status VARCHAR(10);

BEGIN
	SELECT status
		INTO
		v_status
	FROM books
	WHERE isbn = p_issued_book_isbn;

	IF v_status = 'yes' 
	
	THEN
	
		INSERT INTO issued_status (issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
		VALUES (p_issued_id, p_issued_member_id, CURRENT_DATE, p_issued_book_isbn, p_issued_emp_id);

		UPDATE books
		SET status = 'No'
		WHERE isbn = p_issued_book_isbn;

		RAISE NOTICE 'Thank you for requesting the book with isbn : %', p_issued_book_isbn;
	
	ELSE 

		RAISE NOTICE 'sorry the book requested is not available';

	END IF;

END;
$$


-- ISBN = '978-0-553-29698-2'-- yes available
-- ISBN = '978-0-375-41398-8' -- no not available
-- issued_id = 'IS155'

CALL manage_book_status('IS155', 'C108', '978-0-553-29698-2', 'E104');

CALL manage_book_status('IS156', 'C108', '978-0-375-41398-8', 'E104');


-- Verifying to see if the book isbn have been updated.
SELECT *
FROM books
WHERE isbn = '978-0-553-29698-2';


/* **Task 19: Create Table As Select (CTAS)**
Objective: Create a CTAS (Create Table As Select) query to identify overdue books and calculate fines.
Say 2usd per day
*/

CREATE TABLE overdue_days
AS
SELECT ist.issued_id,
		ist.issued_book_name,
		ist.issued_book_isbn,
		ist.issued_date,
		rs.return_date, 
		(CURRENT_DATE - issued_date) AS days_overdue,
		(CURRENT_DATE - issued_date)::numeric * 2 AS fines_overdue_days
FROM issued_status ist
LEFT JOIN return_status rs
ON ist.issued_id = rs.issued_id
WHERE rs.return_date IS NULL;
















