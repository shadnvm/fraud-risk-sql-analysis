/*
Project: Fraud Risk SQL Analysis
File: 01_create_tables.sql

Purpose:
Create the base transactions table used in the fraud risk analysis project.

Notes:
- The dataset is expected to be imported from CSV after table creation.
- Table fields are designed for transaction-level fraud analysis:
  customer, timestamp, amount, fraud label, billing country and shipping country.
*/

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    
    created_at TIMESTAMP NOT NULL,
    
    country TEXT NOT NULL,
    
    email_domain TEXT,
    
    customer_segment TEXT NOT NULL
);

CREATE TABLE devices (

    device_id INTEGER PRIMARY KEY,
    
    device_type TEXT NOT null,

    os TEXT NOT NULL,

    browser TEXT NOT NULL,

    first_seen_at TIMESTAMP NOT NULL

);

CREATE TABLE ip_addresses (

    ip_id INTEGER PRIMARY KEY,

    ip_country TEXT NOT NULL,
    
    isp_type TEXT NOT null,

    ip_city TEXT NOT NULL,

    proxy_vpn_flag BOOLEAN NOT NULL

);

create table transactions (
    transaction_id INTEGER PRIMARY KEY,
    customer_id integer not null,
    transaction_time timestamp not null,
    amount numeric(12, 2) not null,
    is_fraud boolean not null,
    billing_country text,
    shipping_country text
);

-- Basic schema check after import
select
    count(*) as total_rows,
    min(transaction_time) as first_transaction_time,
    max(transaction_time) as last_transaction_time,
    min(amount) as min_amount,
    max(amount) as max_amount
from transactions;

-- Check for missing values in important fields
select
    count(*) as total_rows,
    count(*) filter (where customer_id is null) as missing_customer_id,
    count(*) filter (where transaction_time is null) as missing_transaction_time,
    count(*) filter (where amount is null) as missing_amount,
    count(*) filter (where billing_country is null) as missing_billing_country,
    count(*) filter (where shipping_country is null) as missing_shipping_country
from transactions;