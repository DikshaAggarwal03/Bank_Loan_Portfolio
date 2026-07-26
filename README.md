# Bank_Loan_Portfolio Dashboard

An end-to-end data analytics project simulating a bank's loan portfolio — from relational database design in MySQL through to a two-page interactive Power BI dashboard covering business performance and credit risk.
Project overview

Indian banks continuously track two things across their loan book: how much business is coming in, and how much of it is turning risky. This project simulates that reality with a synthetic three-table relational dataset (branches, customers, loans) and builds a dashboard a credit or operations team could plausibly use — one page for portfolio health, one page dedicated to risk exposure and loan-level drill-down.

Business questions answered:

How many applications are coming in, and what share gets approved?
How much money has actually been disbursed, versus how much was requested?
Which branches are driving the most lending volume?
Which loans are at risk of becoming NPAs (non-performing assets), and how much money is exposed?
Which specific loans need the closest attention right now?
Dataset

Three related tables, ~800 loan records:

branches — branch_id, branch_name, branch_manager, branch_opened_year, city, region, state

customers — customer_id, customer_name, age, gender, annual_income, cibil_score, city, customer_since, existing_customer

loans — loan_id, customer_id, branch_id, application_date, application_status, disbursement_date, disbursement_channel, collateral_type, loan_amount, emi_amount, dpd_days

Loan applications carry three outcomes — Approved, Rejected, Pending — and only approved loans have a disbursement date, which required deliberate null-handling throughout the pipeline.

Tools used
MySQL — schema design, primary/foreign key relationships, LOAD DATA LOCAL INFILE for bulk import, a pre-joined validation view
Power BI Desktop — Power Query (data type correction, null handling), star-schema data modeling, DAX, custom visual formatting
DAX — 18 measures and calculated columns covering business KPIs, currency formatting (Lakh/Crore convention), and risk bucketing
Data modeling

Built as a star schema rather than a single flat table:

branches (1) → loans (*)
customers (1) → loans (*)
DateTable (1) → loans (*) via application_date

A dedicated date dimension table was added (CALENDAR()-based) with Year, Month Name, Quarter, and Year-Month columns, sorted using a numeric YearMonthNum helper column (Year * 100 + Month Number) so the time axis reads in true chronological order rather than alphabetical.

Key DAX
dax
-- Core business measures
Total Applications = COUNTROWS(loans)
Approval Rate = DIVIDE([Approved Loans], [Total Applications])
Total Disbursed Amount = CALCULATE(SUM(loans[loan_amount]), loans[application_status] = "Approved")

-- Indian currency convention
Total Disbursed (Cr) =
VAR CrVal = DIVIDE([Total Disbursed Amount], 10000000)
RETURN "₹ " & FORMAT(CrVal, "#,##0.00") & " Cr"

-- Risk classification (RBI's 90-day NPA threshold)
DPD Bucket =
SWITCH(
    TRUE(),
    loans[dpd_days] = 0, "Current",
    loans[dpd_days] <= 30, "1-30 Days",
    loans[dpd_days] <= 60, "31-60 Days",
    loans[dpd_days] <= 90, "61-90 Days",
    "90+ Days (NPA Risk)"
)

NPA Amount at Risk = CALCULATE(SUM(loans[loan_amount]), loans[dpd_days] > 90)

The DPD (Days Past Due) bucketing uses 90 days as the cutoff because that's the Reserve Bank of India's formal threshold for classifying a loan as a Non-Performing Asset — a real regulatory reference point rather than an arbitrary cutoff.

Dashboard pages

Overview — Five headline KPI cards (Total Applications, Approval Rate, Total Disbursed Amount, Average DPD, Loans at Risk), a combo chart tracking application volume against approval rate over time, a branch-wise disbursement comparison, and an application-status donut.

Risk & Detail — Reframes the same data through a risk lens: NPA exposure amount, a DPD-bucket distribution chart color-graded from healthy (teal) to high-risk (red), a branch-wise NPA exposure comparison, and a loan-level detail table with conditional formatting that flags overdue loans in red/amber, sorted to surface the riskiest loans first.

Both pages share a consistent visual language — a charcoal and copper color scheme, with KPI accent colors reused consistently across every chart (e.g. the same red used for "Loans at Risk" also colors the NPA branch chart and the danger bucket), plus in-report page navigation buttons.

Key insights
70% approval rate (559 approved / 203 rejected / 38 pending) across 800 applications
₹118.67 Cr total disbursed against approved loans
Only 13 loans (1.6%) have crossed the 90-day NPA threshold, with ₹2.97 Cr in exposure — indicating a healthy, well-performing portfolio overall
Average DPD across the entire book sits at 9.85 days, well under the risk threshold
Disbursement volume is concentrated in a handful of branches, visible directly from the branch comparison chart — useful for spotting where lending activity (and risk exposure) is centered
Skills demonstrated

Relational schema design · SQL data import & validation · star-schema data modeling · DAX (aggregations, time intelligence groundwork, conditional formatting logic) · dashboard UX design (color systems, layout grids, semantic color coding) · domain-specific risk framing (NPA classification per RBI convention)
