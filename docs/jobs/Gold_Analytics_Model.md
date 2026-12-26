# Gold_Analytics_Model

Builds EGP analytics aggregates from the Silver layer.

![Gold_Analytics_Model canvas](images/Gold_Analytics_Model.png)

## Inputs

`silver.transactions`, `silver.customers`, `silver.currency_rates`.

## Outputs

`gold.daily_sales_summary`, `gold.monthly_sales_summary`, `gold.top_10_customers`.

## Main components

`tMSSqlInput` (SQL CTEs), `tMSSqlOutput`, `tMSSqlConnection`, `tMSSqlClose`.

## Logic

Each aggregate is a SQL CTE that converts amounts to EGP using forward-filled exchange rates (EGP = 1.0): daily revenue/orders/average order value, monthly revenue with top product and city, and the top 10 customers by revenue.

## Custom SQL

Extracted under [sql/custom-sql/](../../sql/custom-sql/README.md):

- [`tDBInput_1` — daily sales summary](../../sql/custom-sql/gold_tdbinput_1_daily_sales_summary.sql)
- [`tDBInput_2` — monthly sales summary](../../sql/custom-sql/gold_tdbinput_2_monthly_sales_summary.sql)
- [`tDBInput_3` — top 10 customers](../../sql/custom-sql/gold_tdbinput_3_top_10_customers.sql)

## Configuration

Connection and path settings come from the `MedallionDW` context group (`db_host`, `db_port`, `db_name`, `db_user`, `db_password`, `data_dir`). Values in this repository are placeholders.
