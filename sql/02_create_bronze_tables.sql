-- Example DDL derived from the Bronze job output schemas.
USE medallion_dw_demo;
GO
CREATE TABLE bronze.transactions (
    order_id     NVARCHAR(11)  NOT NULL PRIMARY KEY,
    order_date   DATE          NOT NULL,
    customer_id  NVARCHAR(20)  NOT NULL,
    city         NVARCHAR(20)  NOT NULL,
    product      NVARCHAR(50)  NOT NULL,
    quantity     INT           NOT NULL,
    unit_price   FLOAT         NOT NULL,
    currency     NVARCHAR(20)  NOT NULL,
    payment_type NVARCHAR(20)  NOT NULL
);
GO
CREATE TABLE bronze.customers (
    customer_id      NVARCHAR(50) NOT NULL,
    firstname        NVARCHAR(50) NOT NULL,
    lastname         NVARCHAR(50) NOT NULL,
    customer_segment NVARCHAR(50) NOT NULL,
    region           NVARCHAR(50) NOT NULL
);
GO
CREATE TABLE bronze.currency_rates (
    [date]        DATE         NOT NULL,
    from_currency NVARCHAR(3)  NOT NULL,
    to_currency   NVARCHAR(3)  NOT NULL,
    rate          FLOAT        NULL
);
GO
