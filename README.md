# Fraud Risk Analysis Project

SQL-based fraud analysis project built with PostgreSQL and DBeaver using synthetic transactional and customer-related datasets.

The project focuses on identifying suspicious transaction behavior, elevated customer fraud risk, billing/shipping inconsistencies, proxy/VPN usage patterns and rapid transaction velocity signals.

---

## Project Structure

```text
fraud_risk_project/
fraud_risk_project/
├── README.md
├── data/
│   └── raw/
│       ├── customers.csv
│       ├── devices.csv
│       ├── ip_addresses.csv
│       ├── transactions.csv
│       └── chargebacks.csv
├── python/
│   └── generate_synthetic_data.py
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_load_data.sql
│   ├── 03_basic_fraud_metrics.sql
│   ├── 04_country_mismatch_analysis.sql
│   ├── 05_customer_risk_profile.sql
│   └── 06_rapid_transactions.sql
└── outputs/

---

## Dataset Overview

The synthetic dataset contains:

- Customers
- Devices
- IP address intelligence
- Transactions
- Chargebacks

The generated fraud labels are influenced by multiple risk factors such as:

- Billing/shipping country mismatch
- Proxy/VPN usage
- High transaction amount
- High-risk merchant categories
- New account activity
- Multiple failed payment attempts

---

## Technologies Used

- PostgreSQL
- SQL
- DBeaver
- Python
- Pandas
- NumPy

---

## Project Workflow

1. Generate synthetic datasets using Python
2. Export datasets as CSV files
3. Create PostgreSQL tables
4. Load CSV data into PostgreSQL using COPY
5. Perform fraud-focused SQL analysis

---

## Example Analysis Tasks

- Fraud rate analysis
- Customer risk profiling
- Country mismatch analysis
- Rapid transaction detection
- Transaction velocity analysis
- Proxy/VPN fraud pattern analysis

---

## Notes

The SQL scripts are organized sequentially by analysis stage.

The COPY paths inside `02_load_data.sql` should be updated based on the local machine environment before importing CSV files.