--select activeflag,createddatetime,* from tbluser u where 1=1 and converT(date,createddatetime) >= '20240113'  and activeflag = 0 order by u.createddatetime desc

SELECT 
	'tblrechargetransaction' 'tblrechargetransaction', dbo.udf_get_ist_date() as current_time_ist, createddatetime, createddatetimeutc, comment_Desc
	,* --update  r set avail_withdrawal_amount = 19, balance_withdrawal_amount = 19
FROM vw_tblrechargetransaction r
WHERE 1=1
--and user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '8900491169')
--and ext_api_call_status_message_display NOT IN ( 'Success' )
--and external_amt > 0
--and recharge_id = 3439
--AND converT(date,createddatetime) IN ( '20231208', '20231207')
--and comment_Desc is not null
AND converT(date,createddatetime) >= '20240203'
ORDER BY recharge_id desc

/*
SELECT 
	'tblrechargetransaction' 'tblrechargetransaction', createddatetime, comment_Desc
	,* --update  r set avail_withdrawal_amount = 19, balance_withdrawal_amount = 19 --select sum(recharge_amt)
FROM vw_tblrechargetransaction r
where user_Guid in (select user_guid from tbluser where 1=1and converT(date,createddatetime) >= '20240109'  and activeflag = 0)
and ext_api_call_Status_message = 'Success' and ext_Transaction_Desc_code = '@rechargetxnstatus_success'
*/
--SELECT converT(date,createddatetime), count(1) as no_of_registration from dbo.tbluser  where converT(date,createddatetime) >= '20240101' group by converT(date,createddatetime) order by converT(date,createddatetime) desc

/*
	SELECT 
		CONVERT(DATE,createddatetime), comment_desc, COUNT(1) as no_of_recharge
	FROM vw_tblrechargetransaction
	WHERE createddatetime >= '20240201'
	AND comment_desc IS NOT NULL
	GROUP BY CONVERT(DATE,createddatetime), comment_desc
	ORDER BY CONVERT(DATE,createddatetime) DESC, comment_desc
*/

--SELECT * FROM vw_tblrechargetransaction WHERE createddatetime >= '20240201' AND comment_desc = 'Invalid balance to do the recharge'