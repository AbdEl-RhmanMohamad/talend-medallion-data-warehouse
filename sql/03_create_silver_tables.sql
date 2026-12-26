-- Example DDL derived from the Silver job output schemas.
USE medallion_dw_demo;
GO
CREATE TABLE silver.transactions (
    order_id     NVARCHAR(11)  NOT NULL,
    order_date   DATE          NOT NULL,
    customer_id  NVARCHAR(20)  NOT NULL,
    city         NVARCHAR(20)  NOT NULL,
    product      NVARCHAR(50)  NOT NULL,
    quantity     INT           NOT NULL,
    unit_price   FLOAT         NOT NULL,
    currency     NVARCHAR(10)  NOT NULL,
    payment_type NVARCHAR(10)  NOT NULL
);
GO
CREATE TABLE silver.customers (
    customer_id      NVARCHAR(50) NOT NULL,
    firstname        NVARCHAR(50) NOT NULL,
    lastname         NVARCHAR(50) NOT NULL,
    customer_segment NVARCHAR(50) NOT NULL,
    region           NVARCHAR(50) NOT NULL,
    customer_sk      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    valid_from       DATE         NULL,
    valid_to         DATE         NULL,
    is_current       BIT          NULL
);
GO
CREATE TABLE silver.currency_rates (
    [date]        DATE         NOT NULL,
    from_currency NVARCHAR(3)  NOT NULL,
    to_currency   NVARCHAR(3)  NOT NULL,
    rate          FLOAT        NULL
);
GO
CREATE TABLE silver.data_quality_log (
    order_id     NVARCHAR(11)  NOT NULL,
    order_date   DATE          NOT NULL,
    customer_id  NVARCHAR(20)  NOT NULL,
    city         NVARCHAR(20)  NOT NULL,
    product      NVARCHAR(50)  NOT NULL,
    quantity     INT           NOT NULL,
    unit_price   FLOAT         NOT NULL,
    currency     NVARCHAR(10)  NOT NULL,
    payment_type NVARCHAR(10)  NOT NULL
);
GO
