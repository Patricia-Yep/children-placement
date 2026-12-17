/*  This is a separate project from the Bristol City Council payment analysis.  
This project uses the same data from the previous project.  Monthly payment data over £500 from
April 2023 to March 2026, which is 3 fiscal years.  Fiscal year starts in April and ends in March of the following year.

A News reports in June 2024 show that Bristol had to place children in care to homes over 100 miles away because
there was a shortage of homes in the area.  Due to care home shortage and increase in demand, 
Bristol had to relie on these expensive placements.  

In another news story in October 2025, Bristol has devised a plan in May 2025 to bring children back to Bristol into their family homes
or in foster homes.  Children often do better with their own familiies or foster homes and to address
the crisis of ballooning cost to put children in care houses outside the city.  

Bristol publically publishes their supplier payments.  They provide descriptions of where the payments go to.
The goal of this analysis is look at the cost of housing children in out of town care homes for the period of
April 2023 to March 2026.  The analysis will also look at foster care number and different accommodations for children.
The analysis will also look at the comparison of news totals for out of town care homes for children and how they compare in our analysis


This sql query looked at the potentially 3 different areas the analysis could have focused on.  Children's placement
had the data that could most closely be compared to values in the news and therefore was choosen for that reason.
To find the expenses that related to children in placement, key words like Placement, residential, foster, and children
use to find all expenses.  Then a judgement call was made to determine if these expenses were related to children placement or
something unrelated.  Eg.  There were transport, fees, supplies and repairs that related to child placement but unrelated to 
placement itself and therefore was left out of the analysis.  There was a new column created called Placement_Type that breakdown
placement into 7 different categories.


descriptions of the placement types use to do the analysis here:  some of the choices were judgment call.  But the total was <£60K so amount was immaterial to the total abount
Type:  What it is

Residential (out of Bristol)
A children's home run by a company, with staff on shift 24 hours a day. "Out of Authority" means the home is outside Bristol's area.
This is the most expensive type, often £5,000+ a week per child.

Fostering agencies
A child lives with a foster family that is recruited, trained and supported by a private fostering company.
The council pays the company, which then pays the carer.

Family-based
A child lives with a family arranged by the council itself: the council's own foster carers, adoption,
or relatives looking after the child under a court order (SGO (Special Guardianship Order) and RO (Residence Order)
Both are court orders that let a relative or family friend raise the child).

Supported accommodation 16+
Housing for 16- and 17-year-olds in care, such as a flat or shared house, where support workers visit or are on site.
They're not cared for 24/7 like in a children's home; the aim is to prepare them for adult life.

Unregistered
A placement in accommodation that isn't registered with Ofsted, the government body that inspects children's homes in England.
Councils usually use these in emergencies, when no registered place can be found for a child with very complex needs.
They tend to be very expensive and are heavily criticised.

Secure
A locked placement where a child's freedom is restricted.
It covers a secure children's home, used only with a court's permission when a child is at serious risk of harming themselves
or others, and youth remand (YJS), where a child is held in youth custody while waiting for a court case.

Parent & baby / assessment
A parent and their baby live in a unit together
while professionals assess whether the parent can safely care for the child.

*/
--determine one of 3 topics I can do further analysis on.
--Children's care
select expense_account, count(*) as number_of_payments, sum(payment_amount) as total_payment
from payments_report
where expense_account like '%placement%'
	or expense_account like '%residential%'
	or expense_account like '%foster%'
	or expense_account like '%children%'
group by expense_account
order by total_payment desc;

select cost_centre, count(*) as number_of_payments, sum(payment_amount) as total_payment
from payments_report
where cost_centre like '%placement%'
	or cost_centre like '%residential%'
	or cost_centre like '%foster%'
	or cost_centre like '%children%'
group by cost_centre
order by total_payment desc;

--Temporary Housing
select expense_account, count(*) as number_of_payments, sum(payment_amount) as total_payment
from payments_report
where expense_account like '%temporary%'
	or expense_account like '%accommodation%'
	or expense_account like '%hotel%'
	or expense_account like '%homeless%'
	or expense_account like '%B&B%'
	or expense_account like '%acquisition%'
group by expense_account
order by total_payment desc;

select cost_centre, count(*) as number_of_payments, sum(payment_amount) as total_payment
from payments_report
where cost_centre like '%temporary%'
	or cost_centre like '%accommodation%'
	or cost_centre like '%hotel%'
	or cost_centre like '%homeless%'
	or cost_centre like '%B&B%'
	or cost_centre like '%acquisition%'
group by cost_centre
order by total_payment desc;

--SEND - (Special Eucational Needs and Disabilities)
select expense_account, count(*) as number_of_payments, sum(payment_amount) as total_payment
from payments_report
where expense_account like '%HNB%'   --HNB is (High Needs Block) funding to support young people with special educational needs and disabilities (SEND)
	or expense_account like '%SEND%'
	or expense_account like '%special%'
	or expense_account like '%independent%'
	or expense_account like '%school transport%'
group by expense_account
order by total_payment desc;

select cost_centre, count(*) as number_of_payments, sum(payment_amount) as total_payment
from payments_report
where cost_centre like '%HNB%'
	or cost_centre like '%SEND%'
	or cost_centre like '%special%'
	or cost_centre like '%independent%'
	or cost_centre like '%school transport%'
group by cost_centre
order by total_payment desc;


/*Choosing Children placement for further anlaysis.
	Start by finding all the expense_acccount and cost_centre descriptions that pertain to
	Children placement.  
*/
select expense_account, cost_centre, count(*) as number_of_payments, sum(payment_amount) as total_payment
from payments_report
where expense_account like 'TPP - Placement%'
group by expense_account, cost_centre
order by total_payment desc;

select expense_account, cost_centre, count(*) as number_of_payments, sum(payment_amount) as total_payment
from payments_report
where cost_centre like 'Out Of Authority%'
	or cost_centre like 'Independent Fostering%'
	or cost_centre like 'Un-Registered%'
	or cost_centre like 'Block Placement Voids%'
	or cost_centre like 'External Supported Accommodation%'
	or cost_centre like 'YJS Remand%'
	or cost_centre like 'Agency Support Placements%'
	or cost_centre like 'Secure%'
group by expense_account, cost_centre
order by total_payment desc;

select case	
			when cost_centre = 'Out Of Authority - Placements' then 'Residential (out of Bristol)'
			when cost_centre in ('Independent Fostering Agencies', 'Agency Support Placements', 'Family Finding Placement Team',
									'Joint Commissioning (Children) Team') then 'Fostering agencies'
			when cost_centre = 'External Supported Accommodation' then 'Supported accommodation 16+'
			when cost_centre = 'Un-Registered Placements' then 'Unregistered'
			when cost_centre in ('Secure', 'YJS Remand Placements') then 'Secure'
			when cost_centre in ('Parent & Baby Unit - Citywide', 'East Central Social Work Team',
									'East/Central Safeguarding Team', 'East/Central Neighbourhood Team (Family Help and Safeguarding)')
									then 'Parent & baby / assessment'
			when cost_centre in ('Family Placement Team (Fostering)', 'In House Fostering', 'Adoption',
								'Children in Care - Service User Costs', 'RO & SGO', 'SGO (Special Guardianship Orders)',
								'South Social Work Team') then 'Family-based' end as placement_type,
			expense_account, cost_centre, pay_date, fy_start, vendor_name, payment_amount 
from payments_report
where (expense_account like 'TPP - Placement%' or cost_centre = 'YJS Remand Placements');


select case	
			when cost_centre = 'Out Of Authority - Placements' then 'Residential (out of Bristol)'
			when cost_centre in ('Independent Fostering Agencies', 'Agency Support Placements', 'Family Finding Placement Team',
									'Joint Commissioning (Children) Team') then 'Fostering agencies'
			when cost_centre = 'External Supported Accommodation' then 'Supported accommodation 16+'
			when cost_centre = 'Un-Registered Placements' then 'Unregistered'
			when cost_centre in ('Secure', 'YJS Remand Placements') then 'Secure'
			when cost_centre in ('Parent & Baby Unit - Citywide', 'East Central Social Work Team',
									'East/Central Safeguarding Team', 'East/Central Neighbourhood Team (Family Help and Safeguarding)')
									then 'Parent & baby / assessment'
			when cost_centre in ('Family Placement Team (Fostering)', 'In House Fostering', 'Adoption',
								'Children in Care - Service User Costs', 'RO & SGO', 'SGO (Special Guardianship Orders)',
								'South Social Work Team') then 'Family-based' end as placement_type,
			cost_centre, count(*) as number_of_payments, sum(payment_amount) as total_payment 
from payments_report
where (expense_account like 'TPP - Placement%' or cost_centre = 'YJS Remand Placements')
group by cost_centre
order by total_payment desc;

--created a view specific to children placement that will be used in this analysis
create or alter view children_placements as
with placements as (	
			select case	
			when cost_centre = 'Out Of Authority - Placements' then 'Residential (out of Bristol)'
			when cost_centre in ('Independent Fostering Agencies', 'Agency Support Placements', 'Family Finding Placement Team',
									'Joint Commissioning (Children) Team') then 'Fostering agencies'
			when cost_centre = 'External Supported Accommodation' then 'Supported accommodation 16+'
			when cost_centre = 'Un-Registered Placements' then 'Unregistered'
			when cost_centre in ('Secure', 'YJS Remand Placements') then 'Secure'
			when cost_centre in ('Parent & Baby Unit - Citywide', 'East Central Social Work Team',
									'East/Central Safeguarding Team', 'East/Central Neighbourhood Team (Family Help and Safeguarding)')
									then 'Parent & baby / assessment'
			when cost_centre in ('Family Placement Team (Fostering)', 'In House Fostering', 'Adoption',
								'Children in Care - Service User Costs', 'RO & SGO', 'SGO (Special Guardianship Orders)',
								'South Social Work Team') then 'Family-based' end as placement_type,
			expense_account, cost_centre, pay_date, fy_start, vendor_name, payment_amount 
from payments_report
where (expense_account like 'TPP - Placement%' or cost_centre = 'YJS Remand Placements')
)
select *
from placements
where placement_type is not null;

select count(*) as number_of_payments, sum(payment_amount) as total_payment
from children_placements;


--Step 3a Totals by Type, one column per year
--children placement spending by fiscal year
select	sum(case	when fy_start = 2023 then payment_amount end) as fy_2023_24,
		sum(case when fy_start = 2024 then payment_amount end) as fy_2024_25,
		sum(case when fy_start = 2025 then payment_amount end) as fy_2025_26
from children_placements
where month(pay_date)<>3;

--Step 3b: Each type's share of the year
select	fy_start, 
		placement_type,
		sum(payment_amount)as total_payment,
		sum(payment_amount)*100.0
	/sum(sum(payment_amount)) over (partition by fy_start) as pct_of_year
from children_placements
where month(pay_date)<>3
group by placement_type, fy_start
order by placement_type, fy_start;

--find out if 'Unregistered' placement_type vendors are new or a recording change
select vendor_name, count(*) as number_of_payments, sum(payment_amount) as total_payment, min(pay_date) as first_payment_date
from children_placements
where month(pay_date)<>3 and placement_type = 'Unregistered'
group by vendor_name
order by total_payment desc;

/*where else were the 'Unregistered' vendors paid?
 3 biggest supported accommodation providers in 203/24 moved payments to 'Unregistered' type
Ofsted regquired supported accommodation providers to be registered and to be inspected which may have
caused the change from supported accommodation to Unregistered providers.
*/
select vendor_name, placement_type,
	sum(case when fy_start =2023 then payment_amount end) as fy_2023_24,
	sum(case when fy_start =2024 then payment_amount end) as fy_2024_25,
	sum(case when fy_start =2025 then payment_amount end) as fy_2025_26
from children_placements
where month(pay_date)<>3 and vendor_name in (select vendor_name
                      from children_placements
                      where placement_type = 'Unregistered') 
group by vendor_name, placement_type
order by vendor_name desc;




--Step 4 quarterky spending before and after May 2025 (When new initiative started to reduce
--out of town children placement by placing in foster care or in home placements)

with quarterly as (
	select fy_start, pay_date, payment_amount,
		case
			when month(pay_date) between 4 and 6 then 1
			when month(pay_date) between 7 and 9 then 2
			when month(pay_date) between 10 and 12 then 3
			else 4
			end as fiscal_quarter,
		case 
			when placement_type = 'Residential (out of Bristol)' then 'Residential'
			when placement_type = 'Fostering agencies' then 'Fostering agencies'
			when placement_type in ('Supported accommodation 16+', 'Unregistered') then 'Supported + Unregistered'
			end as group_name
	from children_placements
	where month(pay_date) <>3
	)
select	fy_start,
		fiscal_quarter,
		group_name,
		sum(payment_amount) as total_payment,
		count(distinct(month (pay_date))) as distinct_month,  --due to missing March 2025 data.   Q4 only has 2 months.  Keeps averages consist over all quarters 
		sum(payment_amount)/count(distinct(month(pay_date))) as avg_per_month
from quarterly
where group_name is not null
group by group_name, fiscal_quarter, fy_start
order by group_name, fiscal_quarter, fy_start;

/*Step 5: Residential providers, more placements or higher prices?
•Payments rose 76% (894 ? 1,576)
•Providers rose 20% (70 ? 84)
So the extra spending didn't just go to more providers.
It came from more payments (more placements), and those were spread across more providers.
*/

--5a: Volume or price?
select	fy_start, count(*) as number_of_payments,
		count(distinct(vendor_name)) as number_distinct_vendors,
		sum(payment_amount) as total_payment,
		round(AVG(payment_amount),2) as avg_payment
from children_placements
where placement_type = 'Residential (out of Bristol)' and month(pay_date) <>3
group by fy_start
order by fy_start;


--5b:  is the money concentrated in a few providers?

with yearly_total as (
	select vendor_name, fy_start,
	sum(payment_amount) vendor_total,
	row_number () over (partition by fy_start order by sum(payment_amount) desc) as vendor_rank
	from children_placements
	where placement_type = 'Residential (out of Bristol)' and month(pay_date) <>3
	group by fy_start, vendor_name
	)
select	fy_start,
		sum(vendor_total) as residential_total,
		sum(case when vendor_rank <= 10 then vendor_total end) as top10_total,
		sum(case when vendor_rank <= 10 then vendor_total end)*100.0/
		sum(vendor_total) as top10_pct
from yearly_total
group by fy_start
order by fy_start;


--Step 6, the council's own homes
--6a: Find the right cost centres (leave out 'Looked After Children' 
-- and 'Children’s Homes Salaries' because unrelated to building children housing

select	cost_centre,
		count(*) as number_of_payments,
		sum(payment_amount) as total_payment
from payments_report
where	(cost_centre like '%Children%Home%' or
		cost_centre like '%Children%Residential%' or
		cost_centre like '%Looked After Children%')
		and month(pay_date) <>3
group by cost_centre
order by total_payment desc;

--this is how much march totals add to the overall total
select	cost_centre,
		count(*) as number_of_payments,
		sum(payment_amount) as total_payment
from payments_report
where	(cost_centre like '%Children%Home%' or
		cost_centre like '%Children%Residential%' or
		cost_centre like '%Looked After Children%')
group by cost_centre
order by total_payment desc;

-- Step 6b - Compare by year

with own_homes as (
	select fy_start,  sum(payment_amount) as own_home_total
from payments_report
where cost_centre in ( 'Capital - Children''s Residential Programme', 'Capital - Provision of Children Homes (Goram, Lockleaze)',
						'Capital - Children’s Homes - DfE Grant funded project', 'Children’s Homes Strategic Delivery Partner',
						'Capital - Looked After Children Property works')
						and month(pay_date)<>3
group by fy_start
),
outside as (
	select fy_start, sum(payment_amount) as outside_total 
from children_placements
where placement_type = 'Residential (out of Bristol)' and month(pay_date) <>3
group by fy_start
)
select o.fy_start, oh.own_home_total, o.outside_total, o.outside_total*1.0/oh.own_home_total as outside_per_1_own_home
from own_homes as oh
join outside as o on oh.fy_start=o.fy_start
order by o.fy_start;


