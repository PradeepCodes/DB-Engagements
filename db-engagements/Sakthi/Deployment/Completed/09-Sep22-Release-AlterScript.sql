USE cazhondev
GO

IF NOT EXISTS (SELECT 1 FROM SYSCOLUMNS WHERE NAME = 'timestamp_cnt' AND OBJECT_NAME(id) = 'tblrechargetransaction')
BEGIN
	ALTER TABLE dbo.tblrechargetransaction ADD timestamp_cnt INT NOT NULL CONSTRAINT DF_tblrechargetransaction_timestamp_cnt DEFAULT(1) WITH VALUES
END