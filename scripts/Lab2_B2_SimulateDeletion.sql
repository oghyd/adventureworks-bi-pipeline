USE sample_dw;

-- Pick 3 customers to "delete" from source (for demonstration)
DELETE FROM stg.CustomerInformation 
WHERE CustomerAlternateKey IN ('AW00011010', 'AW00011011', 'AW00011012');

-- Verify those 3 are gone from staging
SELECT CustomerAlternateKey FROM stg.CustomerInformation 
WHERE CustomerAlternateKey IN ('AW00011010', 'AW00011011', 'AW00011012');
-- Expected: empty result

-- Check current state in dim (before running package)
SELECT CustomerKey, FullName, ValidTo, CurrentFlag
FROM dbo.Customers
WHERE CustomerKey IN ('AW00011010', 'AW00011011', 'AW00011012');
-- Expected: ValidTo=NULL, CurrentFlag=1 (still active)