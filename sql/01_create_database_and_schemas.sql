-- Example DDL derived from the Talend job schemas in this repository.
-- Adjust types and sizes to your environment if needed.
CREATE DATABASE medallion_dw_demo;
GO
USE medallion_dw_demo;
GO
CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO
