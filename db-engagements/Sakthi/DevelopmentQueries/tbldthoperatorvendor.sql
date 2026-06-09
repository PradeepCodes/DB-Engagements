--drop table if exists dbo.tbldthoperatormargin

--sp_tables 'tbldth%'

--sp_help 'tbldthoperatorvendor'

select * from dbo.vw_tbldthoperator
--select * from dbo.vw_tbldthoperatormargin

select * from dbo.vw_tbllkuplist where lkupgroupcode_code = '@dthoperatorvendor'

drop table if exists dbo.tbldthoperatorvendor
go



create table dbo.tbldthoperatorvendor
(
	 dthoperatorvendor_id BIGINT IDENTITY(1,1) NOT NULL
	,operator_guid VARCHAR(100) NOT NULL CONSTRAINT FK_tbldthoperatorvendor_operator_guid FOREIGN KEY REFERENCES dbo.tbldthoperator(operator_guid)
	,dthoperatorvendor_lkupmdid VARCHAR(100)
	,margin_value	decimal(28,2)
	,margin_commission_lkupmdid	varchar(100)
	,start_date DATE
	,end_date DATE
	,activeflag bit
	,createddatetime	datetime
	,createddatetimeutc	datetime
	,updateddatetime	datetime
	,updateddatetimeutc	datetime
	,comment_desc VARCHAR(2000) 
	,CONSTRAINT PK_tbldthoperatorvendor PRIMARY KEY (operator_guid, dthoperatorvendor_lkupmdid, activeflag)
)
go

insert into tbldthoperatorvendor (operator_guid, dthoperatorvendor_lkupmdid, margin_value, margin_commission_lkupmdid, activeflag, createddatetime, createddatetimeutc, start_date, end_date )
select 'B5EC784C-ABB5-4509-A043-0523FE3EE709', 'a7bcdc67-7bdd-4dec-8e58-c0f514e662a9', 4, 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select 'B5EC784C-ABB5-4509-A043-0523FE3EE709', '498bafd7-868f-4761-9436-966277f4a636', 4, '498bafd7-868f-4761-9436-966277f4a636', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select 'B5EC784C-ABB5-4509-A043-0523FE3EE709', '64161ed9-de8e-404c-a08b-328f6bdb43c0', 3.5, '64161ed9-de8e-404c-a08b-328f6bdb43c0', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL

select '6B2662C8-E246-4C39-B933-DC32EFBD565A', 'a7bcdc67-7bdd-4dec-8e58-c0f514e662a9', 3.3, 'a36b1181-d423-4af3-9b17-5a361a510b61', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select '6B2662C8-E246-4C39-B933-DC32EFBD565A', '498bafd7-868f-4761-9436-966277f4a636', 3.5, '498bafd7-868f-4761-9436-966277f4a636', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select '6B2662C8-E246-4C39-B933-DC32EFBD565A', '64161ed9-de8e-404c-a08b-328f6bdb43c0', 3.6, '64161ed9-de8e-404c-a08b-328f6bdb43c0', 1, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL

select '182DEE53-C6BE-4A02-8A06-2DF82D4249F9', 'a7bcdc67-7bdd-4dec-8e58-c0f514e662a9', 3, 'a36b1181-d423-4af3-9b17-5a361a510b61', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select '182DEE53-C6BE-4A02-8A06-2DF82D4249F9', '498bafd7-868f-4761-9436-966277f4a636', 3, '498bafd7-868f-4761-9436-966277f4a636', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select '182DEE53-C6BE-4A02-8A06-2DF82D4249F9', '64161ed9-de8e-404c-a08b-328f6bdb43c0', 3.1, '64161ed9-de8e-404c-a08b-328f6bdb43c0', 1, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL

select '6907223E-7789-4A6F-A586-950032C5475C', 'a7bcdc67-7bdd-4dec-8e58-c0f514e662a9', 4, 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select '6907223E-7789-4A6F-A586-950032C5475C', '498bafd7-868f-4761-9436-966277f4a636', 3.8, '498bafd7-868f-4761-9436-966277f4a636', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select '6907223E-7789-4A6F-A586-950032C5475C', '64161ed9-de8e-404c-a08b-328f6bdb43c0', 4, '64161ed9-de8e-404c-a08b-328f6bdb43c0', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL

select 'D7240BFA-12F4-498E-9B11-0AC6CB300BD8', 'a7bcdc67-7bdd-4dec-8e58-c0f514e662a9', 4, 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select 'D7240BFA-12F4-498E-9B11-0AC6CB300BD8', '498bafd7-868f-4761-9436-966277f4a636', 3.8, '498bafd7-868f-4761-9436-966277f4a636', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231' UNION ALL
select 'D7240BFA-12F4-498E-9B11-0AC6CB300BD8', '64161ed9-de8e-404c-a08b-328f6bdb43c0', 4, '64161ed9-de8e-404c-a08b-328f6bdb43c0', 0, dbo.udf_get_ist_date(), getutcdate(),'20240406','99991231'

go

drop view if exists dbo.vw_tbldthoperatorvendor
go

CREATE VIEW dbo.vw_tbldthoperatorvendor
AS
(
	SELECT
		 OV.dthoperatorvendor_id
		,OV.operator_guid
		,OPR.operator_displayname
		,OPR.operator_value
		,OV.dthoperatorvendor_lkupmdid
		,VEN.lkuplist_name as dthoperatorvendor_name
		,VEN.lkuplist_code as dthoperatorvendor_code
		,OV.margin_value
		,OV.margin_commission_lkupmdid
		,OV.start_date
		,OV.end_date
		,OV.activeflag
		,OV.createddatetime
		,OV.createddatetimeutc
		,OV.updateddatetime
		,OV.updateddatetimeutc
		,OV.comment_desc
		,MAP.operator_lkup_value

	FROM dbo.tbldthoperatorvendor OV(NOLOCK)
		INNER JOIN dbo.vw_tbldthoperator OPR (NOLOCK)
			ON OPR.operator_guid = OV.operator_guid
		INNER JOIN dbo.vw_tbllkuplist VEN
			ON VEN.lkuplist_mdid = OV.dthoperatorvendor_lkupmdid
		INNER JOIN dbo.vw_dth_operator_vendor_mapping MAP
			ON MAP.dthoperatorvendor_code = VEN.lkuplist_code
			AND MAP.operator_name = OPR.operator_displayname
)
go

select * from dbo.vw_tbldthoperatorvendor where activeflag = 1 order by 1
go


SELECT * FROM vw_dth_operator_vendor_mapping WHERE dthoperatorvendor_code = '@dthoperatorvendor_ezytm'
go



