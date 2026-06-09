--exec sp_tables 'tblrechargeplandetail%'

/*
	select 
		convert(date,createddatetime), count(1), min(createddatetime), max(createddatetime) 
	from tblrechargeplandetailhst_bkp
	group by convert(date,createddatetime)
	order by convert(date,createddatetime) desc
*/

select 
convert(date,createddatetime), count(1) rec_cnt, min(createddatetime) min_createddatetime, max(createddatetime) max_createddatetime
, min(updateddatetime) min_updateddatetime, max(updateddatetime)  max_updateddatetime
from tblrechargeplandetailhst
group by convert(date,createddatetime)
order by convert(date,createddatetime) desc

select 
convert(date,createddatetime), activeflag, count(1) rec_cnt, min(createddatetime) min_createddatetime, max(createddatetime) max_createddatetime
, min(updateddatetime) min_updateddatetime, max(updateddatetime)  max_updateddatetime
,min(rechargeplandetail_id) as min_rechargeplandetail_id ,max(rechargeplandetail_id) as max_rechargeplandetail_id
--update p set updateddatetime= getdate(), updateddatetimeutc = getdate()
from tblrechargeplandetail p
--WHERE activeflag = 0
group by convert(date,createddatetime), activeflag
order by convert(date,createddatetime) desc, min_updateddatetime---11351

RETURN

----specific day & active plans
SELECT
	operator_name, activeflag, COUNT(1) as rec_cnt, MIN(createddatetime) as min_createddatetime, MAX(createddatetime) as max_createddatetime
FROM vw_tblrechargeplandetailhst
WHERE CONVERT(DATE,createddatetime) = '20230918'
GROUP BY operator_name, activeflag
ORDER BY activeflag DESC, operator_name


SELECT
	operator_name, activeflag, COUNT(1) as rec_cnt, MIN(createddatetime) as min_createddatetime, MAX(createddatetime) as max_createddatetime
FROM vw_tblrechargeplandetail
--WHERE CONVERT(DATE,createddatetime) = '20230912'
GROUP BY operator_name, activeflag
ORDER BY activeflag DESC, operator_name



RETURN

SELECT * FROM tbloperator

SELECT 
	* 
FROM vw_tblrechargeplandetail 
WHERE 1=1
--AND operator_value = 'AR' 
AND operator_value = 'RJ'
AND recharge_amount = 209

SELECT 
	* 
FROM tblrechargeplandetailhst 
WHERE operator_guid = '2EBF08D0-9135-45CF-9D02-D9C567D8FD60'
AND circle_guid = '0C18E9DE-37F2-468F-8C8F-A084A496065D'
AND recharge_amount = 75
--and CONVERT(Date,createddatetime) = '20230907'
order by createddatetime desc

/*
	--delete from tblrechargeplandetail WHERE convert(date,createddatetime) IN ('20230913','20230914')

	select max(rechargeplandetail_id) from tblrechargeplandetail

	--dbcc checkident('tblrechargeplandetail','reseed',28429)

	TRUNCATE TABLE tblrechargeplandetail
	GO

	INSERT INTO dbo.tblrechargeplandetail
	(
		 vendor_generated_id
		,operator_guid
		,circle_guid
		,recharge_amount
		,recharge_talktime
		,recharge_validity
		,recharge_short_desc
		,recharge_long_desc
		,recharge_type
		,vendor_updated_datetime
		,batchid
		,vendorname
		,extrainfo1
		,extrainfo2
		,extrainfo3
		,activeflag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc
		,margin_amount
		,margin_percentage
	)
	SELECT
		 vendor_generated_id
		,operator_guid
		,circle_guid
		,recharge_amount
		,recharge_talktime
		,recharge_validity
		,recharge_short_desc
		,recharge_long_desc
		,recharge_type
		,vendor_updated_datetime
		,batchid
		,vendorname
		,extrainfo1
		,extrainfo2
		,extrainfo3
		,activeflag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc
		,margin_amount
		,margin_percentage
	FROM tblrechargeplandetailhst
	WHERE CONVERT(DATE,createddatetime) = '20221229'
	ORDER BY createddatetime

	/*where rechargeplandetail_id IN 
	(
		SELECT
			rechargeplandetail_id
		FROM
		(
			SELECT 
				ROW_NUMBER() OVER (PARTITION BY operator_guid, circle_guid, recharge_amount, recharge_talktime, recharge_validity, recharge_short_desc, recharge_long_desc, recharge_type, vendorname ORDER BY createddatetimeutc DESC) as r_no
				,* 
			FROM tblrechargeplandetailhst_bkp
			WHERE recharge_amount iS NOT NULL
			and operator_guid IS NOT NULL and operator_guid IN (select operator_guid from tbloperator)
			AND circle_guid IS NOT NULL and circle_guid IN (select circle_guid from tblcircle)
		)A
		WHERE A.r_no = 1
	)*/

	DECLARE @status INT
	EXEC dbo.sp_update_recharge_plan_detail_job @status = @status OUTPUT

*/


/*

	INSERT INTO dbo.tblrechargeplandetailhst
	(
		 vendor_generated_id
		,operator_guid
		,circle_guid
		,recharge_amount
		,recharge_talktime
		,recharge_validity
		,recharge_short_desc
		,recharge_long_desc
		,recharge_type
		,vendor_updated_datetime
		,batchid
		,vendorname
		,extrainfo1
		,extrainfo2
		,extrainfo3
		,activeflag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc
		,margin_amount
		,margin_percentage
	)
	SELECT
	vendor_generated_id
		,operator_guid
		,circle_guid
		,recharge_amount
		,recharge_talktime
		,recharge_validity
		,recharge_short_desc
		,recharge_long_desc
		,recharge_type
		,vendor_updated_datetime
		,batchid
		,vendorname
		,extrainfo1
		,extrainfo2
		,extrainfo3
		,activeflag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc
		,margin_amount
		,margin_percentage
	FROM tblrechargeplandetail
	WHERE CONVERT(DATE,createddatetime) = '2023-09-12'

	delete 
	FROM tblrechargeplandetail
	WHERE CONVERT(DATE,createddatetime) = '2023-09-12'

	declare @max_id int 
	select @max_id = max(rechargeplandetail_id) from tblrechargeplandetail

	dbcc checkident('tblrechargeplandetail','reseed',@max_id)

	DECLARE @status INT
	EXEC dbo.sp_update_recharge_plan_detail_job @status = @status OUTPUT

*/

SELECT 
	*
FROM tblrechargeplandetailhst
WHERE CONVERT(DATE,createddatetime) = (SELECT DISTINCT MAX(CONVERT(DATE,createddatetime)) FROM tblrechargeplandetailhst)
AND operator_guid NOT IN (select operator_guid from tbloperator)

SELECT 
	*
FROM tblrechargeplandetailhst
WHERE CONVERT(DATE,createddatetime) = (SELECT DISTINCT MAX(CONVERT(DATE,createddatetime)) FROM tblrechargeplandetailhst)
AND circle_guid NOT IN (select circle_guid from tblcircle)