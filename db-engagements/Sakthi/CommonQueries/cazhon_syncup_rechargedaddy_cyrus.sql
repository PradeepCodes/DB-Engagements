SELECT
	operatorvendor_name, operator_guid, operator_name, operator_value, activeflag, COUNT(1), max(createddatetime)
FROm vw_tblrechargeplandetail
WHERE activeflag = 1
GROUP BY operatorvendor_name, operator_guid, operator_name, operator_value, activeflag
ORDER BY operatorvendor_name DESC, operator_name, operator_value, activeflag

/*
	SELECT circle_name, recharge_amount, COUNT(1) FROM vw_tblrechargeplandetail WHERE activeflag = 1 and operator_guid = '2EBF08D0-9135-45CF-9D02-D9C567D8FD60' and circle_name = 'Gujarat' group by circle_name, recharge_amount ORDER BY 2 DESC
	SELECT circle_name, recharge_amount, COUNT(1) FROM vw_tblrechargeplandetail WHERE activeflag = 1 and operator_guid = 'DA86F621-8B7B-490C-A9BA-62FFEA9894D8' and circle_name = 'Gujarat' group by circle_name, recharge_amount ORDER BY 2 DESC

	SELECT createddatetime, activeflag,* FROM vw_tblrechargeplandetail r WHERE activeflag = 1 and operator_guid = 'A812BFD3-5DE3-41A1-956A-169A5489949A' and circle_name = 'Andhra Pradesh'  and recharge_amount = 499.00 and recharge_type = '3G Data'
	--order by recharge_type, recharge_validity
	UNION
	SELECT createddatetime, activeflag,* FROM vw_tblrechargeplandetail r WHERE activeflag = 1 and operator_guid = 'CB4B7795-07F4-4176-A71C-FD116A3644A8' and circle_name = 'Andhra Pradesh'  and recharge_amount = 499.00  and recharge_type = '3G Data'
	order by recharge_type, recharge_validity
*/


--SELECT * FROM tblcircle where circle_guid = '0C18E9DE-37F2-468F-8C8F-A084A496065D'

----

SELECT	
	COUNT(1) --update r set r.activeflag = 0, updateddatetime = getdate(), updateddatetimeutc = getutcdate()
FROM vw_tblrechargeplandetail R
INNER JOIN 
(
	SELECT 
		ROW_NUMBER() OVER (PARTITION BY operatorvendor_code, operator_guid, circle_guid, recharge_amount, recharge_validity, recharge_talktime, recharge_validity, recharge_type, activeflag order by createddatetime desc) as r_no
		,* 
	FROM vw_tblrechargeplandetail 
	WHERE activeflag = 1 
	and operatorvendor_code = '@mobileoperatorvendor_rechargedaddy'
	--and operator_guid = '2EBF08D0-9135-45CF-9D02-D9C567D8FD60' --and circle_name = 'Gujarat'  --and recharge_amount = 3662.00
)A ON R.rechargeplandetail_id = A.rechargeplandetail_id
WHERE A.r_no = 2--23487--15690

SELECT
	COUNT(1)--update r set r.activeflag = 0, updateddatetime = getdate(), updateddatetimeutc = getutcdate()
FROM tblrechargeplandetail R
INNER JOIN 
(
	SELECT 
		ROW_NUMBER() OVER (PARTITION BY operatorvendor_code, operator_guid, circle_guid, recharge_amount, recharge_validity, recharge_talktime, recharge_validity,  recharge_type, activeflag order by createddatetime desc) as r_no
		,* 
	FROM vw_tblrechargeplandetail 
	WHERE activeflag = 1 
	and operatorvendor_code = '@mobileoperatorvendor_cyrus'
	--and operator_guid = 'DA86F621-8B7B-490C-A9BA-62FFEA9894D8' and circle_name = 'Gujarat'  --and recharge_amount = 3662.00
)A ON R.rechargeplandetail_id = A.rechargeplandetail_id
WHERE A.r_no = 2--21104 --21104

--SELECT * INTO dbo.tblrechargeplandetail_bkp_20240105 FROM dbo.tblrechargeplandetail