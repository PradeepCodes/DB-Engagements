
--exec sp_help tbllkup

--exec sp_helptext 'vw_vendor_cazhon_recharge_txn_status_mapping'

--EXEC sp_tables 'vw%mapp%'


/*
	--check this everytime and ensure there are no records for the below queries
	SELECT DISTINCT ext_api_call_status_message FROM dbo.vw_tblrechargetransaction WHERE ext_api_call_status_message NOT IN ( SELECT ext_status_message FROM dbo.vw_vendor_cazhon_recharge_txn_status_mapping )
	SELECT DISTINCT ext_status_message FROM dbo.vw_tbldthrechargetransaction WHERE ext_status_message NOT IN ( SELECT ext_status_message FROM dbo.vw_vendor_cazhon_recharge_txn_status_mapping )
	SELECT DISTINCT ext_status_message FROM dbo.vw_tblfastagrechargetransaction WHERE ext_status_message NOT IN ( SELECT ext_status_message FROM dbo.vw_vendor_cazhon_recharge_txn_status_mapping )

	SELECT DISTINCT ext_status_message FROM vw_tbluserrechargetransaction
	EXCEPT
	SELECT DISTINCT ext_status_message  FROM dbo.vw_vendor_cazhon_recharge_txn_status_mapping
*/

select * from vw_vendor_cazhon_recharge_txn_status_mapping ORDER BY 5,4,3,2,1
GO

--SELECT 
--	* --UPDATE L SET L.lkup_value2 = '@rechargetxnstatus_failed'
--FROM tbllkup  L
--where convert(date,createddatetime) = convert(date,dbo.udf_get_ist_date())

--SELECT * FROM dbo.tbllkup ORDER BY createddatetime DESC

--INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value1, lkup_value2, lkup_value3, createddatetime, createddatetimeutc)

SELECT
	A.*
FROM (

	SELECT 'Vendor & CazhOn Txn Status Mapping'  AS lkup_column,'Pending' AS lkup_name,'@rechargetxnstatus_initiated' AS lkup_value1,'@rechargetxnstatus_initiated' AS lkup_value2,'Initiated' AS lkup_value3,dbo.udf_get_ist_date() AS createddatetime, GETUTCDATE() AS createddatetimeutc UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Pending','@rechargetxnstatus_inprocess','@rechargetxnstatus_inprocess','In Process',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Success','@rechargetxnstatus_success','@rechargetxnstatus_success','Success',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Pending','@rechargetxnstatus_pendingrequestaccepted','@rechargetxnstatus_pendingrequestaccepted','Pending',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Failed',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Try 15 mins later',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Duplicate Transaction, Try after 15 minutes',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Insufficient Balance',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Only Topup Transaction allowed for IDEA Service',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Only Topup Transaction allowed for VODAFONE Service',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Number',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid OperatorCode',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','IP ADDRESS NOT REGISTER OR MISS MATCH!',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Request Type',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Transaction Details',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Transaction Ref No',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Transaction Id does not exist',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failure','@rechargetxnstatus_retry','Failure',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_operatorfailed','@rechargetxnstatus_retry','Operator Failed',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_systemfailed','@rechargetxnstatus_retry','System Failed',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Pending','@rechargetxnstatus_pendingrequestaccepted','@rechargetxnstatus_pendingrequestaccepted','Pending/Request Accepted',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Pending','@rechargetxnstatus_onhold','@rechargetxnstatus_onhold','On Hold',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Pending','@rechargetxnstatus_refunded','@rechargetxnstatus_refunded','Refunded',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Pending','@rechargetxnstatus_retry','@rechargetxnstatus_retry','Retry',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Duplicate API Reference No',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Transaction Amount',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Service Not Available',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Service Not Found',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','RELIANCE JIO Service Gateway Not Available',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','3',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','FAIL',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Hold: Result Not Found',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Amount! Amount must be between 10 and 25000',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid API Key',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Customer No, It should be start with 0',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid length of Customer No (Min 10 and Max 11 characters allowed)',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Mobile Number!',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Operator!',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Request Type (RECHH)',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Transaction Amount (Min 200.00 and Max 25000.00 amount allowed)',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Transaction Amount (Min 50.00 and Max 10000.00 amount allowed)',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','RECHARGE FAILED',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Recharge failed.',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request is failed!',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Pending','@rechargetxnstatus_pendingrequestaccepted','@rechargetxnstatus_retry','Request is processing!',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Success','@rechargetxnstatus_success','@rechargetxnstatus_success','Request is successfull!',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Service Down.',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Transaction Failed {REPALCE}',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Unable to connect to the remote server',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Unknown Error- Please Try Again Later',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request is failed! - Error, Contact Administrator.',dbo.udf_get_ist_date(), GETUTCDATE()  UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request is failed! - Error. Contact Administrator.',dbo.udf_get_ist_date(), GETUTCDATE()  UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Your request could not be served by the system. Please try again!',dbo.udf_get_ist_date(), GETUTCDATE()  UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request failed',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request is failed!-Duplicate Request!',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request is failed!-Min Length of Vehicle Number can be =7',dbo.udf_get_ist_date(), GETUTCDATE()  UNION ALL


	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request is failed!-Service Down.',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Temporary Service Not Available',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','System is under Maintenance, Please try after sometime',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','System is under Day End Process, Please try after sometime',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Rs. 119 not allowed in RELIANCE JIO Service',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid Reference Mobile No',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','in-valid recharge amount.',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Invalid length of Customer No (Min 10 and Max 10 characters ',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry',' ',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Product/Brand not available',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Quantity must be numeric',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Wrong Credentials',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','External order id and previous requested data not matched',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Vouchers are no more available for blast, contact administrator for details',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Please enter valid Denomination',dbo.udf_get_ist_date(), GETUTCDATE()  UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Success','@rechargetxnstatus_success','@rechargetxnstatus_success','200',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','422',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','400',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','401',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','404',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','429',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','409',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','500',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','502',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','503',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','504',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Error: Service Unavailable (503). Please try again later.',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request Timeout',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_retry','Request Timeout - Retry',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Failed - Manual',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','A valid GUID is required for buyer',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','A valid GUID is required for product',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Error encountered while processing your request. Please try again later or contact administrator for further details',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Error in decrypt data',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','External Order ID ([1]) not exists',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','External OrderID is missing',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Inactive Client “Name of Client"',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Inactive Product "Name of product"',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Invalid payload',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Invalid token',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','IP not whitelisted',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Multiple products found, Please contact to administration',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','No data available regarding given send voucher external order id',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Order is in process, check after 2 minute',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Please enter valid BrandProductCode',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Please provide valid JSON',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Success','@rechargetxnstatus_success','@rechargetxnstatus_success','Process successfully completed',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Product GUID is mandatory',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Unauthorized access',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Unauthorized api access',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Error reading token from JSON file: Could not find file ''E:\\prod-cazhon-cron-jobs\\metadata\\token_data.json''.',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Error reading token from JSON file: Failed to retrieve new token.',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','External amount not match with the Cashfree order amount',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Failed to Fetch Pull User Details.',dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	
	SELECT 'Vendor & CazhOn Txn Status Mapping','Failed','@rechargetxnstatus_failed','@rechargetxnstatus_failed','Object reference not set to an instance of an object.',dbo.udf_get_ist_date(), GETUTCDATE()

) A
LEFT JOIN dbo.tbllkup B
	ON B.lkup_column = A.lkup_column
	AND B.lkup_value3 = A.lkup_value3
WHERE B.lkup_id IS NULL