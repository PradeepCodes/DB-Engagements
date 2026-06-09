SELECT 
	ext_api_call_status_message, ext_api_call_status_message_display, ext_transaction_desc_lkupmdid, ext_transaction_desc,  ext_transaction_desc_code
	,createddatetime, updateddatetime, timestamp_cnt

	,datediff(ss,createddatetime,updateddatetime) as diff
	,* --SELECT DISTINCT ext_transaction_desc_code
FROM vw_tblrechargetransaction r
WHERE 1=1
--AND user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '6381666834')
--and ext_api_call_status_message_display NOT IN ( 'Success' )
--and external_amt > 0
--and recharge_id = 8822
AND converT(date,createddatetime) >= '20231125'
--and timestamp_cnt = 2
--ORDER BY recharge_id desc
ORDER By recharge_id desc

--select timestamp_cnt, ext_transaction_desc_code, count(1) from vw_tblrechargetransaction where converT(date,createddatetime) >= '20231125' group by timestamp_cnt, ext_transaction_desc_code ORDER BY timestamp_cnt, ext_transaction_desc_code

--select min (createddatetime), min (createddatetime) from tblusertransaction where logged_by_procesS_nm ='sp_save_recharge_transaction_v1'

--ALTER TABLE tblrechargetransaction ADD logged_by_process_nm VARCHAR(500)