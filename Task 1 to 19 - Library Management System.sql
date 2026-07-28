select * from books;
select * from employees;
select * from branch;
select * from members;
select * from issued_status;
select * from return_status;

-- Project Tasks

/*2. CRUD Operations
Create: Inserted sample records into the books table.
Read: Retrieved and displayed data from various tables.
Update: Updated records in the employees table.
Delete: Removed records from the members table as needed.

Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
*/

insert into books(isbn, book_title, category, rental_price, status, author, publisher ) 
values ('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')

select * from books;

--Task 2: Update an Existing Member's Address
select * from members;

update members
set member_address = '235  Oak pt'
where member_id = 'C105'

select * from members;

--Task 3: Delete a Record from the Issued Status Table -- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.
select * from issued_status;

delete from issued_status
where issued_id = 'IS121';

--Task 4: Retrieve All Books Issued by a Specific Employee 
-- Objective: Select all books issued by the employee with emp_id = 'E101'.
select * from Employees
where emp_id = 'E101'

--Task 5: List Members Who Have Issued More Than One Book 
-- Objective: Use GROUP BY to find members who have issued more than one book.
select * from issued_status

select  issued_emp_id, count(*) 
from issued_status
group by issued_emp_id
having count(*)>1 

--3. CTAS (Create Table As Select)

--Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**

create table book_issued_cnt as
select b.isbn, b.book_title, count(ist.issued_id) as issue_count
from issued_status as ist
join books as b
on ist.issued_book_isbn = b.isbn
group by b.isbn, b.book_title

select * from book_issued_cnt


--4. Data Analysis & Findings
--The following SQL queries were used to address specific questions:

-- Task 7. Retrieve All Books in a Specific Category:

select * from books;

select *
from books
where category = 'History'

--Task 8: Find Total Rental Income by Category:
select b.category , sum(b.rental_price)
from books as b
join issued_status as ist on b.isbn = ist.issued_book_isbn  
group by b.category

--Task 9 : List Members Who Registered in the Last 180 Days:
select * from members
where reg_date >= current_date - interval '180 days';

-- Task 10: List Employees with Their Branch Manager's Name and their branch details:
select e.emp_id, e.emp_name, b.branch_address, b.contact_no , e.salary 
from employees e
join branch b 
on e.branch_id = b.branch_id 
where e.position = 'Manager' 


SELECT 
    e1.emp_id,
    e1.emp_name,
    e1.position,
    e1.salary,
	b.*,
    e2.emp_name as manager
FROM employees as e1
JOIN 
branch as b
ON e1.branch_id = b.branch_id    
JOIN
employees as e2
ON e2.emp_id = b.manager_id

Task 11. Create a Table of Books with Rental Price Above a Certain Threshold:

create table expensive_books as
select * from books
where rental_price > 7.5;

--Task 12: Retrieve the List of Books Not Yet Returned

select * from issued_status as ist
left join return_status as rs
on ist.issued_id = rs.issued_id
where return_id is NULL;



--Advanced SQL Operations: 
--Task 13: Identify Members with Overdue Books
--Write a query to identify members who have overdue books 
--(assume a 30-day return period). 
--Display the member's_id, member's name, book title, issue date, and days overdue.

select 
ist.issued_member_id, m.member_name, b.book_title, ist.issued_date,  
current_date - ist.issued_date as over_due_days
from issued_status ist
left join return_status rst
on  ist.issued_id = rst.return_id
join members m
on m.member_id = ist.issued_member_id
join books b
on b.isbn =  ist.issued_book_isbn
where rst.return_date is Null
AND
(current_date - issued_date) > 30
order by 1

--Task 14: Update Book Status on Return
--Write a query to update the status of books in the books table to "Yes" when they are returned 
--(based on entries in the return_status table).

select * from return_status rst
join issued_status ist
on ist.issued_id = rst.issued_id
 
alter table return_status
add column book_quality varchar(10);

create or replace procedure add_return_records(p_return_id varchar(10), p_issued_id varchar(10), p_book_quality varchar(10))
language plpgsql
as $$

declare
v_book_name varchar (80);
v_book_isbn varchar(50);

begin 

insert into return_status (return_id, issued_id, return_date, book_quality)
values (p_return_id, p_issued_id, current_date , p_book_quality);


select 
issued_book_name,
issued_book_isbn
into
v_book_name,
v_book_isbn
from issued_status
where issued_id = p_issued_id;


update books
set status = 'Yes'
where isbn = v_book_isbn;

raise notice 'Thank you for returnning book: %', v_book_name;

end;
$$

-- Testing FUNCTION add_return_records
--p_return_id: RS120
--p_issued_id: IS115
--p_book_qulity: 'Good'

-- Calling Function:
--add_return_records(p_return_id varchar(10), p_issued_id varchar(10), p_book_quality varchar(10))

select * from issued_status where issued_id = 'IS115'
select * from return_status 
select * from books 
where issued_book_isbn = '978-0-14-044930-3'

call add_return_records('RS120', 'IS115', 'Good' )

select * from issued_status 
select * from return_status 
select * from books 

-- calling function 

CALL add_return_records('RS148', 'IS140', 'Good');


--Task 15: Branch Performance Report
--Create a query that generates a performance report for each branch:

--showing the number of books issued, 
--the total revenue generated from book rentals.
--the number of books returned,  and 

select * from branch
select * from issued_status
select * from books
select * from return_status

--showing the number of books issued, 

select br.branch_id, count(*)  from employees e
join branch br on br.branch_id = e.branch_id
join issued_status ist on ist.issued_emp_id = e.emp_id
left join return_status rst on rst.issued_id= ist.issued_id 
join books b on ist.issued_book_isbn = b.isbn
group by br.branch_id

--the total revenue generated from book rentals.

select br.branch_id,sum(b.rental_price)  from employees e
join branch br on br.branch_id = e.branch_id
join issued_status ist on ist.issued_emp_id = e.emp_id
left join return_status rst on rst.issued_id= ist.issued_id 
join books b on ist.issued_book_isbn = b.isbn
group by br.branch_id

--the number of books returned,  and 
select br.branch_id,count(rst.return_id)  from employees e
join branch br on br.branch_id = e.branch_id
join issued_status ist on ist.issued_emp_id = e.emp_id
left join return_status rst on rst.issued_id= ist.issued_id 
join books b on ist.issued_book_isbn = b.isbn
group by br.branch_id

-- one code for branch performance report and creating table
create table Branch_Reports
AS
select br.branch_id,     br.manager_id,
count(ist.issued_id) as Total_Issued, 
count(rst.return_id) as Total_Returned, 
sum(b.rental_price) as Total_Revenue   
from employees e
join branch br on br.branch_id = e.branch_id
join issued_status ist on ist.issued_emp_id = e.emp_id
left join return_status rst on rst.issued_id= ist.issued_id 
join books b on ist.issued_book_isbn = b.isbn
group by br.branch_id,     br.manager_id

select * from Branch_Reports


--Task 16: CTAS: Create a Table of Active Members
--Use the CREATE TABLE AS (CTAS) statement to 
--create a new table active_members containing members who have issued at least one book in the last 2 months.

select * from books
select * from issued_status
select * from members

create table active_member_id as
select * from members
where member_id IN
(
select distinct issued_member_id from issued_status
where issued_date >= current_date - interval '27 months')

select * from active_member_id

--Task 17: Find Employees with the Most Book Issues Processed
--Write a query to find the top 3 employees who have processed the most book issues. 
--Display the employee name, number of books processed, and their branch.

select * from employees
select * from issued_status
select * from branch

select  emp_name, br.*, count(*) as processed_count from employees e 
join issued_status ist on ist.issued_emp_id  = e.emp_id
join branch br on br.branch_id = e.branch_id 
group by emp_name, br.branch_id
order by processed_count desc limit 3

/*Alternate code
SELECT 
    e.emp_name,
    b.*,
    COUNT(ist.issued_id) as no_book_issued
FROM issued_status as ist
JOIN
employees as e
ON e.emp_id = ist.issued_emp_id
JOIN
branch as b
ON e.branch_id = b.branch_id
GROUP BY 1, 2 order by no_book_issued desc limit 3 */

--Task 18: Identify Members Issuing High-Risk Books
--Write a query to identify members who have issued books more than twice with the status "damaged" in the books table. 
--Display the member name, book title, and the number of times they've issued damaged books. In our dataset , there are not any
--damaged book , so we are not going to solve this ... 
select * from issued_status
select * from return_status
select * from books

--Task 19: Stored Procedure Objective: 
--Create a stored procedure to manage the status of books in a library system. 
--Description: Write a stored procedure that updates the status of a book in the library based on its issuance. 
--The procedure should function as follows: 
--The stored procedure should take the book_id as an input parameter. 
--The procedure should first check if the book is available (status = 'yes'). 
--If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 
--If the book is not available (status = 'no'), the procedure should return an error message 
--indicating that the book is currently not available.
select * from books
select * from issued_status

/*DROP PROCEDURE update_status(p_issued_id varchar(10), p_issued_member_id varchar(30),p_issued_book_isbn varchar(30), p_issued_emp_id varchar(30) )
*/
create or replace procedure update_status(p_issued_id varchar(10), p_issued_member_id varchar(30), 
p_issued_book_isbn varchar(30), p_issued_emp_id varchar(30) )
language plpgsql 
as $$

declare v_status varchar (30); v_book_name varchar(80);

begin

select status 
into v_status
from books
where isbn = p_issued_book_isbn;

select issued_book_name
into v_book_name
from issued_status
where issued_book_isbn = p_issued_book_isbn;

if v_status = 'yes' or 'Yes' then

insert into 
issued_status(issued_id, issued_member_id, issued_book_name, issued_date, issued_book_isbn, issued_emp_id)
values 
(p_issued_id, p_issued_member_id, v_book_name, current_date, p_issued_book_isbn, p_issued_emp_id);

update books
set status = 'no'
where isbn = p_issued_book_isbn;

raise notice 'Book records updated successfully: %', p_issued_book_isbn;

else

        RAISE NOTICE 'Sorry to inform you the book you have requested is unavailable book_isbn: %', p_issued_book_isbn;

end if;

end;
$$

--Test Stored procedure

CALL update_status('IS155', 'C108', '978-0-553-29698-2', 'E104');

--delete from issued_status where issued_id = 'IS155'

select * from issued_status where issued_book_isbn = '978-0-553-29698-2'
select * from books where isbn = '978-0-553-29698-2'

