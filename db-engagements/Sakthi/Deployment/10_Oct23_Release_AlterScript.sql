IF NOT EXISTS ( SELECT 1 FROM sys.columns WHERE name = 'dob' AND objecT_name(object_id) = 'tbluser' )
BEGIN
	ALTER TABLE dbo.tbluser ADD dob DATE
	ALTER TABLE dbo.tbluser ADD gender INT
END