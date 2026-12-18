# Is Bristol bringing children home? What three years of placement payments show

## Summary

In 2024, Bristol City Council was reported to be sending children in care to homes more than 100 miles away, because of a shortage of local placements. From May 2025, the council set up a new team to bring children back to live with their families or with foster carers in Bristol. This project uses the council's published supplier payments to test what happened to placement spending.

**Key findings** (April to February of each financial year):

- Spending on children's placements rose **26%**, from £45.1M in 2023/24 to £57.1M in 2025/26.
- **Residential placements outside Bristol** drove the increase: up **71%**, growing from 44% to 59% of placement spending.
- The growth came from **more placements, not bigger invoices**, spread across a growing number of smaller providers.
- An apparent **40% fall** in supported accommodation for 16–17-year-olds was mostly the **same providers being recorded as "unregistered"**, likely linked to new Ofsted registration rules.
- In 2025/26, after the team started, residential spending **stopped climbing** and supported + unregistered spending **fell by about a quarter**. These are early signs consistent with the council's plans, but the data cannot prove the cause.
- For every **£1** spent building its own children's homes, Bristol spent about **£21** on outside residential placements.

## Background

In June 2024, [ITV reported](https://www.itv.com/news/westcountry/2024-06-20/shortage-of-care-homes-sees-children-sent-more-than-100-miles-away) that Bristol was sending children in care to homes over 100 miles away, because of a shortage of local placements and rising demand. Out-of-area placements cost the council £23 million in 2023/24.

In response, Bristol set up a new team in May 2025 to bring children back to live with their families or with foster carers in Bristol. The team's role is to provide "intensive intervention" so that fewer children need to be placed in care ([Bristol Post](https://www.bristolpost.co.uk/news/bristol-news/millions-saved-through-bristol-scheme-10588433)).

## Data

| | |
|---|---|
| Source | Bristol City Council supplier payments over £500 [Bristol Data](https://www.bristol.gov.uk/council/council-spending-and-performance/spending-over-500) |
| Period | April 2023 – March 2026 (35 monthly files) |
| Rows | 205,166 payments |
| Total | £2.23B |
| Financial year | April to March |

**Cleaning in brief:** encoding fixes, standardised vendor names, and every monthly file reconciled to the council's published totals.

**Missing month:** the council did not publish the March 2025 file. To compare the years fairly, **March is excluded from every year**, so all three years cover the same 11 months (April to February).

The 35 raw monthly files are not included. Download them from the Bristol link above into data/raw/<year>/ to re-run 01_load_data.ipynb.

## Purpose

This analysis identifies the payments for children's placements, measures how spending on out-of-area residential placements changed compared with other placement types (fostering agencies, family-based care, supported accommodation, unregistered, secure, and parent & baby assessment), and assesses whether spending changed after the team started in May 2025.

## Defining children's placements

Exploratory queries searched for keywords such as "placement", "residential", "foster" and "children" to find the payments related to children's placements. Each result was then reviewed by hand, including the vendors paid:

- **Excluded as not children's placements:** special educational needs school placements (cost centres starting "HNB:"), adult care, and Block Placement Voids (paid to adult care and NHS providers).
- **Excluded as not placement fees:** taxis, fees, consultants and staff costs recorded against placement teams (about £0.7M in total).

The result is **7 placement types**, saved as a SQL view called `children_placements` (17,043 payments, £173.1M over the three years).

| Type | Description |
|---|---|
| **Residential (out of Bristol)** | A children's home run by a company outside the Bristol area, with staff on shift 24 hours a day. |
| **Fostering agencies** | A child lives with a foster family that is recruited, trained and supported by a private fostering company. |
| **Family-based** | A child lives with a family arranged by the council itself: the council's own foster carers, adoption, or relatives looking after the child under a court order (Special Guardianship Order or Residence Order). |
| **Supported accommodation 16+** | Housing for 16- and 17-year-olds in care, such as a flat or shared house, where support workers visit or are on site. The aim is to prepare them for adult life. |
| **Unregistered** | A placement with a provider that is not registered with Ofsted, the government body that inspects children's homes in England. |
| **Secure** | A locked placement: a secure children's home, used only with a court's permission when a child is at serious risk of harming themselves or others, or youth remand. |
| **Parent & baby / assessment** | A parent and their baby live in a unit together while professionals assess whether the parent can safely care for the child. |

Most types were assigned by **cost centre** (Description 2 column in the original data), because the expense account (Description 1 in the original data) can be misleading: "TPP - Placement Foster Care Agency" is also used for supported accommodation and unregistered placements. A few small council team rows (under £60,000 in total) were judgement calls between fostering agencies and family-based care.

<details>
<summary>Show SQL: children_placements view</summary>

```sql
create or alter view children_placements as
with placements as (
    select case
        when cost_centre = 'Out Of Authority - Placements' then 'Residential (out of Bristol)'
        when cost_centre in ('Independent Fostering Agencies', 'Agency Support Placements',
                             'Family Finding Placement Team', 'Joint Commissioning (Children) Team')
             then 'Fostering agencies'
        when cost_centre = 'External Supported Accommodation' then 'Supported accommodation 16+'
        when cost_centre = 'Un-Registered Placements' then 'Unregistered'
        when cost_centre in ('Secure', 'YJS Remand Placements') then 'Secure'
        when cost_centre in ('Parent & Baby Unit - Citywide', 'East Central Social Work Team',
                             'East/Central Safeguarding Team',
                             'East/Central Neighbourhood Team (Family Help and Safeguarding)')
             then 'Parent & baby / assessment'
        when cost_centre in ('Family Placement Team (Fostering)', 'In House Fostering', 'Adoption',
                             'Children in Care - Service User Costs', 'RO & SGO',
                             'SGO (Special Guardianship Orders)', 'South Social Work Team')
             then 'Family-based'
        end as placement_type,
        expense_account, cost_centre, pay_date, fy_start, vendor_name, payment_amount
    from payments_report
    where (expense_account like 'TPP - Placement%' or cost_centre = 'YJS Remand Placements')
)
select *
from placements
where placement_type is not null;
```

</details>

## Key findings

### 1. Residential placements outside Bristol grew 71% and now take 59% of placement spending

Total placement spending rose from £45.1M to £57.1M. Residential placements outside Bristol grew from £19.7M to £33.8M, an increase of **£14.1M (71%)**. Their share of placement spending rose by **15.5 percentage points**, from 43.6% to 59.1%. Fostering agencies grew more slowly (+17%), and their share fell slightly.

| Placement type | 2023/24 | 2024/25 | 2025/26 |
|---|---|---|---|
| Residential (out of Bristol) | £19.68M (43.6%) | £28.73M (51.9%) | £33.76M (59.1%) |
| Supported accommodation 16+ | £14.60M (32.3%) | £9.40M (17.0%) | £8.81M (15.4%) |
| Fostering agencies | £9.18M (20.3%) | £10.34M (18.7%) | £10.78M (18.9%) |
| Unregistered | – | £5.58M (10.1%) | £2.57M (4.5%) |
| Parent & baby / assessment | £1.21M (2.7%) | £1.06M (1.9%) | £0.64M (1.1%) |
| Secure | £0.39M (0.9%) | £0.13M (0.2%) | £0.48M (0.8%) |
| Family-based | £0.09M (0.2%) | £0.13M (0.2%) | £0.06M (0.1%) |
| **Total** | **£45.15M** | **£55.36M** | **£57.09M** |

*April to February of each financial year. Percentages are each type's share of that year's total.*

<details>
<summary>Show SQL</summary>

```sql
select fy_start,
       placement_type,
       sum(payment_amount) as total_payment,
       sum(payment_amount) * 100.0
           / sum(sum(payment_amount)) over (partition by fy_start) as pct_of_year
from children_placements
where month(pay_date) <> 3
group by placement_type, fy_start
order by placement_type, fy_start;
```

</details>


### 2. The fall in supported accommodation was mostly relabelling, not less spending

At first, supported accommodation for 16–17-year-olds appears to fall 40%, from £14.6M to £8.8M. But the "Unregistered" category only appears in the data from **May 2024**. Checking the vendors shows that Bristol's three biggest supported accommodation providers in 2023/24 were paid under **Unregistered** from 2024/25 onwards:

| Vendor | Type | 2023/24 | 2024/25 | 2025/26 |
|---|---|---|---|---|
| Nurseline Community Services | Supported accommodation | £3.60M | £0.93M | – |
| | Unregistered | – | £2.05M | £0.65M |
| Kingdom Youth Services | Supported accommodation | £2.06M | £0.31M | £0.08M |
| | Unregistered | – | £0.56M | £0.03M |
| Liberty Intervention and Mentoring | Supported accommodation | £1.05M | £0.05M | – |
| | Unregistered | – | £0.24M | £0.01M |

These three providers' supported accommodation payments fell by about £6.6M, which is **more than the whole £5.8M drop** in that type.

A likely reason is a national rule change: from October 2023, providers of supported accommodation for 16- and 17-year-olds in care [had to register with Ofsted](https://www.gov.uk/government/news/government-bans-unregulated-accommodation-for-young-people-in-care). The timing fits, but the payment data cannot confirm the link.

Viewed together, supported + unregistered spending was **flat**, then **fell by about a quarter** in 2025/26:

| | 2023/24 | 2024/25 | 2025/26 |
|---|---|---|---|
| Supported + Unregistered | £14.60M | £14.97M | £11.38M |

<details>
<summary>Show SQL</summary>

```sql
select vendor_name, placement_type,
       sum(case when fy_start = 2023 then payment_amount end) as fy_2023_24,
       sum(case when fy_start = 2024 then payment_amount end) as fy_2024_25,
       sum(case when fy_start = 2025 then payment_amount end) as fy_2025_26
from children_placements
where month(pay_date) <> 3
  and vendor_name in (select vendor_name
                      from children_placements
                      where placement_type = 'Unregistered')
group by vendor_name, placement_type
order by vendor_name, placement_type;
```

</details>

### 3. After May 2025, residential spending stopped climbing and supported + unregistered fell

To see *when* spending changed, the three largest groups were compared by financial quarter. Because March is excluded, Q4 covers only two months, so each quarter is shown as **average spending per month**.

![Average monthly spending by quarter](images/quarterly_spending.png)

*Source: Bristol City Council supplier payments over £500, April 2023 – February 2026. Average monthly spending per financial quarter (Q1 = April–June). Years are financial years starting in April; 2023 = 2023/24. March excluded from all years because the March 2025 file was not published. Chart created in Excel from the SQL results below.*

- **Residential** rose from about £1.4M a month to £3.3M by early 2025. In 2025/26 it stayed at around £3.2–3.3M a month instead of climbing further. The latest quarter (January–February 2026) was the first to be lower than the same quarter a year earlier (£2.96M compared with £3.29M).
- **Supported + unregistered** was steady at about £1.34M a month for two years, then fell from April 2025 to £0.88M a month by January–February 2026, about a third lower than a year earlier.
- **Fostering agencies** stayed broadly flat at around £0.8–1.1M a month.

Spending on fostering agencies did not rise noticeably. If children moved from residential care into agency foster care, a larger increase might be expected there. However, payments to the council's own foster carers are not published, so a move into council foster care or back home would not show up in this data.

<details>
<summary>Show SQL</summary>

```sql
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
            when placement_type in ('Supported accommodation 16+', 'Unregistered')
                 then 'Supported + Unregistered'
        end as group_name
    from children_placements
    where month(pay_date) <> 3
)
select fy_start,
       fiscal_quarter,
       group_name,
       sum(payment_amount) as total_payment,
       count(distinct month(pay_date)) as distinct_month,
       sum(payment_amount) / count(distinct month(pay_date)) as avg_per_month
from quarterly
where group_name is not null
group by group_name, fiscal_quarter, fy_start
order by group_name, fiscal_quarter, fy_start;
```

</details>

**What this means:** the yearly total for residential still grew in 2025/26 (+17.5%), because spending had already risen to a higher level during 2024/25. Within 2025/26, though, it stopped rising. This is an early sign consistent with the council's plans, but the team had only been running for about 10 months of this data, and payments are often made weeks after the care is provided.

### 4. Residential growth came from more placements, spread across more providers

Residential spending can grow for two reasons: more placements, or higher prices. The number of payments rose **76%**, while the average payment stayed at about **£22,000**. The number of different providers rose from 70 to 84.

| | 2023/24 | 2024/25 | 2025/26 |
|---|---|---|---|
| Number of payments | 894 | 1,242 | 1,576 |
| Different providers | 70 | 76 | 84 |
| Average payment | £22,012 | £23,132 | £21,420 |
| Top 10 providers' share | 49.7% | 48.0% | 40.5% |

The top 10 providers received about the same amount in 2024/25 and 2025/26 (£13.8M and £13.7M), so **all of the growth in 2025/26 went to providers outside the top 10**. This suggests Bristol was buying places from a growing number of smaller providers, wherever places could be found.

A payment is not the same as a child: one invoice may cover several weeks, or more than one child. A flat average payment also does not prove that weekly fees stayed the same, because invoices could cover shorter periods.

<details>
<summary>Show SQL</summary>

```sql
-- Payments, providers and average payment
select fy_start,
       count(*) as number_of_payments,
       count(distinct vendor_name) as number_distinct_vendors,
       sum(payment_amount) as total_payment,
       round(avg(payment_amount), 2) as avg_payment
from children_placements
where placement_type = 'Residential (out of Bristol)' and month(pay_date) <> 3
group by fy_start
order by fy_start;

-- Top 10 providers' share of residential spending
with yearly_total as (
    select vendor_name, fy_start,
           sum(payment_amount) as vendor_total,
           row_number() over (partition by fy_start order by sum(payment_amount) desc) as vendor_rank
    from children_placements
    where placement_type = 'Residential (out of Bristol)' and month(pay_date) <> 3
    group by fy_start, vendor_name
)
select fy_start,
       sum(vendor_total) as residential_total,
       sum(case when vendor_rank <= 10 then vendor_total end) as top10_total,
       sum(case when vendor_rank <= 10 then vendor_total end) * 100.0 / sum(vendor_total) as top10_pct
from yearly_total
group by fy_start
order by fy_start;
```

</details>

### 5. For every £1 spent on its own children's homes, Bristol spent about £21 on outside placements

Bristol's identifiable capital spending on its own children's homes rose from £0.26M in 2023/24 to £2.10M in 2024/25 and £1.54M in 2025/26. This shows the council started investing seriously in 2024/25, but the amount is still small compared with the cost of outside residential placements.

| | Own children's homes | Outside residential placements | Outside spending per £1 on own homes |
|---|---|---|---|
| 2023/24 | £0.26M | £19.68M | £76 |
| 2024/25 | £2.10M | £28.73M | £14 |
| 2025/26 | £1.54M | £33.76M | £22 |
| **3 years** | **£3.90M** | **£82.17M** | **£21** |

Building costs come in lumps (for example, a property purchase in 2024/25), so the three-year total gives the fairest comparison. Own-homes spending covers five capital and delivery cost centres. A small fostering capacity grant (£78,527 in 2025/26) was left out, as it funds foster carers' homes rather than children's homes. Including it would not change the result.

<details>
<summary>Show SQL</summary>

```sql
with own_homes as (
    select fy_start, sum(payment_amount) as own_home_total
    from payments_report
    where cost_centre in ('Capital - Children''s Residential Programme',
                          'Capital - Provision of Children Homes (Goram, Lockleaze)',
                          'Capital - Children’s Homes - DfE Grant funded project',
                          'Children’s Homes Strategic Delivery Partner',
                          'Capital - Looked After Children Property works')
      and month(pay_date) <> 3
    group by fy_start
),
outside as (
    select fy_start, sum(payment_amount) as outside_total
    from children_placements
    where placement_type = 'Residential (out of Bristol)' and month(pay_date) <> 3
    group by fy_start
)
select o.fy_start,
       oh.own_home_total,
       o.outside_total,
       o.outside_total * 1.0 / oh.own_home_total as outside_per_1_own_home
from own_homes as oh
join outside as o on oh.fy_start = o.fy_start
order by o.fy_start;
```

</details>

**What this means:** a home is a one-off investment that keeps providing places for years, while outside placements are paid every month. The running costs of the council's own homes (mostly staff on payroll) are not in this data, so the full cost comparison is not possible here.

## Limitations

- **Payments are not children.** The data shows money paid, not how many children were placed or for how long. Child numbers would show the team's impact more directly.
- **Timing.** Payments are often made weeks after the care is provided, and the team had only been running for about 10 months of this data.
- **Missing month.** March 2025 was not published, so March is excluded from every year.
- **Not everything is published.** Only payments over £500 are included. Payments to the council's own foster carers and families, and staff paid through payroll, do not appear.
- **Classification.** Placement types were assigned from the council's descriptions, which are not always clear. A few small rows were judgement calls.
- **Cause.** The data shows *when* spending changed, but cannot prove *why*.

## Conclusions

1. **Residential placements outside Bristol are the main cost pressure.** They grew 71% in two years and now take 59% of placement spending.
2. **The growth came from more placements, not bigger invoices,** and was spread across a growing number of smaller providers.
3. **Not every apparent change is real.** Most of the 40% fall in supported accommodation was the same providers being recorded under a new category.
4. **There are early signs of change after May 2025.** Residential spending stopped climbing. This is consistent with the council's plans, but it is too early to confirm.
5. **Investment in the council's own homes has started, but is small** compared with outside placement costs (about £1 for every £21).

## Recommendations

- **Publish child numbers alongside spending,** such as children placed out of area and children brought home each quarter, so the impact can be measured directly.
- **Review how residential places are bought.** Spending is spreading across more providers. Buying in bulk from fewer providers, or adding more local places, may give the council better prices and more control.
- **Next step for this analysis:** add the April–October 2026 payment data to see whether the trend continues.

## Project files

| File | What it does |
|---|---|
| `01_load_data.ipynb` | Loads and combines the 35 monthly files; reconciles to published totals |
| `02_clean_data.ipynb` | Cleans text, fixes encoding, standardises names, creates expense categories |
| `03_vendor_matching.ipynb` | Matches vendor name variants for the largest vendors |
| `01_tables_and_views.sql` | Builds the database tables and the `payments_report` view |
| `01b_reload_cost_centres.sql` | Reloads cost centres after the encoding fix |
| `05_children_placements.sql` | Children's placement view and all queries in this report |
| `payments_clean.zip` | Cleaned payments used for all the analysis |
| `reference/expense_category_map.csv` | Maps each expense account to a broader spending category |
| `reference/vendor_alias.csv` | Standard names for vendors with spelling or trading-name variants |
| `reference/top_vendors.csv` | The 324 largest vendors (about 80% of spending), checked for name variants |
| `reference/vendor_match_reviewed.csv` | Vendor name matches reviewed by hand |

To re-run the notebooks, place the unzipped CSV in data/clean/ and the reference files in data/reference/.
