/*
Reload cost_centres and payments after fixing encoding symbols in cost_centre (Python, 02_clean_data).
"û" changed to "-" and "Æ" changed to "’". 250 rows, 41 names. Unique cost centres went from 1,334 to 1,293.
Row count (205,166) and total (£2,228,304,528.12) unchanged.
*/

--Step 0: Make a backup copy
select * into payments_backup from payments;
select * into cost_centres_backup from cost_centres;

--Step 1: Empty the payments table
truncate table payments;

--Step 2: Empty the cost_centres table
delete from cost_centres;
dbcc checkident ('cost_centres', reseed, 0);

--Step 3: Reload the staging table
-- Re-imported payments_clean.csv as stg_payments using the Import Flat File wizard (payment_amount as decimal(18,2))
drop table stg_payments;

--Step 4: Check the staging table
select count(*) as number_rows, sum(payment_amount) as total_paid
from stg_payments;

select count(*) as rows_with_symbols
from stg_payments
where cost_centre like N'%Æ%' or cost_centre like N'%û%';


--Step 5: Refill cost_centres
insert into cost_centres (cost_centre)
select distinct cost_centre
from stg_payments;

select count(*) as cost_centre_rows from cost_centres;




--Step 6: Refill payments
insert into payments (transaction_id, pay_date, payment_amount, vendor_id,
                      expense_account_id, cost_centre_id, project_name, source_file)
select s.transaction_id, s.pay_date, s.payment_amount, v.vendor_id, e.expense_account_id,
       c.cost_centre_id, s.project_name, s.source_file
from stg_payments as s
inner join vendors as v
    on s.vendor_name = v.vendor_name
inner join expense_accounts as e
    on s.expense_account = e.expense_account
inner join cost_centres as c
    on s.cost_centre = c.cost_centre;

select count(*) as number_rows, sum(payment_amount) as total_paid
from payments;


--Step 7: Check the view
select count(*) as rows_with_symbols
from payments_report
where cost_centre like N'%Æ%' or cost_centre like N'%û%';

select cost_centre, count(*) as number_of_payments
from payments_report
where cost_centre like N'Children%Homes Salaries'
group by cost_centre;

select count(*) as rows_with_symbols
from payments_report
where cost_centre collate Latin1_General_BIN like N'%Æ%'
   or cost_centre collate Latin1_General_BIN like N'%û%';

--Step 8: Tidy up
drop table payments_backup;
drop table cost_centres_backup;