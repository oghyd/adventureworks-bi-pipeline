USE sample_dw;

UPDATE stg.CustomerInformation SET EmailAddress = 'jon24.updated@adventure-works.com' 
WHERE CustomerAlternateKey = 'AW00011000';
UPDATE stg.CustomerInformation SET EnglishCountryRegionName = 'France' 
WHERE CustomerAlternateKey = 'AW00011001';
UPDATE stg.CustomerInformation SET MaritalStatus = 'S' 
WHERE CustomerAlternateKey = 'AW00011002';


-- verify staging now differs from dim
SELECT CustomerAlternateKey, EmailAddress, MaritalStatus, EnglishCountryRegionName
FROM stg.CustomerInformation 
WHERE CustomerAlternateKey IN ('AW00011000', 'AW00011001', 'AW00011002');
-- Expected:
-- AW00011000  jon24.updated@...   M  Australia
-- AW00011001  eugene10@...        S  France    (changed from Australia)
-- AW00011002  ruben35@...         S  Australia (changed from M)