WITH CTE_STS (ext_status_message)
AS
(
SELECT 'Success' UNION ALL
SELECT '3' UNION ALL
SELECT 'Transaction Failed {REPALCE}' UNION ALL
SELECT 'Invalid Transaction Amount' UNION ALL
SELECT 'Duplicate Transaction, Try after 15 minutes' UNION ALL
SELECT 'Failed' UNION ALL
SELECT 'Refunded' UNION ALL
SELECT 'In Process' UNION ALL
SELECT 'Service Not Available' UNION ALL
SELECT 'Unknown Error- Please Try Again Later' UNION ALL
SELECT 'Request is failed!' UNION ALL
SELECT 'Invalid Transaction Ref No' UNION ALL
SELECT 'Service Not Found' UNION ALL
SELECT 'Invalid Customer No, It should be start with 0' UNION ALL
SELECT 'Invalid Transaction Amount (Min 200.00 and Max 25000.00 amount allowed)' UNION ALL
SELECT 'Invalid length of Customer No (Min 10 and Max 11 characters allowed)' UNION ALL
SELECT 'Invalid Transaction Amount (Min 50.00 and Max 10000.00 amount allowed)' UNION ALL
SELECT 'Invalid API Key' UNION ALL
SELECT 'Invalid length of Customer No (Min 10 and Max 11 characters allowed)' UNION ALL
SELECT 'Hold: Result Not Found' UNION ALL
SELECT 'Pending' UNION ALL
SELECT 'RECHARGE FAILED' UNION ALL
SELECT 'FAIL' UNION ALL
SELECT 'Insufficient Balance' UNION ALL
SELECT 'PENDING' UNION ALL
SELECT 'Invalid Request Type (RECHH)' UNION ALL
SELECT 'PENDING' UNION ALL
SELECT 'Unable to connect to the remote server' UNION ALL
SELECT 'Your request could not be served by the system. Please try again!' UNION ALL
SELECT 'Success' UNION ALL
SELECT 'Pending' UNION ALL
SELECT 'FAILURE' UNION ALL
SELECT 'Failure' UNION ALL
SELECT 'Request is successfull!' UNION ALL
SELECT 'Request is processing!' UNION ALL
SELECT 'Request is failed!' UNION ALL
SELECT 'Service Down.' UNION ALL
SELECT 'Invalid Amount! Amount must be between 10 and 25000' UNION ALL
SELECT 'Invalid Operator!' UNION ALL
SELECT 'Invalid Mobile Number!' UNION ALL
SELECT 'Request is failed! - Error, Contact Administrator.' UNION ALL
SELECT 'Request is failed!-Duplicate Request!' UNION ALL
SELECT 'Request is failed!-Min Length of Vehicle Number can be =7' UNION ALL
SELECT 'Request failed' UNION ALL
SELECT 'Request is successfull!' UNION ALL
SELECT 'FAILURE' UNION ALL
SELECT 'Failure' UNION ALL
SELECT 'FAILURE' UNION ALL
SELECT 'FAILURE' UNION ALL
SELECT 'FAILURE' UNION ALL
SELECT 'Pending' UNION ALL
SELECT 'System is under Day End Process, Please try after sometime' UNION ALL
SELECT 'System is under Maintenance, Please try after sometime' UNION ALL
SELECT 'Product/Brand not available' UNION ALL
SELECT 'Quantity must be numeric' UNION ALL
SELECT 'Wrong Credentials' UNION ALL
SELECT 'SUCCESS' UNION ALL
SELECT 'External order id and previous requested data not matched' UNION ALL
SELECT 'Failed' UNION ALL
SELECT 'Vouchers are no more available for blast, contact administrator for details' UNION ALL
SELECT 'Process successfully completed' UNION ALL
SELECT 'No data available regarding given send voucher external order id' UNION ALL
SELECT 'External Order ID ([1]) not exists' UNION ALL
SELECT 'A valid GUID is required for buyer' UNION ALL
SELECT 'Product GUID is mandatory' UNION ALL
SELECT 'A valid GUID is required for product' UNION ALL
SELECT 'External OrderID is missing' UNION ALL
SELECT 'Unauthorized access' UNION ALL
SELECT 'Inactive Client “Name of Client"' UNION ALL
SELECT 'Inactive Product "Name of product"' UNION ALL
SELECT 'Order is in process, check after 2 minute' UNION ALL
SELECT 'IP not whitelisted' UNION ALL
SELECT 'Please enter valid BrandProductCode' UNION ALL
SELECT 'Please enter valid Denomination' UNION ALL
SELECT 'Multiple products found, Please contact to administration' UNION ALL
SELECT 'Error in decrypt data' UNION ALL
SELECT 'Invalid token' UNION ALL
SELECT 'Error encountered while processing your request. Please try again later or contact administrator for further details' UNION ALL
SELECT 'Please provide valid JSON' UNION ALL
SELECT 'Unauthorized api access' UNION ALL
SELECT 'Invalid payload' UNION ALL
SELECT '200' UNION ALL
SELECT '422' UNION ALL
SELECT '400' UNION ALL
SELECT '401' UNION ALL
SELECT '404' UNION ALL
SELECT '429' UNION ALL
SELECT '409' UNION ALL
SELECT '500' UNION ALL
SELECT '502' UNION ALL
SELECT '503' UNION ALL
SELECT '504' UNION ALL
SELECT 'Failed to Fetch Pull User Details.' UNION ALL
SELECT 'External amount not match with the Cashfree order amount' UNION ALL
SELECT 'Error reading token from JSON file: Could not find file ''E:\\prod-cazhon-cron-jobs\\metadata\\token_data.json''.' UNION ALL
SELECT 'Error reading token from JSON file: Failed to retrieve new token.' UNION ALL
SELECT 'Object reference not set to an instance of an object.'
)
SELECT 
	DISTINCT TRIM(ext_status_message) as ext_status_message
	,'SELECT ''Vendor & CazhOn Txn Status Mapping'','''','''',''@rechargetxnstatus_retry'','''+TRIM(ext_status_message)+''',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL'
FROM CTE_STS 
WHERE ISNULL(TRIM(ext_status_message),'') <> '' 
AND TRIM(ext_status_message) NOT IN ( SELECT ext_status_message FROM vw_vendor_cazhon_recharge_txn_status_mapping )