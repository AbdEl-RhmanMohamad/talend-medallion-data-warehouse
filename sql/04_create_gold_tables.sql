-- Example DDL derived from the Gold job output schemas.
USE medallion_dw_demo;
GO
CREATE TABLE gold.daily_sales_summary (
    order_date          DATE   NOT NULL,
    total_revenue_egp   FLOAT  NOT NULL,
    total_orders        INT    NOT NULL,
    avg_order_value_egp FLOAT  NOT NULL
);
GO
CREATE TABLE gold.monthly_sales_summary (
    year_month        NVARCHAR(7)  NOT NULL,
    total_revenue_egp FLOAT        NOT NULL,
    total_orders      INT          NOT NULL,
    top_product       NVARCHAR(50) NOT NULL,
    top_city          NVARCHAR(20) NOT NULL
);
GO
CREATE TABLE gold.top_10_customers (
    [rank]            INT           NOT NULL,
    customer_id       NVARCHAR(5)   NOT NULL,
    customer_name     NVARCHAR(101) NOT NULL,
    total_revenue_egp FLOAT         NOT NULL
);
GO
