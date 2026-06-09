ALTER TABLE dbo.tbluser ALTER COLUMN user_email_id VARChar(100) NULL
GO

DROP INDEX dbo.tbluser.UNC_tbluser_user_email_id--UNC_tbluser_user_email_id	nonclustered, unique located on PRIMARY	user_email_id
GO

CREATE UNIQUE NONCLUSTERED INDEX idx_uc_tbluser_user_email_id_phone_number ON dbo.tbluser (user_email_id, phone_number)
GO


ALTER TABLE dbo.tblstore ADD logo_name_mobile VARCHAR(50)
GO


ALTER TABLE  tblsmstemplate  dROP  CONSTRAINT PK_tblsmstemplate_smstoken
GO

ALTER TABLE  tblsmstemplate ALTER COLUMN smstemplate_guid VARCHAR(100) NOT NULL
GO

ALTER TABLE  tblsmstemplate  ADD CONSTRAINT PK_tblsmstemplate PRIMARY KEY (smstemplate_guid)
GO


CREAtE UNIQUE  NONCLUSTERED index Idx_tblsmstemplate_1 on tblsmstemplate(smstoken)
GO