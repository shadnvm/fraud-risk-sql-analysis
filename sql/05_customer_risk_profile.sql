/*
Project: Fraud Risk SQL Analysis
File: 04_customer_risk_profile.sql

Purpose:
Build customer-level risk profiles using transaction behavior and fraud indicators.

Business questions:
1. Which customers have the highest fraud rate?
2. Which customers have repeated transactions and high average amount?
3. Which customers combine country mismatch and fraud activity?
*/

-- Customer-level transaction and fraud profile
select
    customer_id,
    count(*) as total_transactions,
    avg(amount) as avg_transaction_amount,
    max(amount) as max_transaction_amount,
    sum(amount) as total_amount,
    sum(case when is_fraud then 1 else 0 end) as fraud_transactions,
    100.0 * sum(case when is_fraud then 1 else 0 end) / count(*) as fraud_rate_pct,
    sum(case when billing_country <> shipping_country then 1 else 0 end) as country_mismatch_transactions
from transactions
group by customer_id
having count(*) >= 3
order by fraud_rate_pct desc, total_transactions desc;

-- Customers with high fraud rate and repeated activity
with customer_stats as (
    select
        customer_id,
        count(*) as total_transactions,
        avg(amount) as avg_transaction_amount,
        sum(case when is_fraud then 1 else 0 end) as fraud_transactions,
        100.0 * sum(case when is_fraud then 1 else 0 end) / count(*) as fraud_rate_pct
    from transactions
    group by customer_id
)
select
    customer_id,
    total_transactions,
    avg_transaction_amount,
    fraud_transactions,
    fraud_rate_pct
from customer_stats
where total_transactions >= 5
  and fraud_rate_pct >= 20
order by fraud_rate_pct desc, total_transactions desc;

-- Customers with both fraud transactions and billing/shipping mismatch
select
    customer_id,
    count(*) as total_transactions,
    sum(case when is_fraud then 1 else 0 end) as fraud_transactions,
    sum(case when billing_country <> shipping_country then 1 else 0 end) as mismatch_transactions,
    100.0 * sum(case when is_fraud then 1 else 0 end) / count(*) as fraud_rate_pct
from transactions
group by customer_id
having sum(case when is_fraud then 1 else 0 end) > 0
   and sum(case when billing_country <> shipping_country then 1 else 0 end) > 0
order by fraud_rate_pct desc, mismatch_transactions desc;