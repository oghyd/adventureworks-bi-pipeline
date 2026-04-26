USE sample_dw;

-- The 3 deleted customers should now be flagged as inactive
SELECT CustomerKey, FullName, ValidTo, CurrentFlag
FROM dbo.Customers
WHERE CustomerKey IN ('AW00011010', 'AW00011011', 'AW00011012');
-- Expected: 
--   ValidTo = today
--   CurrentFlag = 0

-- Active count should drop
SELECT COUNT(*) AS ActiveCount FROM dbo.Customers WHERE CurrentFlag = 1;
-- Expected: down by 3 from before