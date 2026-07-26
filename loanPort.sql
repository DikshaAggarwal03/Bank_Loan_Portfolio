create database bank_loan_portfolio;
use bank_loan_portfolio;
create table branches (
branch_id   INT primary key,
branch_name        varchar(100),
city               varchar(50),
state              varchar(50),
region             varchar(20),
branch_manager     varchar(100),
branch_opened_year  Int
);
describe branches;

create table customers (
customer_id     int primary key,
customer_name   varchar(100),
gender          varchar(10),
age             int,
city            varchar(50),
state           varchar(50),
occupation      varchar(30),
annual_income   bigint,
cibil_score      int,
existing_customer varchar(5),
customer_since    date
);

create table loans (
loan_id                     int Primary Key,
customer_id                 int,
branch_id                   int,
loan_purpose                varchar(30),
loan_amount                 bigint,
interest_rate              decimal(5,2),
tenure_months              int,
emi_amount                 bigint,
application_date            date,
application_status         varchar(15),
disbursement_date          date NULL,
loan_status                varchar(15) NULL,
collateral_type            varchar(15),
disbursement_channel       varchar(20),
total_amount_paid         decimal(12,2) NULL,
outstanding_amount       decimal(12,2) NULL,
dpd_days                 int NULL,
risk_category            Varchar(10) NULL,
Foreign Key(customer_id) References customers(customer_id),
Foreign Key(branch_id) References branches(branch_id)
);

select count(*) from branches;
select count(*) from customers;
select count(*) from loans;

truncate table loans;
set global local_infile =1;