CREATE NONCLUSTERED INDEX IDX_tblrechargetransaction_user_guid ON dbo.tblrechargetransaction (user_guid)
GO

CREATE NONCLUSTERED INDEX IDX_tblusertransaction_user_guid ON dbo.tblusertransaction (user_guid)
GO
CREATE NONCLUSTERED INDEX IDX_tblusertransaction_transaction_reference_id ON dbo.tblusertransaction (transaction_reference_id)
GO