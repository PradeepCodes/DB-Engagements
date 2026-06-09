-- USE cazhondev
-- GO

/*
	SELECT * FROM vw_tbllkuplist WHERE lkupgroupcode_code = '@runfrequency'

	UPDATE J SET run_Frequency_lkupmdid = '08d96d09-0f4f-4a45-9dca-b50e29ac403c' FROM tbljobprocesshdr j WHERE process_name = 'User Recharge - Initiated Txn to Cancelled'

	update D SET process_id = 14 FROM tbljobprocessdtl D WHERE job_process_id = 14
*/

/*
	SELECT * FROM vw_tbljobprocesshdr
	SELECT * FROM tbljobprocessdtl
*/

/*

	delete from tbljobprocesshdr where process_id = 1008
	dbcc checkident('tbljobprocesshdr',reseed,8)

	delete from tbljobprocessdtl where job_process_id = 1009
	dbcc checkident('tbljobprocessdtl',reseed,8)
*/


DECLARE 
	@process_id INT

SELECT @process_id = process_id FROM vw_tbljobprocesshdr WHERE process_name LIKE 'Gift Card - Brand Refresh'

SELECT 'job process hdr' 'job process hdr', * FROM dbo.vw_tbljobprocesshdr (NOLOCK) WHERE process_id = @process_id

SELECT 'job process dtl' 'job process dtl', * FROM dbo.tbljobprocessdtl (NOLOCK) WHERE process_id = @process_id

SELECT TOP 10 'job event dtl' 'job event dtl', * FROM dbo.tbljobeventdtl (NOLOCK) 
WHERE job_process_id IN (SELECT job_process_id FROM dbo.tbljobprocessdtl  (NOLOCK) WHERE process_id = @process_id) 
order by job_event_dtl_id desc

SELECT event_dt, COUNT(1) as rec_cnt, MIN(start_dts) as min_start_dts, MAX(end_dts) as max_end_dts
FROM dbo.tbljobeventdtl (NOLOCK) 
WHERE job_process_id IN (SELECT job_process_id FROM dbo.tbljobprocessdtl  (NOLOCK) WHERE process_id = @process_id) 
GROUP BY event_dt ORDER BY event_dt DESC