# %%
import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random
from pathlib import Path

# %%
np.random.seed(42)
random.seed(42)

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data" / "raw"
DATA_DIR.mkdir(parents=True, exist_ok=True)

# %%
N_CUSTOMERS = 10000
N_DEVICES = 7500
N_IPS = 5000
N_TRANSACTIONS = 80000

# %%
countries = ["US", "CA", "GB", "DE", "FR", "ES", "NL", "IT"]
email_domains = ["gmail.com", "yahoo.com", "outlook.com", "hotmail.com", "icloud.com", "protonmail.com"]
segments = ["new", "regular", "vip"]

start_date = datetime(2025, 1, 1)
end_date = datetime(2025, 12, 31)

customers = pd.DataFrame({
    "customer_id": range(1, N_CUSTOMERS + 1),
    "created_at": pd.to_datetime(
        np.random.choice(
            pd.date_range(start_date, end_date, freq="h"),
            size=N_CUSTOMERS
        )
    ),
    "country": np.random.choice(countries, size=N_CUSTOMERS, p=[0.55, 0.1, 0.1, 0.07, 0.06, 0.05, 0.04, 0.03]),
    "email_domain": np.random.choice(email_domains, size=N_CUSTOMERS, p=[0.45, 0.18, 0.16, 0.08, 0.1, 0.03]),
    "customer_segment": np.random.choice(segments, size=N_CUSTOMERS, p=[0.45, 0.45, 0.10])
})

# %%
device_types = ["desktop", "mobile", "tablet"]
os_list = ["Windows", "macOS", "iOS", "Android", "Linux"]
browsers = ["Chrome", "Safari", "Firefox", "Edge"]

devices = pd.DataFrame({
    "device_id": range(1, N_DEVICES + 1),
    "device_type": np.random.choice(device_types, size=N_DEVICES, p=[0.55, 0.40, 0.05]),
    "os": np.random.choice(os_list, size=N_DEVICES, p=[0.45, 0.16, 0.16, 0.18, 0.05]),
    "browser": np.random.choice(browsers, size=N_DEVICES, p=[0.62, 0.18, 0.10, 0.10]),
    "first_seen_at": pd.to_datetime(
        np.random.choice(
            pd.date_range(start_date, end_date, freq="h"),
            size=N_DEVICES
        )
    )
})


# %%
cities_by_country = {
    "US": ["New York", "Los Angeles", "Chicago", "Dallas", "Miami", "Seattle"],
    "CA": ["Toronto", "Vancouver", "Montreal"],
    "GB": ["London", "Manchester", "Birmingham"],
    "DE": ["Berlin", "Munich", "Frankfurt"],
    "FR": ["Paris", "Lyon", "Marseille"],
    "ES": ["Madrid", "Barcelona", "Valencia"],
    "NL": ["Amsterdam", "Rotterdam"],
    "IT": ["Rome", "Milan"]
}

isp_types = ["residential", "mobile", "datacenter", "hosting", "unknown"]

ip_countries = np.random.choice(countries, size=N_IPS, p=[0.55, 0.1, 0.1, 0.07, 0.06, 0.05, 0.04, 0.03])

ip_addresses = pd.DataFrame({
    "ip_id": range(1, N_IPS + 1),
    "ip_country": ip_countries,
    "isp_type": np.random.choice(isp_types, size=N_IPS, p=[0.60, 0.18, 0.10, 0.08, 0.04])
})

ip_addresses["ip_city"] = ip_addresses["ip_country"].apply(
    lambda country: random.choice(cities_by_country[country])
)

ip_addresses["proxy_vpn_flag"] = ip_addresses["isp_type"].isin(["datacenter", "hosting", "unknown"])



# %%
merchant_categories = ["electronics", "fashion", "home", "beauty", "gift_cards", "sneakers", "luxury", "groceries"]
payment_methods = ["card", "paypal", "apple_pay", "google_pay"]

transactions = pd.DataFrame({
    "transaction_id": range(1, N_TRANSACTIONS + 1),
    "customer_id": np.random.choice(customers["customer_id"], size=N_TRANSACTIONS),
    "device_id": np.random.choice(devices["device_id"], size=N_TRANSACTIONS),
    "ip_id": np.random.choice(ip_addresses["ip_id"], size=N_TRANSACTIONS),
    "transaction_time": pd.to_datetime(
        np.random.choice(
            pd.date_range(start_date, end_date, freq="min"),
            size=N_TRANSACTIONS
        )
    ),
    "merchant_category": np.random.choice(
        merchant_categories,
        size=N_TRANSACTIONS,
        p=[0.18, 0.18, 0.13, 0.12, 0.10, 0.10, 0.07, 0.12]
    ),
    "payment_method": np.random.choice(
        payment_methods,
        size=N_TRANSACTIONS,
        p=[0.65, 0.18, 0.10, 0.07]
    )
})

# %%
category_amount_params = {
    "electronics": (250, 120),
    "fashion": (90, 45),
    "home": (150, 70),
    "beauty": (60, 30),
    "gift_cards": (100, 50),
    "sneakers": (180, 80),
    "luxury": (600, 300),
    "groceries": (45, 20)
}

def generate_amount(category):
    mean, std = category_amount_params[category]
    amount = np.random.normal(mean, std)
    return round(max(amount, 5), 2)

transactions["amount"] = transactions["merchant_category"].apply(generate_amount)
transactions["currency"] = "USD"

# %%
transactions = transactions.merge(
    customers[["customer_id", "created_at", "country"]],
    on="customer_id",
    how="left"
).rename(columns={
    "created_at": "customer_created_at",
    "country": "customer_country"
})

transactions = transactions.merge(
    ip_addresses[["ip_id", "ip_country", "proxy_vpn_flag"]],
    on="ip_id",
    how="left"
)


# %%
transactions["billing_country"] = transactions["customer_country"]

def generate_shipping_country(row):
    if np.random.random() < 0.88:
        return row["billing_country"]
    return np.random.choice(countries)

transactions["shipping_country"] = transactions.apply(generate_shipping_country, axis=1)

# %%
transactions["account_age_days"] = (
    transactions["transaction_time"] - transactions["customer_created_at"]
).dt.days

transactions["account_age_days"] = transactions["account_age_days"].clip(lower=0)

# %%
base_failed_attempts = np.random.poisson(lam=0.4, size=N_TRANSACTIONS)

transactions["failed_attempts_24h"] = base_failed_attempts

# %%
transactions["geo_mismatch"] = (
    (transactions["billing_country"] != transactions["shipping_country"]) |
    (transactions["billing_country"] != transactions["ip_country"])
)

transactions["new_account"] = transactions["account_age_days"] <= 14
transactions["high_amount"] = transactions["amount"] >= 300
transactions["high_risk_category"] = transactions["merchant_category"].isin(
    ["electronics", "gift_cards", "sneakers", "luxury"]
)

# %%
fraud_prob = np.full(N_TRANSACTIONS, 0.008)

fraud_prob += transactions["new_account"] * 0.025
fraud_prob += transactions["high_amount"] * 0.015
fraud_prob += transactions["proxy_vpn_flag"] * 0.020
fraud_prob += transactions["geo_mismatch"] * 0.018
fraud_prob += transactions["high_risk_category"] * 0.012
fraud_prob += (transactions["failed_attempts_24h"] >= 3) * 0.020

combo_risk = (
    transactions["new_account"] &
    transactions["high_amount"] &
    transactions["proxy_vpn_flag"]
)

fraud_prob += combo_risk * 0.080

fraud_prob = np.clip(fraud_prob, 0, 0.45)

transactions["is_fraud"] = np.random.binomial(1, fraud_prob)
transactions["is_fraud"] = transactions["is_fraud"].astype(bool)

# %%
def assign_status(row):
    if row["is_fraud"] == 1:
        return np.random.choice(["approved", "declined", "manual_review"], p=[0.45, 0.35, 0.20])
    
    if row["proxy_vpn_flag"] and row["high_amount"]:
        return np.random.choice(["approved", "declined", "manual_review"], p=[0.70, 0.15, 0.15])
    
    return np.random.choice(["approved", "declined", "manual_review"], p=[0.90, 0.07, 0.03])

transactions["status"] = transactions.apply(assign_status, axis=1)

# %%
approved_fraud = transactions[
    (transactions["is_fraud"] == 1) &
    (transactions["status"] == "approved")
].copy()

chargeback_sample = approved_fraud.sample(
    frac=0.65,
    random_state=42
)

chargeback_reasons = [
    "fraudulent_transaction",
    "unauthorized_purchase",
    "item_not_received",
    "account_takeover"
]

chargebacks = pd.DataFrame({
    "chargeback_id": range(1, len(chargeback_sample) + 1),
    "transaction_id": chargeback_sample["transaction_id"].values,
    "chargeback_date": chargeback_sample["transaction_time"] + pd.to_timedelta(
        np.random.randint(7, 45, size=len(chargeback_sample)),
        unit="D"
    ),
    "chargeback_reason": np.random.choice(
        chargeback_reasons,
        size=len(chargeback_sample),
        p=[0.45, 0.30, 0.15, 0.10]
    ),
    "loss_amount": chargeback_sample["amount"].values
})

# %%
transactions_final = transactions[[
    "transaction_id",
    "customer_id",
    "device_id",
    "ip_id",
    "transaction_time",
    "amount",
    "currency",
    "merchant_category",
    "payment_method",
    "billing_country",
    "shipping_country",
    "status",
    "failed_attempts_24h",
    "is_fraud"
]].copy()

# %%
customers.to_csv(DATA_DIR / "customers.csv", index=False)
devices.to_csv(DATA_DIR / "devices.csv", index=False)
ip_addresses.to_csv(DATA_DIR / "ip_addresses.csv", index=False)
transactions_final.to_csv(DATA_DIR / "transactions.csv", index=False)
chargebacks.to_csv(DATA_DIR / "chargebacks.csv", index=False)
