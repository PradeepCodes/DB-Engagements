USE cazhondev
GO

ALTER TABLE tbldthrechargetransaction ALTER COLUMN ext_operator_guid VARCHAR(100)
GO
ALTER TABLE tbldthrechargetransaction ADD CONSTRAINT fk_tbldthrechargetransaction_ext_operator_guid FOREIGN KEY (ext_operator_guid) REFERENCES tbldthoperator(operator_guid)
GO

ALTER TABLE tbl_stg_storeoffer DROP CONSTRAINT DF_tbl_stg_storeoffer_createddatetime
GO
ALTER TABLE tbl_stg_storeoffer DROP CONSTRAINT DF_tbl_stg_storeoffer_createddatetimeutc
GO

ALTER TABLE tbl_stg_storeoffer ADD CONSTRAINT DF_tbl_stg_storeoffer_createddatetime DEFAULT(dbo.udf_get_ist_date()) FOR createddatetime
GO 

ALTER TABLE tbl_stg_storeoffer ADD CONSTRAINT DF_tbl_stg_storeoffer_createddatetimeutc DEFAULT(GETUTCDATE()) FOR createddatetimeutc
GO

ALTER TABLE tblb2bcustomer DROP CONSTRAINT df_tblb2bcustomer_createddatetime
GO

ALTER TABLE tblb2bcustomer ADD CONSTRAINT df_tblb2bcustomer_createddatetime DEFAULT(dbo.udf_get_ist_date()) FOR createddatetime
GO


ALTER TABLE tbldthrechargetransaction DROP COLUMN cazhon_balance_amt
GO