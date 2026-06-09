
/* Job Status Check */

select * from vw_tbljobprocesshdr

--select * from tbljobprocessdtl  WHERE process_id = 4
--select * from tbljobprocessdtl where job_nm = 'dbo.sp_update_user_referral_amount_job'

--select * from tbljobeventdtl where  job_process_id =  8 order by 1 desc

--select logged_by_process_nm, max(Createddatetime) from vw_tblusertransaction group by logged_by_procesS_nm order by 2 desc

--------------------------
--SELECT * FROM dbo.tblglobalpostback ORDER BY createddate desc

--SELECT * FROM vw_tblshoppingtrip WHERE shoppingtripstatus = 'Approved' and cashback_amt = 0 ORDER BY createddatetime desc

/* Transactions - Cashback - Discrepancies */

--Global Post Back vs Shoppingtrip Cashback--this ignores the txns updated by ADMIN
EXEC dbo.sp_get_globalpostback_shoppingtrip_cashback_mismatch --'4057551025',1 --- 4 records - 22/03/2023

--TblShoppingTrip vs TblUser Cashback
SELECT * FROM dbo.vw_tblshoppingtrip_tblusertransaction_summary_discrepancies

--TblUserTransaction vs TblUser Cashback
SELECT 'Txn vs TblUser Dis',* FROM dbo.vw_tbluser_tblusertransaction_summary_discrepancies--22
--WHERE phone_number = '9789246038'
	
--SELECT * FROM vw_user_transaction_summary WHERE user_email_id = 'boysoy54@gmail.com'

--SELECT * FROM tbluser WHERE lifetime_cash_back_amt < 0 OR available_withdrawl_cash_amt < 0

--------------------------


/* no: of shopping trip txn from tblusertxn table should match with approved txn in tblshoppingtrip table */

SELECt
	ISNULL(TXN.dt, SHP.dt) as dt
	,txn.cnt as txn_cnt
	,shp.cnt as shp_cnt
FROM
(
	SELECT
		CONVERT(DATE,isnull(updateddatetime, createddatetime)) as dt, COUNT(1) as cnt
	FROM vw_tblusertransaction
	WHERE comment_desc = 'Shopping Trip'
	and transaction_amt <> 0
	GROUP BY CONVERT(DATE,isnull(updateddatetime, createddatetime))
)TXN
FULL OUTER JOIN
(
	SELECT
		CONVERT(DATE,isnull(updateddatetime, createddatetime)) as dt, COUNT(1) as cnt
	FROM vw_tblshoppingtrip
	WHERE shoppingtripstatus = 'Approved'
	and cashback_amt <> 0
	GROUP BY CONVERT(DATE,isnull(updateddatetime, createddatetime))
)SHP
ON SHP.dt = TXN.dt
WHERE ISNULL(txn.cnt,0) <> ISNULL(SHP.cnt,0)
ORDER BY 1 DESC

/*
	select * from vw_tblusertransaction where comment_desc = 'shopping trip' and CONVERT(DATE,isnull(updateddatetime, createddatetime)) = '2022-07-12'  order by transaction_reference_id desc

	select * from vw_tblshoppingtrip where shoppingtripstatus = 'Approved' and CONVERT(DATE,isnull(updateddatetime, createddatetime)) = '2022-07-12' order by shoppingtrip_id desc

	select * from vw_tblusertransaction where transaction_reference_id = '113565'

	select * from vw_tblshoppingtrip  where shoppingtrip_id = 113565
*/

/*
	update t set transaction_reference_id = '109412', transaction_amt = '29.53', created_by = 'MANUAL', createddatetime = '2022-05-02 16:26:35.720', createddatetimeutc = '2022-05-02 16:26:35.720'
	from vw_tblusertransaction t
	where transaction_reference_id = '113565'
*/

/*
	select * from vw_tblusertransaction 
	--where user_email_id = 'dummy@cazhon.com' 
	order by transaction_id desc

	select * from vw_tblshoppingtrip where user_email_id = 'dummy@cazhon.com' and shoppingtripstatus = 'Approved' order by shoppingtrip_id desc
*/

---------------

/* incorrect referral amount in dbo.tbluser */
SELECT
	USR.user_guid, USR.user_email_id, USR.phone_number, USR.referral_amt as referral_amt_tbluser, ISNULL(A.total_referral_amt,0) as total_referral_amt 
FROM dbo.tbluser USR
OUTER APPLY 
(
	SELECT SUM(referral_amt) as total_referral_amt FROM dbo.tbluserreferral REF (NOLOCK) WHERE REF.referred_by_user_guid = USR.user_guid
)A
WHERE ISNULL(USR.referral_amt,0) <> ISNULL(A.total_referral_amt,0)

---------------

/*
	select * from vw_tblusertransaction 
	--WHERE transaction_amt = '19.92'
	order by transaction_id desc
	
	SELECT 
		*--update s set is_sent = 0 
	FROM vw_tblsmssent  s
	--WHERE smssent_id = 8 
	--WHERE sms_desc like '%remin%'
	--WHERE user_guid is null
	--WHERE smstoken  = 'OTPSMS'
	ORDER BY 1 DESC

	SELECT * FROM tbluser  WHERE phone_number = '6381117051'

	select * from tbluser  order by createddatetime desc

	--TRUNCATE TABLE tblsmssent

	EXEC sp_tables 'tblsmssent%'

	--SELECT * INTO dbo.tblsmssent_20230615 FROM tblsmssent

	--drop table tblsmssent_20230615

	delete from tblsmssent where createddatetime >= '2023-06-19 21:22:28.160'

	select maX(smssent_id) from tblsmssent

	dbcc checkident('tblsmssent',reseed,33)


*/


/*
	select is_email_sent, count(1), min(createddatetime), max(createddatetime), min(updateddatetime), max(updateddatetime) from tbluseremailnotification group by is_email_sent
	--0	352	2023-01-31 13:33:01.283	2023-05-18 11:33:00.770	NULL	NULL
	--1	4273	2022-03-25 16:46:09.657	2023-05-17 14:33:00.960	2022-03-28 09:15:39.440	2023-05-17 18:25:41.877
	---1	114	2022-04-11 03:42:39.067	2022-06-27 04:31:59.637	2022-04-11 07:41:15.033	2022-04-11 08:04:29.030

	select count(1) from tbluseremailnotification where is_email_sent = 0 and email_body like '%flipkart%'--344

	select count(1) from tbluseremailnotification where is_email_sent = 0 and email_body not like '%flipkart%'--8
*/

/*

	select transactiontype_lkupmdid, comment_desc, count(1), min(createddatetime), max(createddatetime)
	from tblusertransaction group by transactiontype_lkupmdid, comment_desc order by transactiontype_lkupmdid, comment_desc

	--SELECT * INTO dbo.tblusertransaction_bkp FROM tblusertransaction

	--drop table dbo.tblusertransaction_bkps

	select * from tbluser order by createddatetime desc

*/

/*
	DECLARE @status INT
	EXEC dbo.sp_update_shoppingtrip_cashback_amt_adhoc @shoppingtrip_id = '119243', @cashback_amt = 0, @debug = 1,  @status = @status OUTPUT
	SELECT @status '@status'
*/



/*
	SELECT
		 store_mdname
		,image_url
		,logo_large_name
		,logo_medium_name
		,logo_small_name
		,logo_circle_name_mobile
		,logo_banner_name_mobile
	FROM dbo.tblstore
	ORDER BY 1
*/


/*

	SELECT * FROm vw_tblshoppingtrip where user_guid = '26471B1F-D9DC-4871-A515-0D6A26C930B5' --and convert(Date,isnull(updateddatetime,createddatetime)) = '20231009'-- and store_mdid = '0x8D0D21953D7C08A0CCBBEF02A357CDBC' 
	order by createddatetime desc

	SELECT * FROM vw_tblmissingcashback where user_guid = '26471B1F-D9DC-4871-A515-0D6A26C930B5' --and convert(Date,isnull(updateddatetime,createddatetime)) = '20231009' --and store_mdid = '0x8D0D21953D7C08A0CCBBEF02A357CDBC' 
	ORDER BY createddatetime desc

	EXEC dbo.sp_get_user_myearnings '26471B1F-D9DC-4871-A515-0D6A26C930B5'
	EXEC dbo.sp_get_user_shoppingtrip '26471B1F-D9DC-4871-A515-0D6A26C930B5'
	EXEC dbo.sp_get_user_cashback_amt '26471B1F-D9DC-4871-A515-0D6A26C930B5'

	EXEC dbo.sp_get_user_mytransactions '26471B1F-D9DC-4871-A515-0D6A26C930B5'

*/


/*
	SELECT 
		'tblusertransaction' 'tblusertransaction'
		,*--update u set u.transaction_amt = 37.36--update u set createddatetime = '2023-11-30 07:03:51.003', createddatetimeutc = '2023-11-30 07:03:51.003'--DELETE u
	FROM tblusertransaction u
	WHERE 1=1
	AND CONVERT(DATe,Createddatetime) >= CONVERT(DATE,DATEADD(DD,0,GETDATE()))
	--AND transaction_id = 7941
	--AND u.user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '9789246038')
	--AND (comment_desc LIKE '%UPI1%' OR comment_desc LIKE '%REFUND%')
	ORDER BY Createddatetime desc

	SELECT 
		recharge_id, user_guid, user_email_id, user_mobileno, recharge_amt, ext_api_call_status_message, ext_api_call_status_message_display, ext_transaction_desc, ext_transaction_desc_code
		,avail_withdrawal_amount, external_amt, timestamp_cnt, createddatetime, updateddatetime, datediff(mi,createddatetime, updateddatetime) as diff
		, comment_desc, logged_by_process_nm
		,* 
	FROM dbo.vw_tblrechargetransaction u
	WHERE 1=1
	AND CONVERT(DATe,Createddatetime) >= CONVERT(DATE,DATEADD(DD,0,GETDATE()))
	--AND recharge_id = 7941
	--AND user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '9789246038')
	--AND ext_transaction_desc  NOT IN ('Success') and external_amt > 0
	--And comment_desc is not null
	ORDER BY u.Createddatetime DESC
*/
