/*
Project: Fraud Risk SQL Analysis
File: 05_rapid_transactions.sql

Purpose:
Detect customers with rapid consecutive transactions.

Business logic:
- Multiple transactions within a short time window may indicate automated behavior,
  repeated payment attempts, account takeover activity, or other suspicious velocity patterns.
- LAG() is used to compare each transaction with the previous transaction by the same customer.
*/

-- Calculate time since previous transaction for each customer
with ranked_transactions as (
    select
        customer_id,
        transaction_time,
        amount,
        is_fraud,
        lag(transaction_time) over (
            partition by customer_id
            order by transaction_time
        ) as prev_transaction_time
    from transactions
)
select
    customer_id,
    transaction_time,
    prev_transaction_time,
    transaction_time - prev_transaction_time as time_since_last_transaction,
    amount,
    is_fraud
from ranked_transactions
where prev_transaction_time is not null
order by customer_id, transaction_time;

-- Flag rapid repeat transactions under 10 minutes
with ranked_transactions as (
    select
        customer_id,
        transaction_time,
        amount,
        is_fraud,
        lag(transaction_time) over (
            partition by customer_id
            order by transaction_time
        ) as prev_transaction_time
    from transactions
)
select
    customer_id,
    transaction_time,
    prev_transaction_time,
    transaction_time - prev_transaction_time as time_since_last_transaction,
    amount,
    is_fraud
from ranked_transactions
where transaction_time - prev_transaction_time < interval '10 minutes'
order by customer_id, transaction_time;

-- Customer-level summary of rapid transaction behavior
with ranked_transactions as (
    select
        customer_id,
        transaction_time,
        is_fraud,
        lag(transaction_time) over (
            partition by customer_id
            order by transaction_time
        ) as prev_transaction_time
    from transactions
),
rapid_transactions as (
    select
        customer_id,
        transaction_time,
        is_fraud,
        transaction_time - prev_transaction_time as time_since_last_transaction
    from ranked_transactions
    where transaction_time - prev_transaction_time < interval '10 minutes'
)
select
    customer_id,
    count(*) as rapid_transaction_count,
    sum(case when is_fraud then 1 else 0 end) as rapid_fraud_transactions,
    min(time_since_last_transaction) as shortest_time_between_transactions
from rapid_transactions
group by customer_id
order by rapid_transaction_count desc, rapid_fraud_transactions desc;