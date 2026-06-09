USE cazhon
GO


IF NOT EXISTS ( SELECT 1 FROM sys.columns WHERE name = 'operatorvendor_guid' AND objecT_name(object_id) = 'tbloperator' )
BEGIN
	ALTER TABLE dbo.tbloperator ADD operatorvendor_lkupmdid VARCHAR(100)
	ALTER TABLE dbo.tbloperator ADD CONSTRAINT FK_tbloperator_operatorvendor_lkupmdid FOREIGN KEY (operatorvendor_lkupmdid) REFERENCES dbo.tbllkuplist(lkuplist_mdid)
END
GO


DROP INDEX tbloperator.idx_uc_tbloperator_operator_value
GO

CREATE UNIQUE NONCLUSTERED INDEX idx_uc_tbloperator_operator_value ON dbo.tbloperator ( operator_value, operatorvendor_lkupmdid )
GO