
ALTER TABLE dbo.tblusertransaction ALTER COLUMN user_guid					VARCHAR(100) NOT NULL
GO
ALTER TABLE dbo.tblusertransaction ALTER COLUMN transaction_date			DATE NOT NULL
GO
ALTER TABLE dbo.tblusertransaction ALTER COLUMN transactiontype_lkupmdid	VARCHAR(100) NOT NULL
GO
ALTER TABLE dbo.tblusertransaction ALTER COLUMN transaction_reference_id	VARCHAR(100) NOT NULL
GO
ALTER TABLE dbo.tblusertransaction ALTER COLUMN transaction_amt				DECIMAL(18,2) NOT NULL
GO

ALTER TABLE dbo.tblusertransaction ADD coupon_code VARCHAR(60)
GO