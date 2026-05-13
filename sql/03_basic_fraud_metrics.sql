/*
Project: Fraud Risk SQL Analysis
File: 02_basic_fraud_metrics.sql

Purpose:
Calculate high-level fraud and transaction metrics.

Business questions:
1. What is the overall fraud rate?
2. What is the average transaction amount?
3. Are fraudulent transactions different in value from non-fraudulent transactions?
*/

-- Overall transaction and fraud metrics
select
    count(*) as total_transactions,
    sum(case when is_fraud then 1 else 0 end) as fraud_transactions,
    100.0 * sum(case when is_fraud then 1 else 0 end) / count(*) as fraud_rate_pct,
    avg(amount) as avg_transaction_amount,
    max(amount) as max_transaction_amount,
    min(amount) as min_transaction_amount
from transactions;

-- Fraud metrics split by fraud flag
select
    is_fraud,
    count(*) as transaction_count,
    avg(amount) as avg_amount,
    min(amount) as min_amount,
    max(amount) as max_amount,
    sum(amount) as total_amount
from transactions
group by is_fraud
order by is_fraud desc;

-- Fraud rate by billing country
select
    billing_country,
    count(*) as total_transactions,
    sum(case when is_fraud then 1 else 0 end) as fraud_transactions,
    100.0 * sum(case when is_fraud then 1 else 0 end) / count(*) as fraud_rate_pct,
    avg(amount) as avg_amount
from transactions
group by billing_country
having count(*) >= 10
order by fraud_rate_pct desc, total_transactions desc;