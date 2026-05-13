/*
Project: Fraud Risk SQL Analysis
File: 03_country_mismatch_analysis.sql

Purpose:
Analyze whether transactions with billing/shipping country mismatch show elevated fraud risk.

Business logic:
- A billing_country != shipping_country mismatch can be a risk signal.
- We compare mismatch transactions against the global fraud rate.
- We also identify customers with repeated mismatches and above-average fraud rate.
*/

-- Compare fraud rate for matched vs mismatched billing/shipping countries
select
    case
        when billing_country = shipping_country then 'country_match'
        else 'country_mismatch'
    end as country_match_status,
    count(*) as total_transactions,
    sum(case when is_fraud then 1 else 0 end) as fraud_transactions,
    100.0 * sum(case when is_fraud then 1 else 0 end) / count(*) as fraud_rate_pct,
    avg(amount) as avg_amount
from transactions
group by
    case
        when billing_country = shipping_country then 'country_match'
        else 'country_mismatch'
    end
order by fraud_rate_pct desc;

-- Customer-level mismatch risk compared with global fraud rate
with global_rate as (
    select
        100.0 * sum(case when is_fraud then 1 else 0 end) / count(*) as avg_fraud_rate_pct
    from transactions
),

customer_mismatch_stats as (
    select
        customer_id,
        count(*) as mismatch_transactions,
        sum(case when is_fraud then 1 else 0 end) as fraud_transactions,
        100.0 * sum(case when is_fraud then 1 else 0 end) / count(*) as fraud_rate_pct,
        avg(amount) as avg_amount
    from transactions
    where billing_country <> shipping_country
    group by customer_id
)

select
    cms.customer_id,
    cms.mismatch_transactions,
    cms.fraud_transactions,
    cms.fraud_rate_pct,
    gr.avg_fraud_rate_pct as global_fraud_rate_pct,
    cms.avg_amount
from customer_mismatch_stats cms
cross join global_rate gr
where cms.mismatch_transactions >= 4
  and cms.fraud_rate_pct > gr.avg_fraud_rate_pct
order by cms.fraud_rate_pct desc, cms.mismatch_transactions desc;