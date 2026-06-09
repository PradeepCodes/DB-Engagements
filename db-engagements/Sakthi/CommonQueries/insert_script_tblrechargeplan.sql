CREATE PROC dbo.sp_sync_mobile_recharge_plan_rd_and_cyrus
AS
BEGIN

SET NOCOUNT ON

	--------------------------

	UPDATE R1 SET R1.activeflag = 0
	FROM dbo.tblrechargeplandetail R1
		INNER JOIN dbo.tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = 'A812BFD3-5DE3-41A1-956A-169A5489949A'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 0
	WHERE R1.activeflag = 1
	AND R1.operator_guid = 'CB4B7795-07F4-4176-A71C-FD116A3644A8'

	UPDATE R1 SET R1.activeflag = 0
	FROM dbo.tblrechargeplandetail R1
		INNER JOIN dbo.tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = 'A812BFD3-5DE3-41A1-956A-169A5489949A'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 0
	WHERE R1.activeflag = 1
	AND R1.operator_guid = '2E04D447-8240-4ED0-8070-0D6303E9CEF8'

	---

	UPDATE R1 SET R1.activeflag = 0
	FROM dbo.tblrechargeplandetail R1
		INNER JOIN dbo.tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = '2EBF08D0-9135-45CF-9D02-D9C567D8FD60'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 0
	WHERE R1.activeflag = 1
	AND R1.operator_guid = 'DA86F621-8B7B-490C-A9BA-62FFEA9894D8'

	UPDATE R1 SET R1.activeflag = 0
	FROM dbo.tblrechargeplandetail R1
		INNER JOIN dbo.tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = '2EBF08D0-9135-45CF-9D02-D9C567D8FD60'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 0
	WHERE R1.activeflag = 1
	AND R1.operator_guid = 'F9BC0505-4959-40AB-93BF-12AB49789942'

	---

	UPDATE R1 SET R1.activeflag = 0
	FROM dbo.tblrechargeplandetail R1
		INNER JOIN dbo.tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = '31D2EFE8-9380-4D70-B913-423D1190642A'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 0
	WHERE R1.activeflag = 1
	AND R1.operator_guid = '5B2E0673-2896-460C-9E48-03E56D9C5B8D'


	----------

	--Recharge Daddy (Airtel) to Cyrus (Airtel Express)
	INSERT INTO tblrechargeplandetail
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
		 R1.vendor_generated_id
		,'CB4B7795-07F4-4176-A71C-FD116A3644A8' as operator_guid
		,R1.circle_guid
		,R1.recharge_amount
		,R1.recharge_talktime
		,R1.recharge_validity
		,R1.recharge_short_desc
		,R1.recharge_long_desc
		,R1.recharge_type
		,R1.vendor_updated_datetime
		,R1.batchid
		,R1.vendorname
		,R1.extrainfo1
		,R1.extrainfo2
		,R1.extrainfo3
		,R1.activeflag
		,getdate() as createddatetime
		,getutcdate() as createddatetimeutc
		,null as updateddatetime
		,null as updateddatetimeutc
		,R1.margin_amount
		,R1.margin_percentage
	FROM tblrechargeplandetail R1
		LEFT JOIN tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = 'CB4B7795-07F4-4176-A71C-FD116A3644A8'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 1
	where R1.operator_guid = 'A812BFD3-5DE3-41A1-956A-169A5489949A'
	and R1.activeflag = 1
	AND R2.rechargeplandetail_id IS NULL

	--Recharge Daddy (Airtel) to Cyrus (Airtel)
	INSERT INTO tblrechargeplandetail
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
		 R1.vendor_generated_id
		,'2E04D447-8240-4ED0-8070-0D6303E9CEF8' as operator_guid
		,R1.circle_guid
		,R1.recharge_amount
		,R1.recharge_talktime
		,R1.recharge_validity
		,R1.recharge_short_desc
		,R1.recharge_long_desc
		,R1.recharge_type
		,R1.vendor_updated_datetime
		,R1.batchid
		,R1.vendorname
		,R1.extrainfo1
		,R1.extrainfo2
		,R1.extrainfo3
		,R1.activeflag
		,getdate() as createddatetime
		,getutcdate() as createddatetimeutc
		,null as updateddatetime
		,null as updateddatetimeutc
		,R1.margin_amount
		,R1.margin_percentage
	FROM tblrechargeplandetail R1
		LEFT JOIN tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = '2E04D447-8240-4ED0-8070-0D6303E9CEF8'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 1
	where R1.operator_guid = 'A812BFD3-5DE3-41A1-956A-169A5489949A'
	and R1.activeflag = 1
	AND R2.rechargeplandetail_id IS NULL

	----

	--Recharge Daddy (Jio) to Cyrus (JIO Express)
	INSERT INTO tblrechargeplandetail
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
		 R1.vendor_generated_id
		,'DA86F621-8B7B-490C-A9BA-62FFEA9894D8' as operator_guid
		,R1.circle_guid
		,R1.recharge_amount
		,R1.recharge_talktime
		,R1.recharge_validity
		,R1.recharge_short_desc
		,R1.recharge_long_desc
		,R1.recharge_type
		,R1.vendor_updated_datetime
		,R1.batchid
		,R1.vendorname
		,R1.extrainfo1
		,R1.extrainfo2
		,R1.extrainfo3
		,R1.activeflag
		,getdate() as createddatetime
		,getutcdate() as createddatetimeutc
		,null as updateddatetime
		,null as updateddatetimeutc
		,R1.margin_amount
		,R1.margin_percentage
	FROM tblrechargeplandetail R1
		LEFT JOIN tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = 'DA86F621-8B7B-490C-A9BA-62FFEA9894D8'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 1
	where R1.operator_guid = '2EBF08D0-9135-45CF-9D02-D9C567D8FD60'
	and R1.activeflag = 1
	AND R2.rechargeplandetail_id IS NULL

	--Recharge Daddy (Jio) to Cyrus (Reliance Jio)
	INSERT INTO tblrechargeplandetail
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
		 R1.vendor_generated_id
		,'F9BC0505-4959-40AB-93BF-12AB49789942' as operator_guid
		,R1.circle_guid
		,R1.recharge_amount
		,R1.recharge_talktime
		,R1.recharge_validity
		,R1.recharge_short_desc
		,R1.recharge_long_desc
		,R1.recharge_type
		,R1.vendor_updated_datetime
		,R1.batchid
		,R1.vendorname
		,R1.extrainfo1
		,R1.extrainfo2
		,R1.extrainfo3
		,R1.activeflag
		,getdate() as createddatetime
		,getutcdate() as createddatetimeutc
		,null as updateddatetime
		,null as updateddatetimeutc
		,R1.margin_amount
		,R1.margin_percentage
	FROM tblrechargeplandetail R1
		LEFT JOIN tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = 'F9BC0505-4959-40AB-93BF-12AB49789942'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 1
	where R1.operator_guid = '2EBF08D0-9135-45CF-9D02-D9C567D8FD60'
	and R1.activeflag = 1
	AND R2.rechargeplandetail_id IS NULL

	--

	--Recharge Daddy (Vodafone) to Cyrus (VodafoneIdea)
	INSERT INTO tblrechargeplandetail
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
		 R1.vendor_generated_id
		,'5B2E0673-2896-460C-9E48-03E56D9C5B8D' as operator_guid
		,R1.circle_guid
		,R1.recharge_amount
		,R1.recharge_talktime
		,R1.recharge_validity
		,R1.recharge_short_desc
		,R1.recharge_long_desc
		,R1.recharge_type
		,R1.vendor_updated_datetime
		,R1.batchid
		,R1.vendorname
		,R1.extrainfo1
		,R1.extrainfo2
		,R1.extrainfo3
		,R1.activeflag
		,getdate() as createddatetime
		,getutcdate() as createddatetimeutc
		,null as updateddatetime
		,null as updateddatetimeutc
		,R1.margin_amount
		,R1.margin_percentage
	FROM tblrechargeplandetail R1
		LEFT JOIN tblrechargeplandetail R2
			ON ISNULL(R2.operator_guid,'') = '5B2E0673-2896-460C-9E48-03E56D9C5B8D'
			AND ISNULL(R2.circle_guid,'') = ISNULL(R1.circle_guid,'')
			AND ISNULL(R2.recharge_amount,-9999) = ISNULL(R1.recharge_amount,-9999)
			AND ISNULL(R2.recharge_talktime,'') = ISNULL(R1.recharge_talktime,'')
			AND ISNULL(R2.recharge_validity,'') = ISNULL(R1.recharge_validity,'')
			AND ISNULL(R2.recharge_short_desc,'') = ISNULL(R1.recharge_short_desc,'')
			AND ISNULL(R2.recharge_long_desc,'') = ISNULL(R1.recharge_long_desc,'')
			AND ISNULL(R2.recharge_type,'') = ISNULL(R1.recharge_type,'')
			AND ISNULL(R2.vendorname,'') = ISNULL(R1.vendorname,'')
			AND R2.activeflag = 1
	where R1.operator_guid = '31D2EFE8-9380-4D70-B913-423D1190642A'
	and R1.activeflag = 1
	AND R2.rechargeplandetail_id IS NULL


	
	--------------------------

	--always have one active for the same combination

	--Recharge Daddy
	UPDATE REC SET 
		REC.activeflag = 0, REC.updateddatetime = GETDATE(), REC.updateddatetimeutc = GETUTCDATE()
	FROM vw_tblrechargeplandetail REC
		INNER JOIN 
		(
			SELECT 
				ROW_NUMBER() OVER (PARTITION BY operatorvendor_code, operator_guid, circle_guid, recharge_amount, recharge_validity, recharge_talktime, recharge_validity, recharge_type, activeflag order by createddatetime desc) as r_no
				,rechargeplandetail_id 
			FROM vw_tblrechargeplandetail 
			WHERE activeflag = 1 AND operatorvendor_code = '@mobileoperatorvendor_rechargedaddy'
		)DUP 
		ON REC.rechargeplandetail_id = DUP.rechargeplandetail_id
	WHERE DUP.r_no = 2

	--Cyrus
	UPDATE REC SET 
		REC.activeflag = 0, REC.updateddatetime = GETDATE(), REC.updateddatetimeutc = GETUTCDATE()
	FROM tblrechargeplandetail REC
		INNER JOIN 
		(
			SELECT 
				ROW_NUMBER() OVER (PARTITION BY operatorvendor_code, operator_guid, circle_guid, recharge_amount, recharge_validity, recharge_talktime, recharge_validity,  recharge_type, activeflag order by createddatetime desc) as r_no
				,rechargeplandetail_id 
			FROM vw_tblrechargeplandetail 
			WHERE activeflag = 1 AND operatorvendor_code = '@mobileoperatorvendor_cyrus'
		)DUP 
		ON REC.rechargeplandetail_id = DUP.rechargeplandetail_id
	WHERE DUP.r_no = 2

	----

END
GO