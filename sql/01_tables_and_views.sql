
--Check data transferred correctly
select count(*)
from stg_expense_category_map;

select count(*)
from stg_payments;

select sum(payment_amount) as total_payment, min(pay_date) as min_date, max(pay_date) as max_date
from stg_payments;

select count(*) as no_project_name_noted
from stg_payments
where project_name is null;

-- Design linked tables
CREATE TABLE vendors (                      --create vendors table
    vendor_id   INT IDENTITY(1,1) PRIMARY KEY,
    vendor_name NVARCHAR(255) NOT NULL
);

INSERT INTO vendors (vendor_name)
SELECT DISTINCT vendor_name
FROM stg_payments;

Create Table cost_centres (                  --create cost_centres table
	cost_centre_id  INT Identity(1,1) Primary Key,
	cost_centre nvarchar(255) not null
);

Insert into cost_centres (cost_centre)
select distinct cost_centre
from stg_payments;

select count(*) as count_vendor_rows
from vendors;

select count(*) as count_cost_centre_rows
from cost_centres;

SELECT TOP 5 *
FROM vendors;

SELECT TOP 5 *
FROM cost_centres;



Create Table expense_accounts (                 --create expense_accounts table
	expense_account_id INT Identity(1,1) Primary Key,
	expense_account nvarchar (255) not null,
	category nvarchar (100) not null
);

Insert into  expense_accounts (expense_account, category)
select expense_account, category
from stg_expense_category_map;

select top 5 *
from expense_accounts;

--create payments table with foreign keys
CREATE TABLE payments (                               --create payments table
    payment_line_id    INT IDENTITY(1,1) PRIMARY KEY,
    transaction_id     BIGINT NOT NULL,
    pay_date           DATE NOT NULL,
    payment_amount     DECIMAL(18,2) NOT NULL,
    vendor_id          INT NOT NULL FOREIGN KEY REFERENCES vendors(vendor_id),
    expense_account_id INT NOT NULL FOREIGN KEY REFERENCES expense_accounts(expense_account_id),
    cost_centre_id     INT NOT NULL FOREIGN KEY REFERENCES cost_centres(cost_centre_id),
    project_name       NVARCHAR(255) NULL,
    source_file        NVARCHAR(50) NOT NULL
);

Insert into payments (transaction_id, pay_date, payment_amount, vendor_id,
					  expense_account_id, cost_centre_id, project_name, source_file)
		select s.transaction_id, s.pay_date, s.payment_amount, v.vendor_id, e.expense_account_id,
			   c.cost_centre_id, s.project_name, s.source_file
from stg_payments as s
inner join vendors as v
	on s.vendor_name=v.vendor_name
inner join expense_accounts as e
	on s.expense_account= e.expense_account
inner join cost_centres as c
	on s.cost_centre = c.cost_centre;

select top 5 *
from payments;

select count(*) as number_rows, sum(payment_amount) as total_paid
from payments;


select top 5 p.payment_line_id, p.transaction_id, p.pay_date, p.payment_amount, 
			 v.vendor_name, e.expense_account, c.cost_centre, p.project_name, p.source_file
from payments as p
	join vendors as v
		on p.vendor_id=v.vendor_id
	join expense_accounts as e
		on p.expense_account_id=e.expense_account_id
	join cost_centres as c
		on p.cost_centre_id=c.cost_centre_id;

/*
Create a view, payments_report, to adjust the mapping categories for items 'TPP - Other' and 'Services - Fees and Charges'.
The SQL view will ease Power BI dashboard later because one consistent definition for each category
*/

create or alter view payments_report as
select p.payment_line_id, p.transaction_id, p.pay_date, 
	case
		when month(p.pay_date)>= 4 then year(p.pay_date) 
		else year(p.pay_date)-1
		end as fy_start,
	p.payment_amount,
	coalesce(va.standard_name, v.vendor_name) as vendor_name,
	v.vendor_name as original_vendor_name,
	e.expense_account,
	c.cost_centre,
	p.project_name,
	e.category,
		case
			--TPP - Other rules
			when e.expense_account = 'TPP - Other' and c.cost_centre like '%PFI%'
				then 'PFI Contracts'
			when e.expense_account = 'TPP - Other'
				and (c.cost_centre like 'Highways%' or c.cost_centre like 'Traffic%' or
				c.cost_centre like 'Parking%')
				then 'Highways, Traffic & Vehicles'

			--Services - Fees and Charges rules
			when e.expense_account = 'Services - Fees and Charges'
				and c.cost_centre IN ('CAZ Vehicle Financial Support', 'Heat Pump Ready Project')
				Then 'Grants & Contributions'
			when e.expense_account = 'Services - Fees and Charges'
				and (c.cost_centre like 'Parking%' or c.cost_centre like 'CAZ%')
				Then 'Highways, Traffic & Vehicles'
			when e.expense_account = 'Services - Fees and Charges'
				and (c.cost_centre IN ('Domestic Abuse', 'Child Exploitation Strategic Partnership',
				'WE WORK For Everyone', 'Public Health Grant') or c.cost_centre like  'HNB:%')
				Then 'Care & Support Services'
			when e.expense_account = 'Services - Fees and Charges'
				and c.cost_centre like ('Translation%')
				Then 'Professional Services'
			when e.expense_account = 'Services - Fees and Charges'
				and c.cost_centre ='On Site'
				Then 'Staffing & Employee Costs'
			when e.expense_account = 'Services - Fees and Charges'
				and c.cost_centre IN ('Corporate Management - Direct charges')
				Then 'Finance, Loans & Tax'
			when e.expense_account = 'Services - Fees and Charges'
				and c.cost_centre IN ('BIDS suspense')
				Then 'Premises & Utilities'
			
				ELSE e.category
       END AS report_category
FROM payments AS p
JOIN vendors AS v ON p.vendor_id = v.vendor_id
left join vendor_alias as va on v.vendor_name=va.original_name
JOIN expense_accounts AS e ON p.expense_account_id = e.expense_account_id
JOIN cost_centres AS c ON p.cost_centre_id = c.cost_centre_id;

select report_category, count(*) as payments, sum(payment_amount) as total_paid
from payments_report
group by report_category
order by total_paid desc;


select count(*) as payment_rows,
       sum(payment_amount) as total_paid,
       count(distinct vendor_name) as vendors_corrected,
       count(distinct original_vendor_name) as vendors_original
from payments_report;
