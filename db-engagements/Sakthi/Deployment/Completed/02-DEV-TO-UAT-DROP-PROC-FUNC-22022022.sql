SELECT
	*
FROM
(
	SELECT 'DROP PROC ' + name AS Obj_Name, 'P' AS Obj_Type, name FROM sys.procedures
	UNION 
	SELECT 'DROP FUNCTION ' + name, 'F' AS Obj_Type, name FROM sys.objects WHERE type_desc like '%FUNCTION%'
)A
ORDER BY Obj_Type
GO



/****** Object:  UserDefinedFunction [dbo].[Split]    Script Date: 01/03/2022 20:28:58 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER FUNCTION [dbo].[Split]
(
	@RowData nvarchar(MAX),
	@SplitOn nvarchar(5)
)  
RETURNS @RtnValue table 
(
	Id int identity(1,1),
	Data nvarchar(100)
) 
AS  
BEGIN 
	Declare @Cnt int
	Set @Cnt = 1

	While (Charindex(@SplitOn,@RowData)>0)
	Begin
		Insert Into @RtnValue (data)
		Select 
			Data = ltrim(rtrim(Substring(@RowData,1,Charindex(@SplitOn,@RowData)-1)))

		Set @RowData = Substring(@RowData,Charindex(@SplitOn,@RowData)+1,len(@RowData))
		Set @Cnt = @Cnt + 1
	End
	
	Insert Into @RtnValue (data)
	Select Data = ltrim(rtrim(@RowData))

	Return
END
GO
/****** Object:  UserDefinedFunction [dbo].[udf_get_mdid]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER FUNCTION [dbo].[udf_get_mdid]
(
	@name	VARCHAR(100)
)
RETURNS VARCHAR(100)
AS
BEGIN
	RETURN CONVERT(VARCHAR(100),HASHBYTES('md5', CONVERT(NVARCHAR(32),@name)),1)
END
GO
/****** Object:  UserDefinedFunction [dbo].[udf_get_referral_code]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER FUNCTION [dbo].[udf_get_referral_code]()
RETURNS NCHAR(8)
AS
BEGIN

	DECLARE @chars NCHAR(36)

	SET @chars = N'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ'

	DECLARE @result NCHAR(8)

	SET @result = SUBSTRING(@chars, CAST(((SELECT random_value FROM dbo.vw_get_random_value ) * LEN(@chars)) AS INT) + 1, 1)
				+ SUBSTRING(@chars, CAST(((SELECT random_value FROM dbo.vw_get_random_value ) * LEN(@chars)) AS INT) + 1, 1)
				+ SUBSTRING(@chars, CAST(((SELECT random_value FROM dbo.vw_get_random_value ) * LEN(@chars)) AS INT) + 1, 1)
				+ SUBSTRING(@chars, CAST(((SELECT random_value FROM dbo.vw_get_random_value ) * LEN(@chars)) AS INT) + 1, 1)
				+ SUBSTRING(@chars, CAST(((SELECT random_value FROM dbo.vw_get_random_value ) * LEN(@chars)) AS INT) + 1, 1)
				+ SUBSTRING(@chars, CAST(((SELECT random_value FROM dbo.vw_get_random_value ) * LEN(@chars)) AS INT) + 1, 1)
				+ SUBSTRING(@chars, CAST(((SELECT random_value FROM dbo.vw_get_random_value ) * LEN(@chars)) AS INT) + 1, 1)
				+ SUBSTRING(@chars, CAST(((SELECT random_value FROM dbo.vw_get_random_value ) * LEN(@chars)) AS INT) + 1, 1)


	RETURN @result

END
GO
/****** Object:  StoredProcedure [dbo].[Proc_Check_TableSize]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[Proc_Check_TableSize]
(
	@table_nm VARCHAR(100) = NULL
)
AS
BEGIN

SET NOCOUNT ON

CREATE TABLE #RowCountsAndSizes (TableName NVARCHAR(128),rows CHAR(11),      
       reserved VARCHAR(18),data VARCHAR(18),index_size VARCHAR(18), 
       unused VARCHAR(18))

EXEC       sp_MSForEachTable 'INSERT INTO #RowCountsAndSizes EXEC sp_spaceused ''?'' '

SELECT     TableName,CONVERT(bigint,rows) AS NumberOfRows,
           CONVERT(bigint,left(reserved,len(reserved)-3)) AS SizeinKB
FROM       #RowCountsAndSizes 
WHERE		tablename = ISNULL(@table_nm, tablename)
ORDER BY   NumberOfRows DESC,SizeinKB DESC,TableName

DROP TABLE #RowCountsAndSizes


SELECT
	*
FROM
(
	SELECT
	s.Name AS SchemaName,
	t.Name AS TableName,
	p.rows AS RowCounts,
	CAST(ROUND((SUM(a.used_pages) / 128.00), 2) AS NUMERIC(36, 2)) AS Used_MB,
	CAST(ROUND((SUM(a.total_pages) - SUM(a.used_pages)) / 128.00, 2) AS NUMERIC(36, 2)) AS Unused_MB,
	CAST(ROUND((SUM(a.total_pages) / 128.00), 2) AS NUMERIC(36, 2)) AS Total_MB
	FROM sys.tables t
	INNER JOIN sys.indexes i ON t.OBJECT_ID = i.object_id
	INNER JOIN sys.partitions p ON i.object_id = p.OBJECT_ID AND i.index_id = p.index_id
	INNER JOIN sys.allocation_units a ON p.partition_id = a.container_id
	INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
	GROUP BY t.Name, s.Name, p.Rows
)s
WHERE s.TableName = ISNULL(@table_nm, s.TableName)
ORDER BY s.Used_MB DESC
	
SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[Proc_TruncateLog]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[Proc_TruncateLog]
AS
BEGIN

SET NOCOUNT ON

	CREATE TABLE #DatabaseDetails
	(
			Name	VARCHAR(60), FileId		INT,			FileName	VARCHAR(500),	FileGroup		VARCHAR(60), 
			Size	VARCHAR(60), MaxSize	VARCHAR(60),	Growth		VARCHAR(60),	Usage			VARCHAR(60)
	)
	INSERT INTO #DatabaseDetails
	EXEC SP_HELPFILE

	DECLARE @DBName VARCHAR(60), @DBNameLog VARCHAR(60), @Sql VARCHAR(500)

	SELECT	@DBName = Name FROM #DatabaseDetails WHERE FileId = 1
	SELECT	@DBNameLog = Name FROM #DatabaseDetails WHERE FileId = 2

	EXEC SP_HELPFILE

	SELECT @Sql = 'ALTER DATABASE '+@DBName+' SET RECOVERY SIMPLE WITH NO_WAIT '
	SELECT @Sql = @Sql + 'DBCC SHRINKFILE('+@DBNameLog+', 1) '
	SELECT @Sql = @Sql + 'ALTER DATABASE '+@DBName+' SET RECOVERY FULL WITH NO_WAIT'

	EXEC (@Sql)

	EXEC SP_HELPFILE

	DROP TABLE #DatabaseDetails

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_calculate_overlap_mins]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER PROC [dbo].[sp_calculate_overlap_mins]
AS
BEGIN

	DROP TABLE IF EXISTS #time
	CREATE TABLE #time (seq INT)
	INSERT INTO #time VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15) 

	DROP TABLE IF EXISTS #log

	CREATE TABLE #log(aid INT, sdate DATETIME, edate DATETIME)

	INSERT INTO #log (aid, sdate, edate)
	select 101,'2021-01-01 08:00:00','2021-01-01 08:05:00' UNION ALL
	select 101,'2021-01-01 08:05:01','2021-01-01 08:07:00' UNION ALL
	select 101,'2021-01-01 08:06:00','2021-01-01 08:10:00' UNION ALL
	select 101,'2021-01-01 08:07:00','2021-01-01 08:09:00' UNION ALL
	select 101,'2021-01-01 08:08:00','2021-01-01 08:15:00' UNION ALL

	select 102,'2021-01-01 08:00:00','2021-01-01 08:03:00' UNION ALL
	select 102,'2021-01-01 08:02:00','2021-01-01 08:06:00' UNION ALL
	select 102,'2021-01-01 08:05:00','2021-01-01 08:08:00' UNION ALL

	select 103,'2021-01-01 08:00:00','2021-01-01 08:05:00' UNION ALL
	select 103,'2021-01-01 08:08:00','2021-01-01 08:15:00'

	SELECT * FROM #log

	DROP TABLE IF EXISTS #t_log

	SELECT
		*
	INTO #t_log
	FROM #log L
		LEFT JOIN #time T
			ON T.seq > DATEPART(MI,L.sdate) AND T.seq <= DATEPART(MI,L.edate)

	DROP TABLE IF EXISTS #summary 

	SELECT DISTINCT aid, NULL AS overlap_mins, NULL non_overlap_mins, NULL AS idle_mins INTO #summary FROM #log

	UPDATE A SET 
		 A.overlap_mins = ISNULL(B.overlap_mins,0)
		,A.non_overlap_mins = ISNULL(C.non_overlap_mins,0), A.idle_mins = 15 - (ISNULL(B.overlap_mins,0) + ISNULL(C.non_overlap_mins,0))
	FROM #summary A
		LEFT JOIN 
		(
			SELECT aid, COUNT(overlap) as overlap_mins
			FROM
			(
				SELECT
					aid, seq, COUNT(1) as overlap
				FROM #t_log
				GROUP BY aid, seq
				HAVING COUNT(1) > 1
			)A
			GROUP BY aid
		)B
		ON B.aid = A.aid
		LEFT JOIN 
		(
			SELECT aid, COUNT(non_overlap) as non_overlap_mins
			FROM
			(
				SELECT
					aid, seq, COUNT(1) as non_overlap
				FROM #t_log
				GROUP BY aid, seq
				HAVING COUNT(1) = 1
			)A
			GROUP BY aid
		)C
		ON C.aid = A.aid

	SELECT * FROM #summary

END
GO
/****** Object:  StoredProcedure [dbo].[sp_calculate_overlap_mins_mani]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROC [dbo].[sp_calculate_overlap_mins_mani]
AS
BEGIN

	drop table if exists #t

	create table #t(rno int, aid int, sdate datetime, edate datetime)

	insert into #t 
	select 1,101,'2021-01-01 08:00:00','2021-01-01 08:05:00' UNION ALL
	select 2,101,'2021-01-01 08:05:01','2021-01-01 08:07:00' UNION ALL
	select 3,101,'2021-01-01 08:06:00','2021-01-01 08:10:00' UNION ALL
	select 4,101,'2021-01-01 08:07:00','2021-01-01 08:09:00' UNION ALL
	select 5,101,'2021-01-01 08:08:00','2021-01-01 08:15:00'

	select * from #t

	/*
	select 
		 t1.*
		,t2.rno
		,t2.sdate
		,t2.edate
		,DATEDIFF(mi,t2.sdate, case when t2.edate < t1.edate then t2.edate else t1.edate end) as overlap_mins
	from #t t1
		inner join #t t2
			ON t2.aid = t1.aid
			and t2.sdate between t1.sdate and t1.edate
			and t2.rno <> t1.rno
	WHERE DATEDIFF(ss, t2.sdate, t1.edate) <> 0
	ORDER BY t1.rno, t2.rno
	*/

	DROP TABLE IF EXISTS #to

	SELECT
		 ROW_NUMBER() OVER (ORDER BY T1.aid, T1.rno, T2.rno) AS rno_nw
		,DENSE_RANK() OVER (PARTITION BY T1.aid ORDER BY T1.rno) AS rno_aid
		,ROW_NUMBER() OVER (PARTITION BY T1.aid, T1.rno ORDER BY T1.rno, T2.rno) AS rno_aid_nw
		,T1.rno, T1.aid, T1.sdate, T1.edate
		,T2.rno as t2_rno, T2.sdate as t2_sdate, T2.edate as t2_edate
		,CASE
			WHEN DATEDIFF(MI,T1.sdate, T2.edate) < DATEDIFF(MI,T2.sdate, T1.edate)
			THEN DATEDIFF(MI,T1.sdate, T2.edate)
			ELSE DATEDIFF(MI,T2.sdate, T1.edate)
		 END as overlap_mins
		 ,NULL  AS already_calc
	INTO #t_o
	FROM #t T1 CROSS APPLY (SELECT * FROM #t T2 WHERE T2.aid = T1.aid) T2
	WHERE T1.rno <> T2.rno
	AND ((T1.sdate BETWEEN T2.sdate AND T2.edate)
	OR (T2.sdate BETWEEN T1.sdate AND T1.edate))
	AND DATEDIFF(MI,T2.sdate, T1.edate) <> 0
	AND DATEDIFF(MI,T1.sdate, T2.edate) <> 0

	DECLARE @run_aid INT = 1, @aid INT , @run INT = 1, @rno INT 

	SELECT ROW_NUMBER() OVER (ORDER BY aid) AS r_no, aid INTO #t_aid FROM (SELECT DISTINCT aid FROM #t_o) T
	
	WHILE @run_aid <= (SELECT COUNT(1) FROM #t_aid)
	BEGIN
		SELECT @aid = aid FROM #t_aid WHERE r_no  = @run_aid

		WHILE @run <= (SELECT COUNT(1) FROM #t_o WHERE aid = @aid)
		BEGIN

			UPDATE A SET a.already_calc = 0 FROM #t_o A WHERE A.aid = @aid AND rno_nw = @run AND A.already_calc IS NULL

			UPDATE A SET 
				A.already_calc = 1
			FROM #t_o A
				INNER JOIN #t_o B
					ON B.aid = A.aid
					AND B.rno = A.t2_rno
					AND B.rno_nw = @run
			WHERE A.aid = @aid
			AND A.already_calc IS NULL

			SELECT @run = @run + 1
		END
		
		SELECT @run_aid = @run_aid + 1
	END

	SELECT 
		aid, DATEDIFF(MI,MIN(sdate), MAX(edate)) AS total_mins, NULL AS overlap_mins, NULL AS non_overlap_mins, NULL AS idle_mins
	INTO #to_f
	FROM #t	
	GROUP BY aid

	SELECT * FROM #t_o

	UPDATE A SET 
		A.overlap_mins = B.overlap_mins, a.non_overlap_mins = A.total_mins - B.overlap_mins
	FROM #to_f A
		INNER JOIN ( SELECT aid, SUM(overlap_mins) as overlap_mins FROM (SELECT aid, rno, min(overlap_mins) as overlap_mins FROM #t_o 
					 WHERE already_calc = 0 GROUP BY aid, rno) A GROUP BY aid ) B
			ON B.aid = A.aid

	SELECT * FROM #to_f

	/*

	SET NOCOUNT ON

drop table if exists #t

create table #t(rno int, aid int, sdate datetime, edate datetime, overlap_mins INT)

insert into #t (rno, aid, sdate, edate, overlap_mins)
select 1,1,'2021-01-01 08:00:00','2021-01-01 08:05:00',0 UNION ALL
select 2,1,'2021-01-01 08:05:01','2021-01-01 08:07:00',0 UNION ALL
select 3,1,'2021-01-01 08:06:00','2021-01-01 08:10:00',0 UNION ALL
select 4,1,'2021-01-01 08:07:00','2021-01-01 08:09:00',0 UNION ALL
select 5,1,'2021-01-01 08:08:00','2021-01-01 08:15:00',0

select * from #t

DECLARE @run INT = 1, @rno INT, @aid INT, @sdate DATETIME, @edate DATETIME, @aid_run INT = 1, @sdate_i DATETIME, @edate_i DATETIME

WHILE @run  <= (SELECT COUNT(1) FROM #t)
BEGIN
	SELECT
		@rno = rno, @aid = aid, @sdate = sdate, @edate = edate
	FROM #t 
	WHERE rno = @run

	PRINT CONCAT('@rno - ',@rno,' / @sdate - ',@sdate,' / @edate - ',@edate)
	
	SELECT ROW_NUMBER() over (order by rno, sdate) as aid_rno, * INTO #tl FROM #t WHERE aid = @aid AND @sdate BETWEEN sdate AND edate AND rno <> @rno

	--SELECT @run,@sdate,'outer',* FROm #tl

	WHILE @aid_run <= (SELECT COUNT(1) FROM #tl)
	BEGIN
		SELECT @sdate_i = sdate, @edate_i = edate FROM #tl WHERE aid_rno = @aid_run

		--SELECT DATEDIFF(MI,@sdate,@edate_i) 

		SELECT @run,@sdate,@edate_i,'outer',* FROm #tl

		UPDATE t set t.overlap_mins = DATEDIFF(MI,@sdate,@edate_i) FROM #t t WHERE rno = @rno and t.overlap_mins = 0

		SELECT @aid_run = @aid_run  + 1
	END

	DROP TABLE #tl

	SELECT @run = @run + 1, @aid_run = 1, @sdate = NULL

END

DROP TABLE IF EXISTS #t_final

SELECT 
	aid, DATEDIFF(MI,MIN(sdate), MAX(edate)) AS total_mins, SUM(overlap_mins) AS overlap_mins, (DATEDIFF(MI,MIN(sdate)
	, MAX(edate))) - SUM(overlap_mins) AS non_overlap_mins, NULL AS idle_mins
INTO #t_final
FROM #t	
GROUP BY aid

SELECT * FROm #t
SELECT * FROm #t_final

*/

END
GO
/****** Object:  StoredProcedure [dbo].[sp_change_image_url]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROC [dbo].[sp_change_image_url]
AS
BEGIN

UPDATE dbo.tblstoreoffer SET image_url = 'https://d2so8w89vve7sn.cloudfront.net/app/assets/images/offer/' 
WHERE image_url = 'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/app/assets/images/offer/'
--SELECT DISTINCT image_url FROM dbo.tblstoreoffer


UPDATE dbo.tblstore SET image_url = 'https://d2so8w89vve7sn.cloudfront.net/app/assets/images/store/' 
WHERE image_url = 'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/app/assets/images/store/'
--SELECT DISTINCT image_url FROM dbo.tblstore

UPDATE dbo.tblstorecampaign SET image_url = 'https://d2so8w89vve7sn.cloudfront.net/app/assets/images/campaign/' 
WHERE image_url = 'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/app/assets/images/campaign/'

--SELECT DISTINCT image_url FROM dbo.tblstorecampaign
END
GO
/****** Object:  StoredProcedure [dbo].[sp_deny_delete_to_tables]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_deny_delete_to_tables]
(
	@username VARCHAR(500)
)
AS
BEGIN

	DECLARE @STRSQL NVARCHAR(MAX)

	SET @USERNAME='[' + @username + '] '
	SET @STRSQL=''

	select @STRSQL+=CHAR(13)+'DENY DELETE ON ['+ s.name+'].['+obj.name+'] TO'+@USERNAME+';'
	from
		sys.all_objects as obj
	inner join
		sys.schemas s ON obj.schema_id = s.schema_id
	where obj.type in ('U')
	AND s.NAME NOT IN ('SYS','INFORMATION_SCHEMA')

	select @STRSQL

	EXEC SP_EXECUTESQL @STRSQL

 END
GO
/****** Object:  StoredProcedure [dbo].[sp_edit_user_email_id]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_edit_user_email_id]
(
	 @user_guid VARCHAR(100)
	,@user_email_id	VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	DECLARE 
		 @currrent_dts DATETIME = GETDATE()
		,@currrent_dts_utc DATETIME = GETUTCDATE()
		,@user_email_id_cur VARCHAR(100)

	--get the current record
	SELECT
		 @user_email_id_cur = USR.user_email_id
	FROM dbo.tbluser USR (NOLOCK)
	WHERE USR.user_guid = @user_guid

	IF (SELECT user_guid FROM dbo.tbluser USR (NOLOCK) WHERE USR.user_email_id = @user_email_id) <> @user_guid
	BEGIN
		RAISERROR('Email(%s) is already being used',16,1,@user_email_id)
		RETURN
	END

	IF @user_email_id_cur <> @user_email_id--if email id is changed, capture that change in history table
	BEGIN
		INSERT INTO dbo.tbluser_history
		(
			 user_guid
			,user_email_id
			,createddatetime
			,createddatetimeutc
		)
		SELECT
			 @user_guid
			,@user_email_id_cur
			,@currrent_dts
			,@currrent_dts_utc
	END

	UPDATE USR SET
		 USR.user_email_id = @user_email_id
		,USR.updateddatetime = @currrent_dts
		,USR.updateddatetimeutc = @currrent_dts_utc
		,USR.timestamp_cnt = ISNULL(USR.timestamp_cnt,0) + 1
	FROM dbo.tbluser USR
	WHERE USR.user_guid = @user_guid

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_edit_user_myfavorite]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_edit_user_myfavorite]
(
	 @user_guid VARCHAR(100)
	,@store_mdid VARCHAR(100)
	,@active_flag bit
)
AS
BEGIN

SET NOCOUNT ON

	IF NOT EXISTS (SELECT 1 FROM dbo.tbluserfavoritestore (NOLOCK) WHERE store_mdid = @store_mdid AND user_guid = @user_guid)
	BEGIN
		DECLARE @guid VARCHAR(100) = NEWID()
		
		INSERT INTO dbo.tbluserfavoritestore (userfavoritestore_guid, store_mdid, user_guid, active_flag, createddatetime, createddatetimeutc)
		SELECT @guid, @store_mdid, @user_guid, @active_flag, GETDATE(), GETUTCDATE()
	END
	BEGIN
		UPDATE FAV SET
			FAV.active_flag = @active_flag
			,FAV.updateddatetime = GETDATE()
			,FAV.updateddatetimeutc = GETUTCDATE()
		FROM dbo.tbluserfavoritestore FAV
		WHERE FAV.store_mdid = @store_mdid
		AND FAV.user_guid = @user_guid
	END

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_edit_user_password]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_edit_user_password]
(
	 @user_guid	VARCHAR(100)
	,@user_pwd VARCHAR(200)
)
AS
BEGIN

SET NOCOUNT ON

	UPDATE USR SET
		 USR.user_pwd = @user_pwd
		,USR.updateddatetime = GETDATE()
		,USR.updateddatetimeutc = GETUTCDATE()
	FROM dbo.tbluser USR
	WHERE user_guid = @user_guid

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_edit_user_profile]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_edit_user_profile]
(
	 @user_guid VARCHAR(100)
	,@user_email_id	VARCHAR(100)
	,@user_first_name VARCHAR(100)
	,@user_last_name VARCHAR(100)
	,@phone_number VARCHAR(15)
	,@address_1 VARCHAR(50)
	,@address_2 VARCHAR(250)
	,@address_3 VARCHAR(250)
	,@city_name	VARCHAR(100)
	,@state_code VARCHAR(100)
	,@state_name VARCHAR(100)
	,@country_name VARCHAR(100)
	,@zip_code VARCHAR(10)
	
)
AS
BEGIN

SET NOCOUNT ON

	DECLARE 
		 @currrent_dts DATETIME = GETDATE()
		,@currrent_dts_utc DATETIME = GETUTCDATE()
		,@user_email_id_cur VARCHAR(100)
		,@phone_number_cur VARCHAR(15)

	--get the current record
	SELECT
		 @user_email_id_cur = USR.user_email_id
		,@phone_number_cur = USR.phone_number
	FROM dbo.tbluser USR (NOLOCK)
	WHERE USR.user_guid = @user_guid

	IF (SELECT user_guid FROM dbo.tbluser USR (NOLOCK) WHERE USR.user_email_id = @user_email_id) <> @user_guid
	BEGIN
		RAISERROR('Email(%s) is already being used',16,1,@user_email_id)
		RETURN
	END

	IF (SELECT user_guid FROM dbo.tbluser USR (NOLOCK) WHERE USR.phone_number = @phone_number) <> @user_guid
	BEGIN
		RAISERROR('Phone Number(%s) is already being used',16,1,@phone_number)
		RETURN
	END

	IF @user_email_id_cur <> @user_email_id OR @phone_number_cur <> @phone_number --if either of these changes, capture that change in history table
	BEGIN
		INSERT INTO dbo.tbluser_history
		(
			 user_guid
			,user_email_id
			,phone_number
			,createddatetime
			,createddatetimeutc
		)
		SELECT
			 @user_guid
			,@user_email_id_cur
			,@phone_number_cur
			,@currrent_dts
			,@currrent_dts_utc
	END

	UPDATE USR SET
		 USR.user_email_id = @user_email_id
		,USR.user_first_name = @user_first_name
		,USR.user_last_name = @user_last_name
		,USR.phone_number = @phone_number 
		,USR.updateddatetime = @currrent_dts
		,USR.updateddatetimeutc = @currrent_dts_utc
		,USR.timestamp_cnt = ISNULL(USR.timestamp_cnt,0) + 1
	FROM dbo.tbluser USR
	WHERE USR.user_guid = @user_guid

	UPDATE ADR SET
		 ADR.address_1 = @address_1
		,ADR.address_2 = @address_2
		,ADR.address_3 = @address_3
		,ADR.city_name = @city_name
		,ADR.state_code = @state_code
		,ADR.state_name = @state_name
		,ADR.country_name = @country_name
		,ADR.zip_code = @zip_code
		,ADR.updateddatetime = @currrent_dts
		,ADR.updateddatetimeutc = @currrent_dts_utc
		,ADR.timestamp_cnt = ISNULL(ADR.timestamp_cnt,0) + 1
	FROM dbo.tbluseraddress ADR
	WHERE ADR.user_guid = @user_guid

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_find_idletime_15minsinterval]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--idle Time
CREATE OR ALTER PROC [dbo].[sp_find_idletime_15minsinterval]
AS
BEGIN

	create table #time(aid int,sequence int)

	insert into #time(aid,sequence) values (101,1)
	insert into #time(aid,sequence) values (101,2)
	insert into #time(aid,sequence) values (101,3)
	insert into #time(aid,sequence) values (101,4)
	insert into #time(aid,sequence) values (101,5)
	insert into #time(aid,sequence) values (101,6)
	insert into #time(aid,sequence) values (101,7)
	insert into #time(aid,sequence) values (101,8)
	insert into #time(aid,sequence) values (101,9)
	insert into #time(aid,sequence) values (101,10)
	insert into #time(aid,sequence) values (101,11)
	insert into #time(aid,sequence) values (101,12)
	insert into #time(aid,sequence) values (101,13)
	insert into #time(aid,sequence) values (101,14)
	insert into #time(aid,sequence) values (101,15)

	
	insert into #time(aid,sequence) values (102,1)
	insert into #time(aid,sequence) values (102,2)
	insert into #time(aid,sequence) values (102,3)
	insert into #time(aid,sequence) values (102,4)
	insert into #time(aid,sequence) values (102,5)
	insert into #time(aid,sequence) values (102,6)
	insert into #time(aid,sequence) values (102,7)
	insert into #time(aid,sequence) values (102,8)
	insert into #time(aid,sequence) values (102,9)
	insert into #time(aid,sequence) values (102,10)
	insert into #time(aid,sequence) values (102,11)
	insert into #time(aid,sequence) values (102,12)
	insert into #time(aid,sequence) values (102,13)
	insert into #time(aid,sequence) values (102,14)
	insert into #time(aid,sequence) values (102,15)


	drop table if exists #cht

	create table #cht(cid int, aid int, sdate datetime, edate datetime)

	insert into #cht
	select 1,101,'2021-01-01 08:00:00','2021-01-01 08:05:00' UNION ALL  
	select 2,101,'2021-01-01 08:05:00','2021-01-01 08:07:00' UNION ALL
	select 2,101,'2021-01-01 08:06:00','2021-01-01 08:10:00' UNION ALL
	select 4,101,'2021-01-01 08:07:00','2021-01-01 08:12:00' UNION ALL
	select 5,101,'2021-01-01 08:07:00','2021-01-01 08:15:00' UNION ALL

	select 1,102,'2021-01-01 08:00:00','2021-01-01 08:05:00' UNION ALL
	select 5,102,'2021-01-01 08:08:00','2021-01-01 08:15:00';

	--overlap time
	WITH CT
	AS
	(
		SELECT		#cht.aid, #time.sequence 
		from		#cht 
		LEFT join	#time 
		ON			#cht.aid = #time.aid
		AND			#time.sequence > DATEPART(MINUTE,#cht.sdate) AND #time.sequence <= DATEPART(MINUTE,#cht.edate) 
	)
	SELECT ct.aid ,ct.sequence , COUNT(1) 'overlap' into #stg1
	FROM CT
	GROUP BY  ct.aid , ct.sequence  ;

	--idle time
	WITH CT
	AS
	(
	SELECT		DISTINCT #cht.aid, #time.sequence 
	from		#cht 
	LEFT join	#time 
	ON			#cht.aid = #time.aid
	AND			#time.sequence > DATEPART(MINUTE,#cht.sdate) AND #time.sequence <= DATEPART(MINUTE,#cht.edate) 

	)
	SELECT ct.aid ,15 as 'interval', COUNT(1) as 'chat_assigned_mins', 15-COUNT(1)  as 'idle_mins'  into #stg2
	FROM CT
	GROUP BY  ct.aid;	


	SELECT	#stg2.aid											,
			#stg2.interval										, 
			#stg2.chat_assigned_mins							, 
			#stg2.idle_mins										,
			tmp.non_overlap_mins												,	 
			#stg2.chat_assigned_mins - tmp.non_overlap_mins as 'overlap_mins'		 
	FROM	#stg2 LEFT JOIN (select aid,count(1) as 'non_overlap_mins' from #stg1 WHERE overlap = 1 group by aid) tmp
	ON		#stg2.aid = tmp.aid

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_allbrandscashbackdeals]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_allbrandscashbackdeals]
AS
BEGIN

SET NOCOUNT ON

	SELECT		STO.store_mdid			AS 	store_mdid			,
				STO.store_mdid			AS 	storecampaign_guid	,
				STO.store_name			AS	store_name			,
				STO.store_mdname		as	store_mdname		,
				STO.image_url			AS	image_url		,
				STO.logo_small_name	AS	image_name		,
				CASE 	WHEN CAP.comm_calc_type = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart')
						THEN CONCAT('Upto </br>',' ',floor(CAP.max_comm_payout),'% Rewards')
						WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT('Upto </br>',' ',floor(CAP.max_comm_payout),'% Cash Back')
						
						WHEN CAP.comm_calc_type = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart') 
						THEN CONCAT('Upto </br>','' , N'₹',' ',floor(CAP.max_comm_payout),' ', 'Rewards')  
						WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT('Upto </br>','' , N'₹',' ',floor(CAP.max_comm_payout),' ', 'Cash Back')  
				END	AS 'cash_back_desc'
	FROM 		tblstore					STO
	INNER JOIN 	vw_storecampaignmaxpayout	CAP
	ON			STO.store_mdid		=	CAP.store_mdid
	AND			STO.active_flag		=	1;

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_allpopulardeals_deprecate]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_allpopulardeals_deprecate]
AS
BEGIN

SET NOCOUNT ON

SELECT			STO.store_mdid		as	store_mdid			,
				STO.store_mdid		as 	storecampaign_guid	,
				STO.store_name		as	store_name			,
                STO.store_mdname	as	store_mdname		,
				storeoffer_guid		as	storeoffer_guid		,
				offer_title			as	offer_title			,	
        		CASE 	WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT('Up to',' ',floor(CAP.max_comm_payout),'% Cash Back')  
						WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT('Up to',' ' ,N'₹','',floor(CAP.max_comm_payout),' ', 'Cash Back')  
				END	AS 'cash_back_desc'													,
				CONVERT(VARCHAR(10),offer_end_date,105)			as	offer_end_date		,
				offer_coupon_code 	as 	offer_coupon_code	,
                STO.image_url		as	image_url			,
                STO.logo_large_name	as  image_name			
	FROM 		dbo.tblstoreoffer	OFR	 (NOLOCK)
    INNER JOIN 	dbo.tblstore 		STO  (NOLOCK)
    ON 			OFR.store_mdid		=	STO.store_mdid
    AND			OFR.active_flag		=	1
    AND			STO.active_flag		=	1
    AND         OFR.offer_end_date >= CONVERT(DATE,GETDATE())
    INNER JOIN 	vw_storecampaignmaxpayout	CAP
	ON			STO.store_mdid		=	CAP.store_mdid;

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_allstoresbycategory]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_allstoresbycategory]
(
	@filter VARCHAR(200) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	IF ISNULL(@filter,'') = ''
	BEGIN 
		SELECT		
--					'fa fa-mobile fa-lg'			as image_url	,
					storetype_icon_url				as image_url	,
					storetype_icon_name				as image_name	,
					storetype						as store_type	,
					store_name						as store_name	,
					store_mdname					as store_mdname ,
					ISNULL(storetype_total_active_campaign,0) + ISNULL(storetype_total_active_offer,0) as 'total_offer'
		FROM		dbo.vw_store_category_offer_info
		WHERE		store_store_type_unique_row = 1
		AND			storetype IS NOT NULL 
		ORDER BY	storetype
	END
	ELSE
	BEGIN
		SELECT		
--					'fa fa-mobile fa-lg'			as image_url	,
					storetype_icon_url				as image_url	,
					storetype_icon_name				as image_name	,
					storetype						as store_type	,
					store_name						as store_name	,
					store_mdname					as store_mdname ,
					ISNULL(storetype_total_active_campaign,0) + ISNULL(storetype_total_active_offer,0) as 'total_offer'
		FROM		dbo.vw_store_category_offer_info
		WHERE		store_store_type_unique_row = 1
		AND			storetype IS NOT NULL 
		AND         storetype IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))
		ORDER BY	storetype
	END

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_api_variable]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_api_variable]

AS
BEGIN

Declare @Object as Int;
Declare @ResponseText as Varchar(8000);


Exec sp_OACreate 'MSXML2.XMLHTTP', @Object OUT;
Exec sp_OAMethod @Object, 'open', NULL, 'get',
                 'https://fastsms.fitnesshunt.in/api/v1/send-sms?api-key=3XxTE8G3wSj7ipQB1bRsIq684tPAQVGVRuV6ye8L&sender-id=HASHFT&sms-type=1&mobile=9789246038&te_id=1207161561495975276&message=Welcome', 
                 'false'
Exec sp_OAMethod @Object, 'send'
Exec sp_OAMethod @Object, 'responseText', @ResponseText OUTPUT

Select  @ResponseText [Id]

Exec sp_OADestroy @Object

END


--EXEC sp_get_api_variable
GO
/****** Object:  StoredProcedure [dbo].[sp_get_brandsdetails]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @row_count inT
	EXEC [dbo].[sp_get_brandsdetails] 'Popular','',1,10,@row_count OUTPUT
	SELECT @row_count  '@row_count'
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_get_brandsdetails]
(
	 @section		VARCHAR(10) = 'Popular'
	,@filter		VARCHAR(200) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	--temp table
	DROP TABLE IF exists tempdb..#tmp_store

	CREATE TABLE #tmp_store 
	(
		r_no INT, store_mdid VARCHAR(100), storecampaign_guid VARCHAR(100), store_name VARCHAR(500), store_mdname VARCHAR(500), image_url VARCHAR(1000), 
		image_name VARCHAR(100), store_type VARCHAR(100), cash_back_desc VARCHAR(1000), total_coupons VARCHAR(30), total_offers VARCHAR(30)
	)
	
	IF @section = 'Popular'
	BEGIN
		INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
		SELECT  TOP 14
				ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
				STO.store_mdid					AS 	store_mdid				,
				STO.store_mdid					AS 	storecampaign_guid		,
				STO.store_name					AS	store_name				,
				STO.store_mdname				AS	store_mdname			,
				STO.image_url					AS	image_url				,
				STO.logo_small_name			AS	image_name				,
				STO.storetype					AS	store_type				,
				CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
				CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('', STO.store_max_cash_back_desc) ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
				CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
		FROM	dbo.vw_store_category_offer_info STO
--		OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
		WHERE	STO.store_unique_row		= 1
		AND		STO.campaign_active_flag	= 1
		ORDER BY is_top_brand ASC

		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN

		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
			SELECT	ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
					STO.store_mdid					AS 	store_mdid				,
					STO.store_mdid					AS 	storecampaign_guid		,
					STO.store_name					AS	store_name				,
					STO.store_mdname				AS	store_mdname			,
					STO.image_url					AS	image_url				,
					STO.logo_small_name			AS	image_name				,
					STO.storetype					AS  store_type				,
					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
					CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('',  STO.store_max_cash_back_desc) ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
					CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
			FROM	dbo.vw_store_category_offer_info STO
--			OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
			WHERE	STO.store_unique_row		= 1
--			AND		STO.is_top_brand			= 1
			AND		STO.campaign_active_flag	= 1
			ORDER BY is_top_brand ASC

			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN
			INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
			SELECT	ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
					STO.store_mdid					AS 	store_mdid				,
					STO.store_mdid					AS 	storecampaign_guid		,
					STO.store_name					AS	store_name				,
					STO.store_mdname				AS	store_mdname			,
					STO.image_url					AS	image_url				,
					STO.logo_small_name			AS	image_name				,
					STO.storetype					AS  store_type				,
					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
					CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('',  STO.store_max_cash_back_desc) ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
					CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
			FROM	dbo.vw_store_category_offer_info STO
--			OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
			WHERE	STO.store_store_type_unique_row		= 1
--			AND		STO.is_top_brand					= 1
			AND		STO.campaign_active_flag			= 1
			AND     storetype IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))
			ORDER BY is_top_brand ASC

			SELECT @row_count = @@ROWCOUNT
		END
	END

	--final output
	SELECT
		 r_no
		,store_mdid
		,storecampaign_guid
		,store_name
		,store_mdname
		,image_url
		,image_name
		,store_type
		,cash_back_desc
		,total_coupons
		,total_Offers
	FROM #tmp_store A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_category_forfilter]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


--EXEC [sp_get_category_forfilter] 'navimumbai'
CREATE OR ALTER PROC [dbo].[sp_get_category_forfilter]
(
	@page_name VARCHAR(50) = null
)
AS
BEGIN

		IF(@page_name is null)
		BEGIN
				SELECT	DISTINCT 
						store_type_lkupmdid				AS	category_type_lkupmdid,
						storetype						AS	category	,
						storetype_total_active_store	AS	total_count
				FROM	[dbo].[vw_store_category_offer_info]
				WHERE	store_store_type_unique_row		= 1 
				AND		storetype_total_active_store	> 0 
				AND		storetype IS NOT NULL 
				AND		storetype <> 'Others'
		END
		ELSE
		BEGIN

				SELECT DISTINCT 
						store_type_lkupmdid,
						store_type,
						store_campaign_offer_guid INTO #TEM_TABLE
				FROM vw_city_deals 
				WHERE store_type IS NOT NULL and offer_campaign_city_mdname=@page_name
				--city_name = (SELECT TOP 1 * FROM STRING_SPLIT(@page_name,'.'))

				SELECT 
					store_type_lkupmdid		AS category_type_lkupmdid,
					store_type				AS category,
					COUNT(store_type)		AS total_count
					FROM #TEM_TABLE 
					GROUP BY store_type_lkupmdid,store_type 
					ORDER BY store_type ASC
		
				DROP TABLE #TEM_TABLE

		END
END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_category_forfilter_backup_02122021]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER PROC [dbo].[sp_get_category_forfilter_backup_02122021]
(
	@page_name VARCHAR(50) = null
)
AS
BEGIN

		SELECT	DISTINCT 
				store_type_lkupmdid				AS	category_type_lkupmdid,
				storetype						AS	category	,
				storetype_total_active_store	AS	total_count
		FROM	[dbo].[vw_store_category_offer_info]
		WHERE	store_store_type_unique_row		= 1 
		AND		storetype_total_active_store	> 0 
		AND		storetype IS NOT NULL 
		AND		storetype <> 'Others'

		--SELECT	lkuplist_mdid	as	category_type_lkupmdid ,
		--		lkuplist_name 	as	category			,
		--		10 as total_count
		--FROM 	dbo.tbllkuplist 
		--WHERE 	lkupgroupcode_mdid = '0x10C787DBC0D4F155372BFD084183D755' 
		----		AND lkuplist_name IN ('Electronics', 'Mobile', 'Beauty' , 'Finance', 'Kids', 'Travel', 'Health' , 'Food' , 'Recharge' , 'Grocery' , 'Gifts')
		--ORDER BY  lkuplist_name;

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_citydetails]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*
	DECLARE @row_count inT
	EXEC [dbo].[sp_get_citydetails] 'All','',1,100,@row_count OUTPUT
	SELECT @row_count  '@row_count'
*/
CREATE OR ALTER PROC [dbo].[sp_get_citydetails]
(
	 @section		VARCHAR(10) = 'Popular'
	,@filter		VARCHAR(200) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	--temp table
	DROP TABLE IF exists tempdb.#tmp_city_details

	CREATE TABLE #tmp_city_details 
	(
	  storecity_name VARCHAR(max),  campaign_offer_coupon_code VARCHAR(max), store_campaign_offer_guid VARCHAR(max)
	)

	INSERT INTO #tmp_city_details (storecity_name, store_campaign_offer_guid,campaign_offer_coupon_code)
	SELECT DISTINCT
				city_name,
				store_campaign_offer_guid,
				NULLIF(campaign_offer_coupon_code, '') campaign_offer_coupon_code 
	FROM dbo.vw_city_deals 
	GROUP BY city_name,store_campaign_offer_guid,campaign_offer_coupon_code
	HAVING city_name IS NOT NULL  ORDER BY city_name
	
	

	SELECT
		ROW_NUMBER() OVER (ORDER BY storecity_name) AS r_no,
		storecity_name,
		REPLACE(LOWER(storecity_name),' ','') storecity_mdname,
		CONCAT (COUNT(store_campaign_offer_guid),' Deals') total_offers,
		CONCAT(COUNT(campaign_offer_coupon_code),' Coupons') total_coupons
	FROM #tmp_city_details  
	GROUP BY storecity_name
	ORDER BY storecity_name ASC

	SELECT @row_count = @@ROWCOUNT

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_citydetails_backup29112021]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
	DECLARE @row_count inT
	EXEC [dbo].[sp_get_citydetails_backup29112021] 'All','',1,10,@row_count OUTPUT
	SELECT @row_count  '@row_count'
*/
CREATE OR ALTER PROC [dbo].[sp_get_citydetails_backup29112021]
(
	 @section		VARCHAR(10) = 'Popular'
	,@filter		VARCHAR(200) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	--temp table
	DROP TABLE IF exists tempdb.#tmp_city_details

	CREATE TABLE #tmp_city_details 
	(
		r_no INT, storecity_mdid VARCHAR(100), storecity_name VARCHAR(100), storecity_mdname VARCHAR(500), total_coupons VARCHAR(30), total_offers VARCHAR(30)
	)

	IF @section = 'Popular'
	BEGIN
		INSERT INTO #tmp_city_details (r_no, storecity_mdid, storecity_name, storecity_mdname, total_coupons, total_offers)
		SELECT	TOP 7 ROW_NUMBER() OVER (ORDER BY campaign_actual_city_name) AS r_no,
				campaign_city_mdid				AS 'storecity_mdid'	,
				campaign_actual_city_name		AS 'storcity_name'	,
				campaign_actual_city_mdname		AS 'storecity_mdname' ,
				CONCAT(0, ' Coupons')	AS 'total_coupons',
				CONCAT(ISNULL(city_total_campaign,0) + ISNULL(city_total_offer,0), ' Deals')	AS 'total_offers'
		FROM dbo.vw_store_category_offer_info
		WHERE city_unique_row = 1
		AND	  campaign_actual_city_mdname <> '' AND campaign_actual_city_mdname IS NOT NULL AND campaign_actual_city_mdname NOT LIKE '%All%'	  	

		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN

		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_city_details (r_no, storecity_mdid, storecity_name, storecity_mdname, total_coupons, total_offers)
			SELECT
				ROW_NUMBER() OVER (ORDER BY city_name) AS r_no,
				campaign_city_mdid				AS 'storecity_mdid'	,
				campaign_actual_city_name		AS 'storcity_name'	,
				campaign_actual_city_mdname		AS 'storecity_mdname' ,
				CONCAT(0, ' Coupons')	AS 'total_coupons',
				CONCAT(ISNULL(city_total_campaign,0) + ISNULL(city_total_offer,0), ' Deals')	AS 'total_offers'
		FROM dbo.vw_store_category_offer_info
		WHERE city_unique_row = 1
		AND	  campaign_actual_city_mdname <> '' AND campaign_actual_city_mdname IS NOT NULL AND campaign_actual_city_mdname NOT LIKE '%All%'	  	

			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN

			INSERT INTO #tmp_city_details (r_no, storecity_mdid, storecity_name, storecity_mdname, total_coupons, total_offers)
			SELECT
				ROW_NUMBER() OVER (ORDER BY city_name) AS r_no,
				campaign_city_mdid				AS 'storecity_mdid'	,
				campaign_actual_city_name		AS 'storcity_name'	,
				campaign_actual_city_mdname		AS 'storecity_mdname' ,
				CONCAT(0, ' Coupons')	AS 'total_coupons',
				CONCAT(ISNULL(city_total_campaign,0) + ISNULL(city_total_offer,0), ' Deals')	AS 'total_offers'
			FROM dbo.vw_store_category_offer_info
			WHERE city_unique_row = 1
			AND	  campaign_actual_city_mdname <> '' AND campaign_actual_city_mdname IS NOT NULL AND campaign_actual_city_mdname NOT LIKE '%All%'	  	

			SELECT @row_count = @@ROWCOUNT
		END
	END

	--final output
	SELECT
		  r_no
		 ,storecity_mdid
		 ,storecity_name
		 ,storecity_mdname
		 ,total_coupons
		 ,total_offers
	FROM #tmp_city_details A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_dynamic_banners]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE OR ALTER PROC [dbo].[sp_get_dynamic_banners]
(
	 @page_name			VARCHAR(50) = NULL
	,@banner_position	VARCHAR(50) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	/******************Change Logs**************************/
	/**22:Jul:2021 Narendar Initial step to get the dynamic banners **/

	SELECT
		 page_nm
		,banner_position
		,size
		,image_name
		,image_url
		, dealtype
		,dealtype_guid 
		,alter_image_name
		,affiliate_url
		,store_mdid
		,storecampaign_guid
		,store_mdname
		,store_name
	FROM
	(
		--SELECT 
		--	 ROW_NUMBER() OVER (ORDER BY NEWID()) AS Rn 
		--	,'stores' AS page_nm
		--	,'Main' AS banner_position
		--	,'776x225' AS size
		--	,OFR.image_url AS image_url
		--	,coalesce(OFR.banner_1, STO.logo_small_name) AS image_name
		--	,STO.Store_name AS alter_image_name
		--	,OFR.affiliate_url AS affiliate_url
		--	,OFR.offer_end_date
		--	,STO.store_mdid
		--	,STO.store_mdid AS storecampaign_guid
		--	,STO.store_mdname
		--	,store_name
		--FROM dbo.tblStore STO (NOLOCK)
		--	INNER JOIN dbo.tblstoreoffer OFR (NOLOCK)
		--		ON STO.store_mdid = OFR.store_mdid
		--		AND STO.active_flag = 1
		--WHERE banner_1 IS NOT NULL
		--AND CONVERT(DATE,GETDATE()) BETWEEN OFR.offer_start_date AND OFR.offer_end_date 

	 SELECT		ROW_NUMBER() OVER (ORDER BY NEWID()) AS Rn 
				,'stores' AS page_nm
				,'Main' AS banner_position
				,'776x225' AS size
				,'offer' as dealtype
				,STO.storeoffer_guid as dealtype_guid 
				,COALESCE(STO.offer_image_url, STO.image_url) AS image_url
				,COALESCE(STO.offer_banner_1, STO.logo_small_name) AS image_name
				,STO.store_name				AS	alter_image_name			
				,STO.offer_affiliate_url AS affiliate_url
				,CONVERT(VARCHAR(10),STO.offer_end_date,105) as	offer_end_date
				,STO.store_mdid				as	store_mdid			
				,STO.store_mdid				as 	storecampaign_guid
				,STO.store_mdname			as	store_mdname
				,STO.storeoffer_guid		as	storeoffer_guid
				,STO.store_name				as	store_name
				,CONCAT(STO.offer_title , ' + ' , COALESCE(STO.store_offer_max_cash_back_desc, STO.store_max_cash_back_desc)) 	as	offer_title	
        		,COALESCE(STO.store_offer_max_cash_back_desc ,STO.store_max_cash_back_desc)	AS  'cash_back_desc'
				,STO.offer_coupon_code 	as 	offer_coupon_code
				,STO.logo_large_name	as  banner_small_name		
	FROM 		[dbo].[vw_store_category_offer_info] STO
	WHERE		store_offer_unique_row = 1

	)A 
	Where Rn <= 3

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_dynamic_banners_bkp]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE OR ALTER PROC [dbo].[sp_get_dynamic_banners_bkp]
(
@page_name VARCHAR(50) = null,
@banner_position VARCHAR(50) = null
)
AS
BEGIN

SET NOCOUNT ON
	SELECT
		 'stores' AS page_nm
		,'Main' AS banner_position
		,'776x225' AS size
		,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/app/assets/images/store/' AS image_url
		,'bookvip3_small.png' AS image_name
		,'BookVIP3' AS alter_image_name
		,'https://linksredirect.com/?cid=76556&source=linkkit&url=https%3a%2f%2fwww.bookvip.com%2f' AS affilate_url
union all
SELECT
		 'stores' AS page_nm
		,'Main' AS banner_position
		,'776x225' AS size
		,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/app/assets/images/store/' AS image_url
		,'vistaprint_small.png' AS image_name
		,'Vista Print' AS alter_image_name
		,'https://linksredirect.com/?cid=76556&source=linkkit&url=https%3a%2f%2fwww.bookvip.com%2f' AS affilate_url

union all
SELECT
		 'stores' AS page_nm
		,'Main' AS banner_position
		,'776x225' AS size
		,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/app/assets/images/store/' AS image_url
		,'amazonindia_small.png' AS image_name
		,'Amazon India' AS alter_image_name
		,'https://linksredirect.com/?cid=76556&source=linkkit&url=https%3a%2f%2fwww.bookvip.com%2f' AS affilate_url

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_dynamic_banners_bkp05112021]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE OR ALTER PROC [dbo].[sp_get_dynamic_banners_bkp05112021]
(
	 @page_name			VARCHAR(50) = NULL
	,@banner_position	VARCHAR(50) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	/******************Change Logs**************************/
	/**22:Jul:2021 Narendar Initial step to get the dynamic banners **/

	SELECT
		 page_nm
		,banner_position
		,size
		,image_name
		,image_url
		, dealtype
		,dealtype_guid 
		,alter_image_name
		,affiliate_url
		,store_mdid
		,storecampaign_guid
		,store_mdname
		,store_name
	FROM
	(
		--SELECT 
		--	 ROW_NUMBER() OVER (ORDER BY NEWID()) AS Rn 
		--	,'stores' AS page_nm
		--	,'Main' AS banner_position
		--	,'776x225' AS size
		--	,OFR.image_url AS image_url
		--	,coalesce(OFR.banner_1, STO.logo_small_name) AS image_name
		--	,STO.Store_name AS alter_image_name
		--	,OFR.affiliate_url AS affiliate_url
		--	,OFR.offer_end_date
		--	,STO.store_mdid
		--	,STO.store_mdid AS storecampaign_guid
		--	,STO.store_mdname
		--	,store_name
		--FROM dbo.tblStore STO (NOLOCK)
		--	INNER JOIN dbo.tblstoreoffer OFR (NOLOCK)
		--		ON STO.store_mdid = OFR.store_mdid
		--		AND STO.active_flag = 1
		--WHERE banner_1 IS NOT NULL
		--AND CONVERT(DATE,GETDATE()) BETWEEN OFR.offer_start_date AND OFR.offer_end_date 

	 SELECT		ROW_NUMBER() OVER (ORDER BY NEWID()) AS Rn 
				,'stores' AS page_nm
				,'Main' AS banner_position
				,'776x225' AS size
				,'offer' as dealtype
				,STO.storeoffer_guid as dealtype_guid 
				,COALESCE(STO.offer_image_url, STO.image_url) AS image_url
				,COALESCE(STO.offer_banner_1, STO.logo_small_name) AS image_name
				,STO.store_name				AS	alter_image_name			
				,STO.offer_affiliate_url AS affiliate_url
				,CONVERT(VARCHAR(10),STO.offer_end_date,105) as	offer_end_date
				,STO.store_mdid				as	store_mdid			
				,STO.store_mdid				as 	storecampaign_guid
				,STO.store_mdname			as	store_mdname
				,STO.storeoffer_guid		as	storeoffer_guid
				,STO.store_name				as	store_name
				,CONCAT(STO.offer_title , ' + ' , COALESCE(STO.store_offer_max_cash_back_desc, STO.store_max_cash_back_desc)) 	as	offer_title	
        		,COALESCE(STO.store_offer_max_cash_back_desc ,STO.store_max_cash_back_desc)	AS  'cash_back_desc'
				,STO.offer_coupon_code 	as 	offer_coupon_code
				,STO.logo_large_name	as  banner_small_name		
	FROM 		[dbo].[vw_store_category_offer_info] STO
	WHERE		store_offer_unique_row = 1

	)A 
	Where Rn <= 3

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_dynamic_banners_new]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--EXEC [dbo].[sp_get_dynamic_banners] 'hometopbanner'

CREATE OR ALTER PROC [dbo].[sp_get_dynamic_banners_new]
(
	 @page_name			VARCHAR(50) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	/******************Change Logs**************************/
	/**22:Jul:2021 Narendar Initial step to get the dynamic banners **/

	SELECT * 
	FROM
	(
		--SELECT 
		--	 ROW_NUMBER() OVER (ORDER BY NEWID()) AS Rn 
		--	,'stores' AS page_nm
		--	,'Main' AS banner_position
		--	,'776x225' AS size
		--	,OFR.image_url AS image_url
		--	,coalesce(OFR.banner_1, STO.logo_small_name) AS image_name
		--	,STO.Store_name AS alter_image_name
		--	,OFR.affiliate_url AS affiliate_url
		--	,OFR.offer_end_date
		--	,STO.store_mdid
		--	,STO.store_mdid AS storecampaign_guid
		--	,STO.store_mdname
		--	,store_name
		--FROM dbo.tblStore STO (NOLOCK)
		--	INNER JOIN dbo.tblstoreoffer OFR (NOLOCK)
		--		ON STO.store_mdid = OFR.store_mdid
		--		AND STO.active_flag = 1
		--WHERE banner_1 IS NOT NULL
		--AND CONVERT(DATE,GETDATE()) BETWEEN OFR.offer_start_date AND OFR.offer_end_date 

	 SELECT		ROW_NUMBER() OVER (ORDER BY NEWID()) AS Rn 
				,@page_name AS page_nm
				,CONCAT(BNR.url,BNR.image_name) 	AS	image_url	
				,BNR.affiliate_url AS affiliate_url
				,BNR.description				AS	alter_image_text			
	FROM 		[dbo].[tblbanner] BNR
	INNER JOIN 	[dbo].[tbllkuplist] LKP
	ON			BNR.page_name = LKP.lkuplist_mdid
	WHERE		LKP.lkupgroupcode_mdid = '0x4888C066B6BC988F835C0C140C55808A'
	AND			LKP.lkuplist_name = @page_name
	AND			BNR.active_flag = 1

	)A 
	Where Rn <= 3

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_dynamic_banners_v2]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


--EXEC [dbo].[sp_get_dynamic_banners_v2] 'hometopbanner'

CREATE OR ALTER PROC [dbo].[sp_get_dynamic_banners_v2]
(
	 @page_name			VARCHAR(50) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	/******************Change Logs**************************/
	/**22:Jul:2021 Narendar Initial step to get the dynamic banners **/

	SELECT * 
	FROM
	(
		--SELECT 
		--	 ROW_NUMBER() OVER (ORDER BY NEWID()) AS Rn 
		--	,'stores' AS page_nm
		--	,'Main' AS banner_position
		--	,'776x225' AS size
		--	,OFR.image_url AS image_url
		--	,coalesce(OFR.banner_1, STO.logo_small_name) AS image_name
		--	,STO.Store_name AS alter_image_name
		--	,OFR.affiliate_url AS affiliate_url
		--	,OFR.offer_end_date
		--	,STO.store_mdid
		--	,STO.store_mdid AS storecampaign_guid
		--	,STO.store_mdname
		--	,store_name
		--FROM dbo.tblStore STO (NOLOCK)
		--	INNER JOIN dbo.tblstoreoffer OFR (NOLOCK)
		--		ON STO.store_mdid = OFR.store_mdid
		--		AND STO.active_flag = 1
		--WHERE banner_1 IS NOT NULL
		--AND CONVERT(DATE,GETDATE()) BETWEEN OFR.offer_start_date AND OFR.offer_end_date 

	 SELECT		ROW_NUMBER() OVER (ORDER BY NEWID())	AS Rn 
				,@page_name								AS	page_nm
				,CONCAT(BNR.url,BNR.image_name) 		AS	image_url	
				,BNR.affiliate_url						AS	affiliate_url
				,LTRIM(RTRIM(BNR.description))			AS	alter_image_text	
				,STR.store_mdname						AS  store_mdname
				,BNR.store_mdid							AS	store_mdid
				,BNR.store_offer_mdid					AS 	dealtype_guid
				,'offer'								AS 'dealtype'
	FROM 		[dbo].[tblbanner] BNR
	INNER JOIN 	[dbo].[tbllkuplist] LKP
	ON			BNR.page_name = LKP.lkuplist_mdid
	INNER JOIN  [dbo].tblstore STR
	ON			BNR.store_mdid = STR.store_mdid 
	WHERE		LKP.lkupgroupcode_mdid = '0x4888C066B6BC988F835C0C140C55808A'
	AND			LKP.lkuplist_name = @page_name
	AND			BNR.active_flag = 1
	)A 
	Where Rn <= 3

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_festivaloffers_deprecate]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*
	DECLARE @row_count inT
	EXEC [dbo].[sp_get_festivaloffers] '11111',1,10,@row_count OUTPUT
	SELECT @row_count  '@row_count'
*/
CREATE OR ALTER PROC [dbo].[sp_get_festivaloffers_deprecate]
(
	 @festival_id	VARCHAR(100)
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	--DUMMY

	--temp table
	DROP TABLE IF exists tempdb..#tmp_festival_offers

	CREATE TABLE #tmp_festival_offers 
	(
		r_no INT, store_mdid VARCHAR(100), store_mdname VARCHAR(500), store_name VARCHAR(500), total_coupons VARCHAR(30), total_offers VARCHAR(30), 
		image_url VARCHAR(1000), image_name VARCHAR(50)
	)

	INSERT INTO #tmp_festival_offers (r_no, store_mdid, store_mdname, store_name, total_coupons, total_offers, image_url, image_name)
	SELECT
		 ROW_NUMBER() OVER (ORDER BY store_name) AS r_no
		,store_mdid
		,store_mdname
		,store_name
		,102 AS coupons
		,49 AS offers
		,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/app/assets/images/store/' AS image_url
		,'bookvip3_small.png' AS image_name
	FROM dbo.tblstore (NOLOCK)
	WHERE active_flag = 1

	SELECT @row_count = @@ROWCOUNT

	SELECT
		 r_no
		,store_mdid
		,store_mdname
		,store_name
		,total_coupons
		,total_offers
		,image_url
		,image_name
	FROM #tmp_festival_offers A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_festivals]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_get_festivals]
AS
BEGIN

SET NOCOUNT ON

	/*
	SELECT 
		 season_guid AS festival_id
		,season_name AS festival_name
		,CASE WHEN ROW_NUMBER() OVER (ORDER BY season_date) = 1 THEN 'Y' ELSE 'N' END AS default_festival
		,season_date
		,season_location AS festival_location
	FROM dbo.tblfestival (NOLOCK)
	WHERE season_date >= CONVERT(DATE,GETDATE())
	ORDER BY season_date
	*/

	SELECT 
		 LST.lkuplist_mdid AS festival_id
		,LST.lkuplist_display_name AS festival_name
		,CASE WHEN ROW_NUMBER() OVER (ORDER BY LST.start_date, LST.end_date, LST.createddatetime) = 1 THEN 'Y' ELSE 'N' END AS default_festival
		,LST.start_date 
		,LST.end_date
	FROM dbo.tbllkuplist LST (NOLOCK)
		INNER JOIN dbo.tbllkupgroupcode GRP (NOLOCK)
			ON GRP.lkupgroupcode_mdid = LST.lkupgroupcode_mdid
			AND GRP.lkupgroupcode_code = '@campaigncondition'
			AND LST.lkuplist_name LIKE '%FESTIVAL%'
			AND CONVERT(DATE,GETDATE()) BETWEEN LST.start_date AND LST.end_date

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_html_template]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER PROC [dbo].[sp_get_html_template]
(
	@email_template_nm VARCHAR(120)
)
AS
BEGIN

SET NOCOUNT ON

SELECT	email_template_subject ,
		email_template_body	
FROM	[dbo].[tbl_email_template]
WHERE	email_template_nm = @email_template_nm
AND		activeflag = 1


SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_referral_code]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @referral_code VARCHAR(8)
	EXEC dbo.sp_get_referral_code @user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7', @referral_code = @referral_code OUTPUT
	SELECT @referral_code '@referral_code'
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_get_referral_code]
(
	 @user_guid VARCHAR(100)
	,@referral_code VARCHAR(8) OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON

		/* get the referral_code from tbluser based on user_guid from UI */
		SELECT
			@referral_code = referral_code 
		FROM dbo.tbluser (NOLOCK) 
		WHERE user_guid = @user_guid

		/* check if the @referral_code isnt generated yet */
		IF ISNULL(@referral_code,'') = ''
		BEGIN
			/* generate new referral code if it doesnt exists */
			SELECT @referral_code = dbo.udf_get_referral_code()

			/* check if the newly generated referral code doesnt exists for other user */
			IF EXISTS(SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE referral_code = @referral_code)
			BEGIN
				/* generate new referral code again if it does exists already */
				SELECT @referral_code = dbo.udf_get_referral_code()	
			END

			/* update newly generated referral_code for the user */
			UPDATE USR SET
				referral_code = @referral_code
			FROM dbo.tbluser USR
			WHERE USR.user_guid = @user_guid
			AND ISNULL(referral_code,'') = ''
		END

	SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_searchdropdown]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	EXEC sp_get_searchdropdown 'amazon'
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_get_searchdropdown]
(
	@keyword		VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

    SELECT		
		 STO.store_mdid AS store_mdid
		,STO.store_mdid AS storecampaign_guid
		,STO.store_name AS store_name
		,STO.store_mdname AS store_mdname
		,CASE 	
			WHEN CAP.comm_calc_type = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart') THEN CONCAT('Upto',' ',floor(CAP.max_comm_payout),'% Rewards')
			WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT('Upto',' ',floor(CAP.max_comm_payout),'% Cash Back')

			WHEN CAP.comm_calc_type = 'Cash'	AND STO.store_mdname IN ('amazonindia','flipkart') THEN CONCAT('Upto','' ,N' ₹',' ',floor(CAP.max_comm_payout),' ', 'Rewards')
			WHEN CAP.comm_calc_type = 'Cash'	THEN CONCAT('Upto','' ,N' ₹',' ',floor(CAP.max_comm_payout),' ', 'Cash Back')  
		END AS cash_back_desc
	FROM dbo.tblstore STO (NOLOCK)
		INNER JOIN dbo.vw_storecampaignmaxpayout CAP (NOLOCK)
			ON STO.store_mdid = CAP.store_mdid
			AND STO.active_flag	= 1 
    WHERE STO.store_name	LIKE CONCAT('%', @keyword, '%')

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_searchmainpage]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_get_searchmainpage]
(
	@keyword		VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

    SELECT		STO.store_mdid			AS 	store_mdid			,
				STO.store_mdid			AS 	storecampaign_guid	,
				STO.store_name			AS	store_name			,
				STO.store_mdname		as	store_mdname		,
				STO.image_url			AS	image_url			,
				STO.logo_small_name		AS	image_name			,
				CASE 	WHEN CAP.comm_calc_type = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart') 
						THEN CONCAT('Upto',' ',floor(CAP.max_comm_payout),'% Rewards')  
						WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT('Upto',' ',floor(CAP.max_comm_payout),'% Cash Back')  
						WHEN CAP.comm_calc_type = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart') 
						THEN CONCAT('Upto','' ,N'₹',' ',floor(CAP.max_comm_payout),' ', 'Rewards')
						WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT('Upto','' ,N'₹',' ',floor(CAP.max_comm_payout),' ', 'Cash Back')
				END	AS 'cash_back_desc'
	FROM 		dbo.tblstore					STO
	INNER JOIN 	dbo.vw_storecampaignmaxpayout	CAP
	ON			STO.store_mdid		=		CAP.store_mdid
	AND			STO.active_flag		=		1 
    AND			STO.store_name	LIKE CONCAT('%', @keyword, '%') ; 
    
    
    SELECT		STO.store_mdid		as	store_mdid			,
				STO.store_mdid		as 	storecampaign_guid	,
				STO.store_name		as	store_name			,
                STO.store_mdname	as	store_mdname		,
				storeoffer_guid		as	storeoffer_guid		,
				offer_title			as	offer_title			,	
        		CASE 	
						WHEN CAP.comm_calc_type = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart') 
						THEN CONCAT('Upto',' ',floor(CAP.max_comm_payout),'% Rewards')
						WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT('Upto',' ',floor(CAP.max_comm_payout),'% Cash Back')
						
						WHEN CAP.comm_calc_type = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart') 
						THEN CONCAT('Upto','' ,N'₹',' ',floor(CAP.max_comm_payout),' ', 'Rewards')
						WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT('Upto','' ,N'₹',' ',floor(CAP.max_comm_payout),' ', 'Cash Back')
				END	AS 'cash_back_desc'													,
				--DATE_FORMAT(offer_end_date,'%d-%b-%Y') 			as	offer_end_date		,
				CONVERT(VARCHAR(10),offer_end_date,105)				as	offer_end_date		,	
				offer_coupon_code 	as 	offer_coupon_code	,
                STO.image_url		as	image_url			,
                STO.logo_small_name	as  image_name			
	FROM 		dbo.tblstoreoffer	OFR			
    INNER JOIN 	dbo.tblstore 		STO 
    ON 			OFR.store_mdid		=	STO.store_mdid
    AND			OFR.active_flag		=	1
    AND			STO.active_flag		=	1
    INNER JOIN 	dbo.vw_storecampaignmaxpayout	CAP
	ON			STO.store_mdid		=	CAP.store_mdid
	AND			offer_title	LIKE CONCAT('%', @keyword, '%') ;

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_seocontentbypage]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_get_seocontentbypage]
(
 @page_name VARCHAR(50)
)
AS
BEGIN
	SELECT 	[page_name]			,
			coalesce([meta_name],[meta_property]) as meta_tag,
			[meta_content]		,
			[activeflag]		
 FROM dbo.tblseocontent WHERE page_name = @page_name AND  activeflag = 1
END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_store]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_store]
(
	@store_mdid			varchar(100),
	@dealtype_guid		varchar(100), -- This could be either offer or campaign
    @dealtype			varchar(10) -- value should be campaign or offer
)
AS
BEGIN
	IF @dealtype = 'campaign'

	BEGIN

		SELECT		CAP.store_mdid			AS 	store_mdid				,
					CAP.storecampaign_guid	AS 	dealtype_guid			,
					CAP.store_name			AS	store_name				,
					CAP.store_mdname		AS	store_mdname			,
					CAP.image_url			AS	image_url				,
					CAP.logo_small_name		AS	image_name				,
					CAP.campaign_max_cash_cashback AS  'cash_back_desc'	,
					CAP.affiliate_url			AS	affiliate_url
		FROM 		dbo.[vw_store_category_offer_info]	CAP
		WHERE		CAP.store_mdid			=		@store_mdid
		AND			CAP.storecampaign_guid	=		@dealtype_guid	
		AND			CAP.store_campaign_unique_row = 1	

	END
	ELSE
	BEGIN

			SELECT	CAP.store_mdid					AS 	store_mdid		,
					CAP.storeoffer_guid				AS 	dealtype_guid	,
					CAP.store_name					AS	store_name		,
					CAP.store_mdname				AS	store_mdname	,
					CAP.image_url					AS	image_url		,
					CAP.logo_small_name				AS	image_name		,
					COALESCE(CAP.store_offer_max_cash_back_desc ,CAP.store_max_cash_back_desc)	AS  'cash_back_desc',
					CAP.affiliate_url				AS	affiliate_url
		FROM 		dbo.[vw_store_category_offer_info]	CAP
		WHERE		CAP.store_mdid			=		@store_mdid
		AND			CAP.storeoffer_guid		=		@dealtype_guid	
		AND			CAP.store_offer_unique_row = 1	

		--SELECT		STR.store_mdid			as	store_mdid				,
		--			STR.storeoffer_guid		as 	dealtype_guid			,
		--			STR.store_name			as	store_name				,
		--			STR.store_mdname		as	store_mdname			,
		--			OFR.storeoffer_guid		as	storeoffer_guid			,
  --                  STR.image_url			as	image_url				,
  --                  STR.logo_medium_name	as  image_name			,
		--			OFR.offer_title		as	offer_title				,		
		--			CASE 	WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT('Up to',' ',floor(CAP.max_comm_payout),'% Cash Back')  
		--					WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT('Up to','' ,'₹',' ',floor(CAP.max_comm_payout),' ', 'Cash Back')  
		--			END	AS 'cash_back_desc'							,
  --                  OFR.affiliate_url	as	affiliate_url
		--FROM 		tblstoreoffer	OFR			
		--INNER JOIN 	tblstore 		STR 
		--ON 			OFR.store_mdid		=	STR.store_mdid
		--AND			OFR.active_flag		=	1
		--AND			STR.active_flag		=	1
		--INNER JOIN 	vw_storecampaignmaxpayout	CAP
		--ON			STR.store_mdid			=	CAP.store_mdid
  --      AND			OFR.store_mdid			=	@store_mdid
  --      AND			OFR.storeoffer_guid 	=	@dealtype_guid;
	END 
	 
END ;;
GO
/****** Object:  StoredProcedure [dbo].[sp_get_storebycategory_deprecate]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_storebycategory_deprecate]
(
	@store_type_lkupmdid	varchar(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT		STO.store_mdid			AS 	store_mdid			,
				STO.store_mdid			AS 	storecampaign_guid	,
				STO.store_name			AS	store_name			,
				STO.store_mdname		as	store_mdname		,
				STO.image_url			AS	image_url			,
				STO.logo_medium_name	AS	image_name			,
				CASE 	WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT('Up to</br>','',floor(CAP.max_comm_payout),'% Cash Back')  
						WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT( 'Up to</br>','' ,N'₹','',floor(CAP.max_comm_payout),' ', 'Cash Back')  
				END	AS 'cash_back_desc'
	FROM 		tblstore							STO
	INNER JOIN 	vw_storecampaignmaxpayout			CAP
	ON			CAP.store_mdid				=		STO.store_mdid
	AND			STO.active_flag				=		1
	INNER JOIN 	tblstoretype						TYP
	ON			STO.store_mdid				=		TYP.store_mdid	
	AND			TYP.store_type_lkupmdid		=		@store_type_lkupmdid ;


	SELECT		STO.store_mdid		as	store_mdid			,
				STO.store_mdid		as 	storecampaign_guid	,
				STO.store_name		as	store_name			,
				STO.store_mdname	as	store_mdname		,
				OFR.storeoffer_guid		as	storeoffer_guid		,
				offer_title			as	offer_title			,	
				CASE 	WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT('Up to',' ',floor(CAP.max_comm_payout),'% Cash Back')  
						WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT('Up to','' ,N'₹',' ',floor(CAP.max_comm_payout),' ', 'Cash Back')  
				END	AS 'cash_back_desc'													,
				--DATE_FORMAT(offer_end_date,'%d-%b-%Y') 			as	offer_end_date		,
				CONVERT(VARCHAR(10),offer_end_date,105)				as	offer_end_date		,
				offer_coupon_code 	as 	offer_coupon_code	,
				STO.image_url		as	image_url			,
				STO.logo_large_name	as  image_name			
	FROM 		tblstoreoffer	OFR			
	INNER JOIN 	tblstore 		STO 
	ON 			OFR.store_mdid		=	STO.store_mdid
	AND			OFR.active_flag		=	1
	AND			STO.active_flag		=	1
	INNER JOIN 	vw_storecampaignmaxpayout			CAP
	ON			STO.store_mdid				=		CAP.store_mdid
	AND			STO.store_mdid				=		store_mdname
	INNER JOIN 	tblstoretype						TYP
	ON			STO.store_mdid				=		TYP.store_mdid	
	AND			TYP.store_type_lkupmdid		=		@store_type_lkupmdid ;

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_storebysegmenttype]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_storebysegmenttype]  
AS  
BEGIN  
  
SET NOCOUNT ON  
  
 --CREATE TABLE #temp_categories  
 --(  
 -- design_type  VARCHAR(10)  ,  
 -- category_type VARCHAR(10)  ,  
 -- category_desc VARCHAR(150) ,  
 -- store_mdid  varchar(100) ,  
 -- store_name  varchar(500) ,  
 -- store_mdname varchar(500) ,  
 -- image_url  varchar(1000) ,  
 -- image_name  varchar(50)  ,  
 -- store_type  varchar(50)  ,  
 -- cash_back_desc varchar(25)    
 --)  
     
  
 --INSERT INTO #temp_categories  
 --(  
 -- design_type  ,  
 -- category_type ,  
 -- category_desc ,  
 -- store_mdid  ,  
 -- store_name  ,  
 -- store_mdname ,  
 -- image_url  ,  
 -- image_name  ,  
 -- store_type  ,  
 -- cash_back_desc    
 --)  
  
 SELECT  --TOP 5  
   'design-1'      AS 'design_type'   ,  
   'foodcategory'     AS  'segment_type'   ,  
   'Food Category'     AS  category_type   ,  
  -- 'We provide exciting discounts on every product in the below segment, and we aspire to add more in the coming days.' as 'category_desc',       
  'Get the best offers on food, groceries and kitchen needs on big brands.' AS 'category_desc',
   STO.store_mdid     AS  store_mdid    ,  
   STO.store_name     AS store_name    ,  
   STO.store_mdname    AS store_mdname   ,  
   STO.campaign_image_url   AS image_url    ,  
   STO.campaign_banner_1   AS image_name    ,   
   STO.storetype     AS store_type    ,  
   CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,  
--   STO.store_mdid          AS  storecampaign_guid  ,  
--   STO.store_max_cash_back_desc      AS total_coupons   ,   
   CONCAT(STO.store_total_active_campaign, ' Offers') AS total_offers  ,
   NULL as color_code
 FROM dbo.vw_store_category_offer_info STO  
 WHERE STO.store_store_type_unique_row  = 1  
 AND  STO.campaign_banner_1 IS NOT NULL  
 AND  STO.storetype ='Food'  
 --ORDER BY STO.is_top_brand  
   
 UNION  
  
 SELECT  --TOP 5  
   'design-2'      AS 'design_type'   ,  
   'travelcategory'    AS  'segment_type'   ,  
   'Travel Category'    AS  category_type   ,  
   --'We provide exciting discounts on every product in the below segment, and we aspire to add more in the coming days.' as 'category_desc',       
   'Get offers and cashback on flight and hotel bookings with renowned travel sites.' AS 'category_desc',
   STO.store_mdid     AS  store_mdid    ,  
   STO.store_name     AS store_name    ,  
   STO.store_mdname    AS store_mdname   ,  
   STO.campaign_image_url   AS image_url    ,  
   STO.campaign_banner_1   AS image_name    ,   
   STO.storetype     AS store_type    ,  
   CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,  
  
--   STO.store_mdid          AS  storecampaign_guid  ,  
--   STO.store_max_cash_back_desc      AS total_coupons   ,   
   CONCAT(STO.store_total_active_campaign, ' Offers') AS total_offers ,
   NULL as color_code
 FROM dbo.vw_store_category_offer_info STO  
 WHERE STO.store_store_type_unique_row  = 1  
 AND  STO.campaign_banner_1 IS NOT NULL  
 AND  STO.storetype ='travel'  
 --ORDER BY STO.is_top_brand  
  
 UNION  
  
 SELECT  TOP 12  
   'design-3'      AS 'design_type'   ,  
   'dailydeals'     AS  'segment_type'   ,  
   'Daily deals'     AS  category_type   ,  
   --'We provide exciting discounts on every product in the below segment, and we aspire to add more in the coming days.' as 'category_desc',  
   'Check out the daily deals to get amazing discounts & cashbacks.' AS 'category_desc',
   STO.store_mdid     AS  store_mdid    ,  
   STO.store_name     AS store_name    ,  
   STO.store_mdname    AS store_mdname   ,  
   STO.image_url     AS image_url    ,  
   STO.logo_small_name   AS image_name    ,   
   STO.storetype     AS store_type    ,  
   CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,  
 --  STO.store_mdid          AS  storecampaign_guid  ,  
 --  STO.store_max_cash_back_desc      AS total_coupons   ,   
   CONCAT(STO.store_total_active_campaign, ' Offers') AS total_offers  ,
   NULL as color_code
 FROM dbo.vw_store_category_offer_info STO  
 WHERE STO.store_unique_row  = 1  
 AND  STO.campaign_active_flag = 1  
 AND  STO.store_mdname IN (SELECT DISTINCT lkuplist_name from [dbo].[tbllkuplist] WHERE lkupgroupcode_mdid = '1c703d07-1e6a-4e44-9370-56262fb241cb' AND  active_flag = 1)
 AND  campaign_max_percent_cashback_sorted IS NOT NULL ---- Cashback in Percentage here  
  
   
 UNION  
  
         
-- SELECT  TOP 12  
--  'design-4'      AS 'design_type'   ,  
--  'dealsoftheweek'    AS  'segment_type'   ,  
--  'Deals of the week'    AS  category_type   ,  
--  --'We provide exciting discounts on every product in the below segment, and we aspire to add more in the coming days.' as 'category_desc',  
--  'Grab the exciting coupons and cashback from the best deals of this week.' AS 'category_desc',
--  STO.store_mdid     AS  store_mdid    ,  
--  STO.store_name     AS store_name    ,  
--  STO.store_mdname    AS store_mdname   ,  
--  STO.image_url     AS image_url    ,  
--  STO.logo_small_name   AS image_name    ,   
--  STO.storetype     AS store_type    ,  
--  CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,  
----  STO.store_mdid          AS  storecampaign_guid  ,  
----  STO.store_max_cash_back_desc      AS total_coupons   ,  
--  CONCAT(STO.store_total_active_campaign, ' Offers') AS total_offers      
-- FROM dbo.vw_store_category_offer_info STO  
-- WHERE STO.store_unique_row  = 1  
-- AND  STO.campaign_active_flag = 1  
-- AND  campaign_max_cash_cashback_sorted IS NOT NULL ---- Cashback in cash here  

SELECT	design_type		,  
		segment_type	,  
		category_type   ,  
		category_desc	,
		store_mdid		,  
		store_name		,	  
		store_mdname	,  
		image_url		,  
		image_name		,   
		store_type		,  
		cash_back_desc	,  
		total_offers	,
		color_code 
FROM (
		SELECT  TOP 12  
				ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS 'row_num',
				'design-4'				AS	'design_type'   ,  
				'dealsoftheweek'		AS	'segment_type'  ,  
				'Deals of the week'		AS	category_type   ,  
				--'We provide exciting discounts on every product in the below segment, and we aspire to add more in the coming days.' as 'category_desc',  
				'Grab the exciting coupons and cashback from the best deals of this week.' AS 'category_desc',
				STO.store_mdid			AS	store_mdid		,  
				STO.store_name			AS	store_name		,	  
				STO.store_mdname		AS	store_mdname	,  
				STO.image_url			AS	image_url		,  
				STO.logo_medium_name	AS	image_name		,   
				STO.storetype			AS	store_type		,  
				CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,  
				--  STO.store_mdid					AS  storecampaign_guid  ,  
				--  STO.store_max_cash_back_desc    AS	total_coupons		,  
				CONCAT(STO.store_total_active_campaign, ' Offers') AS total_offers      
		FROM	dbo.vw_store_category_offer_info STO  
		WHERE	STO.store_unique_row		= 1  
		AND		STO.campaign_active_flag	= 1  
		----AND		campaign_max_cash_cashback_sorted IS NOT NULL ---- Cashback in cash here 
		AND		STO.store_mdname IN (SELECT DISTINCT lkuplist_name from [dbo].[tbllkuplist] WHERE lkupgroupcode_mdid = '1c703d07-1e6a-4e44-9370-56262fb241cb' AND  active_flag = 1)
--		AND		STO.store_mdid IN (SELECT DISTINCT store_mdid FROM dbo.tblstore where store_mdname in (	
--'ManMatters','Beardo','MamaEarth','Zivame','Biotique''Moglix','Myntra','PizzaHut','TataCliq','Asics','Firstcry',
--'Boat',	'Ajio',	'Shopclues','Dominos','Puma','CromaRetail','Faballey','WOW','themomsco'))
) DOW INNER JOIN dbo.tblcolorcode CDE ON CDE.row_num = DOW.row_num 
   
SET NOCOUNT OFF  
    
END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_storecampaignmaxpayout]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE OR ALTER PROCEDURE [dbo].[sp_get_storecampaignmaxpayout]
(
	@store_mdname			varchar(100) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	--SELECT max_comm_payout , comm_calc_type
	--FROM  [dbo].[vw_storecampaignmaxpayout] STO
	--WHERE  STO.store_mdid	= (SELECT DISTINCT 	store_mdid FROM dbo.tblstore  WHERE store_mdname = ISNULL(@store_mdname, store_mdname));


	SELECT CASE WHEN comm_calc_type='cash' then  CONCAT('Rs.', ' ' , floor(max_comm_payout)) ELSE  CONCAT(floor(max_comm_payout), '%')  END as max_comm_payout, 'Cash back' as comm_calc_type
	FROM  [dbo].[vw_storecampaignmaxpayout] STO
	WHERE  STO.store_mdid	= (SELECT DISTINCT 	store_mdid FROM dbo.tblstore  WHERE store_mdname = ISNULL(@store_mdname, store_mdname));
	
SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_storecampaignterms]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_storecampaignterms]
(
	@store_mdname			varchar(100)
)
AS
BEGIN

SELECT 		DISTINCT
			STR.store_mdid			AS 	store_mdid					,
			STR.store_mdid			AS 	storecampaign_guid			,
			STR.store_mdname		AS	store_mdname				,
 --           'Cashback is applicable for successful completion of a purchase, there is a chance that visiting another cashback or rebates website would interrupt the cashback process. So, it is recommended not to visit other cashback websites during your shopping after redirected from cazhon.com. </br></br> No Cashback if you cancel or return your order </br></br> Cashback reflects in your account within 10 days after your purchase'	AS	campaign_terms
 CASE	WHEN @store_mdname = 'dominos' THEN 
					'* Cash back is applicable for successful completion of a purchase </br></br>
					* Redeem this offer and get an additional Amazon pay Gift Card Rs.25/- </br></br>
					* Amazon Gift card will be send to your email id used to sign up on cazhon.com </br></br>
					* Orders through Dominos mobile app is not considered for this offer </br></br>
					* There is a chance that visiting another cash back or rebates website would interrupt the cash back process </br></br>
					* No Cash back if you cancel or return your order </br></br>
					* Cash back reflects in your account within 48 hours after your purchase' 
		WHEN @store_mdname = 'pizzahut' THEN 
					'* Cash back is applicable for successful completion of a purchase </br></br>
					* Redeem this offer and get an additional Amazon pay Gift Card Rs.25/- </br></br>
					* Amazon Gift card will be send to your email id used to sign up on cazhon.com </br></br>
					* There is a chance that visiting another cash back or rebates website would interrupt the cash back process </br></br>
					* No Cash back if you cancel or return your order </br></br>
					* Cash back reflects in your account within 48 hours after your purchase' 
		ELSE
					'* Cash back is applicable for successful completion of a purchase </br></br>
					* There is a chance that visiting another cash back or rebates website would interrupt the cash back process </br></br>
					* No Cash back if you cancel or return your order </br></br>
					* Cash back reflects in your account within 48 hours after your purchase' 
END  AS	campaign_terms

FROM 		dbo.tblstore						STR
INNER JOIN 	dbo.tblstorecampaign				CAP
ON			STR.store_mdid				=		CAP.store_mdid
AND			STR.active_flag				=		1
--LEFT JOIN 	dbo.tblcampaignterms			TRM
--ON 			CAP.storecampaign_guid	=		TRM.storecampaign_guid
WHERE		STR.store_mdname			=		@store_mdname;

END ;;
GO
/****** Object:  StoredProcedure [dbo].[sp_get_storecitydetail]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




--EXEC [dbo].[sp_get_storecitydetail] 'newdelhi'
CREATE OR ALTER PROCEDURE [dbo].[sp_get_storecitydetail]
(
	@city_name VARCHAR(20) = NULL
)
AS 
BEGIN

SET NOCOUNT ON

	IF ISNULL(@city_name,'') = ''
	SELECT @city_name = NULL

	DROP TABLE IF exists tempdb.#tmp_city_details

	CREATE TABLE #tmp_city_details 
	(
	  storecity_name VARCHAR(max),  campaign_offer_coupon_code VARCHAR(max), store_campaign_offer_guid VARCHAR(max)
	)

	INSERT INTO #tmp_city_details (storecity_name, store_campaign_offer_guid,campaign_offer_coupon_code)
	SELECT DISTINCT
				city_name,
				store_campaign_offer_guid,
				NULLIF(campaign_offer_coupon_code, '') campaign_offer_coupon_code 
	FROM dbo.vw_city_deals 
	GROUP BY city_name,store_campaign_offer_guid,campaign_offer_coupon_code
	HAVING city_name IS NOT NULL  ORDER BY city_name
	
	

	SELECT
		storecity_name											AS	storcity_name,
		REPLACE(LOWER(storecity_name),' ','')					AS	storecity_mdname,
		CONCAT (COUNT(store_campaign_offer_guid),' Deals')		AS	total_offers,
		CONCAT(COUNT(campaign_offer_coupon_code),' Coupons')	AS total_coupons
	FROM #tmp_city_details  
	GROUP BY storecity_name HAVING REPLACE(LOWER(storecity_name),' ','') = @city_name
	ORDER BY storecity_name ASC

				
 SET NOCOUNT OFF

END



GO
/****** Object:  StoredProcedure [dbo].[sp_get_storecitydetail_backup30112021]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



--EXEC [dbo].[sp_get_storecitydetail] 'Bangalore'
CREATE OR ALTER PROCEDURE [dbo].[sp_get_storecitydetail_backup30112021]
(
	@city_name VARCHAR(20) = NULL
)
AS 
BEGIN

SET NOCOUNT ON

	IF ISNULL(@city_name,'') = ''
	SELECT @city_name = NULL

	SELECT
		 campaign_actual_city_name				AS 'storcity_name'
		,campaign_actual_city_mdname			AS 'storecity_mdname'
		,CONCAT(0, ' Coupons')					AS 'total_coupons'
		,CONCAT(city_total_campaign, ' Deals')	AS 'total_offers'
	FROM dbo.vw_store_category_offer_info
	WHERE city_unique_row = 1 AND campaign_actual_city_mdname = @city_name
	--Commented the below line to avoid the null exception on the UI, will have to revisit this ****
	--AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date (This has to be uncommented once offer is fixed)
	--AND 1 = 2
			
 SET NOCOUNT OFF

END



GO
/****** Object:  StoredProcedure [dbo].[sp_get_storedetails]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @row_count inT
	EXEC [dbo].[sp_get_storedetails] 'all','gaming',1,10,@row_count OUTPUT
	SELECT @row_count  '@row_count'
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_get_storedetails]
(
	 @section		VARCHAR(10)
	,@filter		VARCHAR(200) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	--temp table
	DROP TABLE IF exists tempdb..#tmp_store

	CREATE TABLE #tmp_store 
	(
		r_no INT, store_mdid VARCHAR(100), storecampaign_guid VARCHAR(100), store_name VARCHAR(500), store_mdname VARCHAR(500), image_url VARCHAR(1000), 
		image_name VARCHAR(100), store_type VARCHAR(100), cash_back_desc VARCHAR(1000), total_coupons VARCHAR(30), total_offers VARCHAR(30)
	)

	IF @section = 'Popular'
	BEGIN
		INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
		SELECT  TOP 10
				ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
				STO.store_mdid					AS 	store_mdid				,
				STO.store_mdid					AS 	storecampaign_guid		,
				STO.store_name					AS	store_name				,
				STO.store_mdname				AS	store_mdname			,
				STO.image_url					AS	image_url				,
				STO.logo_small_name			AS	image_name				,
				STO.storetype					AS	store_type				,
				CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
				CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('', 'No Coupons') ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
				CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
		FROM	dbo.vw_store_category_offer_info STO
--		OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
		WHERE	STO.store_unique_row		= 1
		AND		STO.campaign_active_flag	= 1
		ORDER BY campaign_max_percent_cashback_sorted ASC

		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN

		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
			SELECT 	ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
					STO.store_mdid					AS 	store_mdid				,
					STO.store_mdid					AS 	storecampaign_guid		,
					STO.store_name					AS	store_name				,
					STO.store_mdname				AS	store_mdname			,
					STO.image_url					AS	image_url				,
					STO.logo_small_name			AS	image_name				,
					STO.storetype					AS	store_type				,
					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
					CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('', 'No Coupons') ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
					CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
			FROM	dbo.vw_store_category_offer_info STO
--			OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
			WHERE	STO.store_unique_row = 1
			AND		(STO.campaign_active_flag = 1 OR STO.offer_active_flag = 1)
			ORDER BY campaign_max_percent_cashback_sorted ASC

			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN
			INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
			SELECT 	ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
					STO.store_mdid					AS 	store_mdid				,
					STO.store_mdid					AS 	storecampaign_guid		,
					STO.store_name					AS	store_name				,
					STO.store_mdname				AS	store_mdname			,
					STO.image_url					AS	image_url				,
					STO.logo_small_name			AS	image_name				,
					STO.storetype					AS	store_type				,
					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
					CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('', 'No Coupons') ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
					CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
			FROM	dbo.vw_store_category_offer_info STO
--			OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
			WHERE	STO.store_store_type_unique_row = 1	
			AND		(STO.campaign_active_flag = 1 OR STO.offer_active_flag = 1)
			AND     storetype IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))
			ORDER BY campaign_max_percent_cashback_sorted ASC

			SELECT @row_count = @@ROWCOUNT
		END
	END

	--final output
	SELECT
		 r_no
		,store_mdid
		,storecampaign_guid
		,store_name
		,store_mdname
		,image_url
		,image_name
		,store_type
		,cash_back_desc
		,total_coupons
		,total_Offers
	FROM #tmp_store A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_storepage]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_storepage]
(
	@store_mdname			varchar(100) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	--SELECT		'Department Sale'		AS 'tbl_name'			,
	--			STO.store_mdid			AS 	store_mdid			,
	--			STO.store_mdid			AS 	storecampaign_guid	,
	--			CAP.category			AS	campaign_title		, 
	--			STO.store_name			AS	store_name			,
	--			STO.store_mdname		AS	store_mdname		,
	--			STO.image_url			AS	image_url			,
	--			STO.logo_small_name	AS	image_name			,
	--			NULL					AS  storeoffer_guid		,
	--			CASE 	WHEN CAL.comm_calc_type = 'Percent' THEN CONCAT('+ Up to',' ',floor(CAP.comm_payout),'% Cash Back')  
	--					WHEN CAL.comm_calc_type = 'Cash' THEN CONCAT('+ Up to','' ,N' Rs.',' ',floor(CAP.comm_payout),' ', 'Cash Back')  
	--			END	AS 'cash_back_desc',
	--			NULL 			as	offer_end_date		,
	--			NULL 			as 	offer_coupon_code	,
	--			CAP.affiliate_url		AS affiliate_url
	--FROM 		dbo.tblstore							STO (NOLOCK)
	--INNER JOIN 	dbo.tblstorecampaign					CAP (NOLOCK)
	--ON			STO.store_mdid				=		CAP.store_mdid
	--AND			STO.active_flag				=		1
	--INNER JOIN 	dbo.vw_lkupcommcalctype					CAL (NOLOCK)
	--ON 			CAP.comm_calc_type_lkupmdid	=		CAL.comm_calc_type_mdid
	--AND			STO.store_mdname			=		store_mdname
	--WHERE		STO.store_mdname			=		ISNULL(@store_mdname, STO.store_mdname)


	SELECT		'campaign'				AS 'dealtype'			,
				STO.store_mdid			AS 	store_mdid			,
				STO.storecampaign_guid	AS 	dealtype_guid		,
				STO.category			AS	campaign_title		, 
				STO.store_name			AS	store_name			,
				STO.store_mdname		AS	store_mdname		,
				STO.image_url			AS	image_url			,
				STO.logo_small_name	AS	image_name			,
				NULL					AS  storeoffer_guid		,
				/** Changed from MAx cashback to Campaign Cashback on jul 26 2021**/
				CONCAT(' + Up to',' ',STO.campaign_max_cash_cashback)  AS 'cash_back_desc',
				NULL 					AS	offer_end_date		,
				NULL 					AS 	offer_coupon_code	,
				STO.affiliate_url		AS affiliate_url
	FROM 		[dbo].[vw_store_category_offer_info] STO
	WHERE		STO.store_mdname					=	ISNULL(@store_mdname, STO.store_mdname)
	AND			STO.store_campaign_unique_row		=	1		

--select campaign_max_cash_cashback FROM [dbo].[vw_store_category_offer_info] STO

	UNION 

	--SELECT		'Cash Back Deals'	as 	'tbl_name'			,
	--			STO.store_mdid		as	store_mdid			,
	--			STO.store_mdid		as 	storecampaign_guid	,
	--			offer_title			as	offer_title			,	
	--			STO.store_name		as	store_name			,
	--			STO.store_mdname	as	store_mdname		,
	--			STO.image_url		as	image_url			,
	--			STO.logo_large_name	as  image_name			,
	--			storeoffer_guid		as	storeoffer_guid		,
	--			CASE 	WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT(' + Up to',' ',floor(CAP.max_comm_payout),'% Cash Back')  
	--					WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT(' + Up to','' ,N' Rs.',' ',floor(CAP.max_comm_payout),' ', 'Cash Back')  
	--			END	AS 'cash_back_desc'													,
	--			CONVERT(VARCHAR(10),offer_end_date,105) 			as	offer_end_date		,
	--			offer_coupon_code 	as 	offer_coupon_code	,
	--			OFR.affiliate_url	as affiliate_url
	--FROM 		dbo.tblstoreoffer	OFR		 (NOLOCK)	
	--INNER JOIN 	dbo.tblstore 		STO  (NOLOCK)
	--ON 			OFR.store_mdid		=	STO.store_mdid
	--AND			OFR.active_flag		=	1
	--AND			STO.active_flag		=	1
	--INNER JOIN 	dbo.vw_storecampaignmaxpayout	CAP
	--ON			STO.store_mdid		=	CAP.store_mdid
	--AND			STO.store_mdname	=	store_mdname
	--WHERE		STO.store_mdname	=		ISNULL(@store_mdname, STO.store_mdname);

	
	SELECT		'offer'					AS 'dealtype'			,
				STO.store_mdid			AS 	store_mdid			,
				STO.storeoffer_guid		AS 	dealtype_guid		,
				STO.offer_title			AS	offer_title			, 
				STO.store_name			AS	store_name			,
				STO.store_mdname		AS	store_mdname		,
				STO.image_url			AS	image_url			,
				STO.logo_small_name	AS	image_name			,
				NULL	 				AS  storeoffer_guid		,
				CONCAT(' + Up to',' ',COALESCE(STO.store_offer_max_cash_back_desc ,STO.store_max_cash_back_desc))  AS 'cash_back_desc',
				CONVERT(VARCHAR(10),STO.offer_end_date,105)		AS	offer_end_date		,
				STO.offer_coupon_code 	as 	offer_coupon_code	,
				COALESCE(STO.offer_affiliate_url,STO.affiliate_url)		AS affiliate_url
	FROM 		[dbo].[vw_store_category_offer_info] STO
	WHERE		STO.store_mdname					=	ISNULL(@store_mdname, STO.store_mdname)
	AND			STO.store_offer_unique_row			=	1
	   
	
SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_todayspopulardeals]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE OR ALTER PROCEDURE [dbo].[sp_get_todayspopulardeals]
AS
BEGIN

SET NOCOUNT ON
	
	SELECT		STO.store_mdid				as	store_mdid			,
				STO.store_mdid				as 	storecampaign_guid	,
				STO.store_name				as	store_name			,
				STO.store_mdname			as	store_mdname		,
				STO.storeoffer_guid			as	storeoffer_guid		,
				STO.storeoffer_guid			as 	dealtype_guid		,
				'offer'						as 'dealtype'			,
				CONCAT(STO.offer_title , ' + ' , COALESCE(STO.store_offer_max_cash_back_desc, STO.store_max_cash_back_desc)) 	as	offer_title			,
        		store_max_cash_back_desc	as 	cash_back_desc		,
				CONVERT(VARCHAR(10),STO.offer_end_date,105) as	offer_end_date		,
				STO.offer_coupon_code 	as 	offer_coupon_code	,
				COALESCE(STO.offer_image_url, STO.offer_image_url, STO.image_url) AS image_url,
				COALESCE(STO.offer_banner_2,STO.offer_banner_1, STO.logo_small_name) AS image_name,
				STO.logo_large_name	as  banner_small_name		
	FROM 		[dbo].[vw_store_category_offer_info] STO
	WHERE		store_offer_unique_row = 1
--	AND			offer_banner_1 IS NOT NULL
--	AND			is_top_store_cashback = 1

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_topbrandscashbackdeals_deprecate]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_topbrandscashbackdeals_deprecate]
AS
BEGIN

SET NOCOUNT ON
   
	SELECT	
		 STO.store_mdid							AS store_mdid
		,STO.store_mdid							AS storecampaign_guid
		,STO.store_name							AS store_name
		,STO.store_mdname						AS store_mdname
		,STO.image_url							AS image_url
		,STO.logo_medium_name					AS image_name
		,CASE 	
			WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT(floor(CAP.max_comm_payout),'% Cash Back')  
			WHEN CAP.comm_calc_type = 'Cash'	THEN CONCAT('Rs.',floor(CAP.max_comm_payout),' ', 'Cash Back')  
		END										AS cash_back_desc
		,OFR.total_coupons						AS total_coupons
		,OFR.total_offers						AS total_offers
	FROM dbo.tblstore STO (NOLOCK)
		INNER JOIN dbo.vw_storecampaignmaxpayout CAP
			ON STO.store_mdid = CAP.store_mdid
			AND	STO.active_flag	= 1
		OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR

SET NOCOUNT OFF	
	
END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_topcashbackdeals]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_topcashbackdeals]
AS
BEGIN

SET NOCOUNT ON

		 		
		SELECT  store_mdid				,
				storecampaign_guid		,
				store_name				,
				store_mdname			,
				image_url				,
				image_name				,	
				store_type				,
				cash_back_desc			,
				total_coupons			,
				total_offers
		FROM 
		(
			SELECT  TOP 7
					STO.store_mdid					AS 	store_mdid				,
					STO.store_mdid					AS 	storecampaign_guid		,
					STO.store_name					AS	store_name				,
					STO.store_mdname				AS	store_mdname			,
					STO.image_url					AS	image_url				,
					STO.logo_small_name				AS	image_name				,	
					STO.storetype					AS	store_type				,
					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
					STO.store_max_cash_back_desc  AS total_coupons	,
					CONCAT(STO.store_total_active_campaign, ' Offers')	AS total_offers
			FROM	dbo.vw_store_category_offer_info STO
			WHERE	STO.store_unique_row		= 1
--			AND		STO.is_top_brand			= 1
			AND		STO.campaign_active_flag	= 1
			AND		campaign_max_cash_cashback_sorted IS NOT NULL
			ORDER BY campaign_max_cash_cashback_sorted ASC ---- Cashback in Percentage here
		) A

		UNION

		SELECT  store_mdid				,
				storecampaign_guid		,
				store_name				,
				store_mdname			,
				image_url				,
				image_name				,	
				store_type				,
				cash_back_desc			,
				total_coupons			,
				total_offers
		FROM 
		(
			SELECT  TOP 7
					STO.store_mdid					AS 	store_mdid				,
					STO.store_mdid					AS 	storecampaign_guid		,
					STO.store_name					AS	store_name				,
					STO.store_mdname				AS	store_mdname			,
					STO.image_url					AS	image_url				,
					STO.logo_small_name				AS	image_name				,	
					STO.storetype					AS	store_type				,
					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
					STO.store_max_cash_back_desc  AS total_coupons	,
					CONCAT(STO.store_total_active_campaign, ' Offers')	AS total_offers
			FROM	dbo.vw_store_category_offer_info STO
			WHERE	STO.store_unique_row		= 1
--			AND		STO.is_top_brand			= 1
			AND		STO.campaign_active_flag	= 1
			AND		campaign_max_percent_cashback_sorted IS NOT NULL
			ORDER BY campaign_max_percent_cashback_sorted ASC ---- Cashback in cash here
		) B

SET NOCOUNT OFF
	 
END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_topcategories]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[sp_get_topcategories]
--	@section VARCHAR(10) = 'Popular'
AS
BEGIN
	
--	if @section = 'Popular'
--	BEGIN

/** Added Top 7 as part of limiting only Popular categories**/

  		SELECT	lkuplist_mdid	as	store_type_lkupmdid ,
				lkuplist_name 	as	storetype		,
				image_url		as	image_url		,
				CONCAT('small_',icon_name)		as 	image_name	
		FROM 	dbo.tbllkuplist
		WHERE 	lkupgroupcode_mdid = '0x10C787DBC0D4F155372BFD084183D755' 
		AND lkuplist_name IN ('Electronics', 'Baby', 'Beauty' , 'Finance', 'Flowers','Kids', 'Travel', 'Food' , 'Mobile' , 'Grocery' , 'Gifts')
		AND active_flag= 1
		ORDER BY  lkuplist_name;
--	END

	--if @section = 'All'
	--BEGIN
 -- 		SELECT	lkuplist_mdid	as	store_type_lkupmdid ,
	--			lkuplist_name 	as	storetype		,
	--			image_url		as	image_url		,
	--			icon_name		as 	image_name	
	--	FROM 	tbllkuplist
	--	WHERE 	lkupgroupcode_mdid = '3af341fab1516e1d1a4102c80907cb39' 
	--	AND lkuplist_name IN ('Electronics', 'Mobile', 'Beauty' , 'Finance', 'Kids', 'Travel', 'Health' , 'Food' , 'Recharge' , 'Grocery' , 'Gifts')
	--	ORDER BY  lkuplist_name;
	--END

--   SELECT	lkuplist_mdid	as	store_type_lkupmdid ,
--			lkuplist_name 	as	storetype		,
--           image_url		as	image_url		,
--           icon_name		as 	image_name	
--	FROM 	tbllkuplist
--	INNER JOIN tblstoretype ON tbllkuplist.lkuplist_mdid = tblstoretype.store_type_lkupmdid
--	WHERE 	lkupgroupcode_mdid = '3af341fab1516e1d1a4102c80907cb39' AND lkuplist_name NOT IN ('Others')
--  Group by tbllkuplist.lkuplist_mdid;
    
END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_bank_details]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--EXEC dbo.sp_get_user_bank_details @user_guid = '20EE0548-8B6D-4D07-B08A-9A4945F1391C'
CREATE OR ALTER PROC [dbo].[sp_get_user_bank_details]
(
  	@user_guid	VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT	
		 user_bank_guid
		,user_guid
		,ifsc_code
		,bank_name
		,account_number
		,beneficiary_name
		,bank_state
		,bank_city
		,bank_addresss
		,bank_district
		,bank_branch
		,bank_center 
	FROM dbo.tbluserbank (NOLOCK)
	WHERE user_guid = @user_guid
	AND	activeflag = 1 
	ORDER BY createddatetime DESC

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_cashback_amt]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--EXEC dbo.sp_get_user_cashback_amt 'B1C39037-0DC3-4B34-8F9B-A6946C227217'
CREATE OR ALTER PROC [dbo].[sp_get_user_cashback_amt]
(
	@user_guid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT
		 user_guid
		,ISNULL(lifetime_cash_back_amt,0) AS lifetime_cash_back_amt
		,ISNULL(available_withdrawl_cash_amt,0) AS available_withdrawl_cash_amt
	FROM dbo.tbluser (NOLOCK)
	WHERE user_guid = @user_guid

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_email_notification]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	EXEC dbo.sp_get_user_email_notification @start_date = '20220210', @end_date = '20220301', @email_template_nm = 'shopping_trip'
*/
CREATE OR ALTER PROC [dbo].[sp_get_user_email_notification]
(
	 @start_date DATE
	,@end_date DATE
	,@email_template_nm varchar(120)
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used for batch processing - to get the list of email ids for email notification */

	SELECT
		 UEN.emailnotification_id
		,UEN.user_email_id
		,EMT.email_template_subject as email_subject
		,UEN.email_body
	FROM dbo.tbluseremailnotification UEN (NOLOCK)
		INNER JOIN dbo.tbl_email_template EMT (NOLOCK)
			ON EMT.email_template_guid = UEN.email_template_guid
			AND EMT.activeflag = 1			
	WHERE UEN.email_date BETWEEN @start_date AND @end_date
	AND ISNULL(UEN.email_body,'') <> ''
	AND UEN.is_email_sent = 0

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_mail_notification]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_get_user_mail_notification]
(
	@start_date				DATETIME
   ,@end_date				DATETIME
   ,@email_template_guid	VARCHAR(100)
   ,@user_guid				VARCHAR(100)
)
AS
BEGIN

	/* get email notification details based on the start date and end date range */

	SELECT 
	TN.createddatetime [Start Date]
   ,TN.updateddatetime [End Date]
   ,TT.email_template_guid
   ,TN.user_guid
	FROM dbo.tbluseremailnotification TN (NOLOCK)
		INNER JOIN	dbo.tbl_email_template TT (NOLOCK)
			ON	  TN.email_template_guid = TT.email_template_guid
			AND	  TN.user_guid = @user_guid
			WHERE TN.createddatetime = @start_date
			AND	  TN.updateddatetime = @end_date

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_myaccount_deprecate]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--EXEC dbo.sp_get_user_myaccount 'B1C39037-0DC3-4B34-8F9B-A6946C227217'
CREATE OR ALTER PROC [dbo].[sp_get_user_myaccount_deprecate]
(
	@user_guid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT
		 ROW_NUMBER() OVER (ORDER BY USR.user_guid) AS s_no
		,USR.user_guid
		,USR.user_email_id
		,SHP.shoppingtrip_id As shoppingTrip_id
		,SHP.storecampaign_guid
		,SHP.store_mdid
		,SHP.storeoffer_guid
		,STO.store_mdname
		,STO.store_name
		--,ISNULL(SHP.cashback,0) AS cashback
		--,FORMAT(SHP.createddatetime,'MMM-dd-yyyy hh:mm tt') AS createddatetime
		--,ISNULL(LCB.lifetime_cash_back,0) AS lifetime_cash_back
		--,ISNULL(AWC.available_withdrawal_cash,0) AS available_withdrawal_cash
		,0 AS cash_back
		,'Inprogress1' AS cash_back_status
		,'https://www.cazhon.com.s3.ap-south-1.amazonaws.com/app/assets/images/store/' AS image_url
		,'Sample1' AS shopping_trip_nm
		,CONVERT(varchar,SHP.createddatetime,113) AS shopping_createddatetime
	FROM dbo.tblshoppingtrip SHP (NOLOCK)
		INNER JOIN dbo.tbluser USR (NOLOCK)
			ON USR.user_guid = SHP.user_guid
			AND USR.activeflag = 1
		INNER JOIN dbo.tblstore STO (NOLOCK)
			ON STO.store_mdid = SHP.store_mdid
		--OUTER APPLY--get the lifetime_cash_back
		--(
		--	SELECT
		--		SUM(CAS.cashback) AS lifetime_cash_back
		--	FROM dbo.tblshoppingtrip CAS (NOLOCK)
		--		--INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
		--		--	ON LKP.lkuplist_code = cashback_status
		--	WHERE CAS.user_guid = SHP.user_guid
		--)LCB
		--OUTER APPLY--get the available_withdrawal_cash
		--(
		--	SELECT
		--		SUM(CAS.cashback) AS available_withdrawal_cash
		--	FROM dbo.tblshoppingtrip CAS (NOLOCK)
		--		--INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
		--		--	ON LKP.lkuplist_code = cashback_status
		--	WHERE CAS.user_guid = SHP.user_guid
		--)AWC
	WHERE USR.user_guid = ISNULL(@user_guid,USR.user_guid)
	ORDER BY USR.user_guid

	SELECT  1 AS lifetime_cash_back , 1 AS available_withdrawal_cash

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_myearnings]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_get_user_myearnings]
(
	@user_guid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT 
		 SHP.shoppingtrip_id
		,STO.store_mdname
		,STO.store_name
		,ISNULL(SHP.cashback_amt,0.00) AS cash_back
		,ISNULL(LK.lkuplist_name , 'Pending') AS cash_back_status		
		,CONCAT(STO.image_url, STO.logo_small_name)	as image_name
		,CASE 
			WHEN DATEDIFF(SS,SHP.createddatetime, GETDATE()) <= 59 THEN CONCAT(DATEDIFF(SS,SHP.createddatetime, GETDATE()), ' secs ago')
			WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) <= 60 THEN CONCAT(DATEDIFF(MI,SHP.createddatetime, GETDATE()), ' min(s) ago')
			WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) BETWEEN 61 AND 120 THEN CONCAT(DATEDIFF(HH,SHP.createddatetime, GETDATE()), ' hr ago')
			WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) BETWEEN 121 AND 1440 THEN CONCAT(DATEDIFF(HH,SHP.createddatetime, GETDATE()), ' hrs ago')
			ELSE CONCAT(DATEDIFF(DD,SHP.createddatetime, GETDATE()), ' day(s) ago')
		END AS shopping_createddatetime
	FROM dbo.tblshoppingtrip SHP (NOLOCK)
		INNER JOIN dbo.tbluser USR (NOLOCK)
			ON USR.user_guid = SHP.user_guid
			AND USR.activeflag = 1
		INNER JOIN dbo.tblstore STO (NOLOCK)
			ON STO.store_mdid = SHP.store_mdid
		LEFT JOIN dbo.tblmissingcashback MC (NOLOCK)
			ON MC.shoppingtrip_id = SHP.shoppingtrip_id
		LEFT JOIN dbo.tbllkuplist LK (NOLOCK)
			ON LK.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
	WHERE USR.user_guid = @user_guid
	AND ISNULL(LK.lkuplist_name , 'Pending') = 'Approved'
	ORDER BY SHP.createddatetime DESC

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_myfavorite]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_get_user_myfavorite]
(
	 @user_guid	VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT
		 FAV.userfavoritestore_guid
		,FAV.store_mdid
		,STO.store_mdname
		,STO.store_name
		,USR.user_guid
		,USR.user_email_id
	FROM dbo.tbluserfavoritestore FAV (NOLOCK)
		INNER JOIN dbo.tblstore STO (NOLOCK)
			ON STO.store_mdid = FAV.store_mdid
		INNER JOIN dbo.tbluser USR (NOLOCK)
			ON USR.user_guid = FAV.user_guid
	WHERE FAV.user_guid = @user_guid
	AND FAV.active_flag = 1

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_payment_request]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--EXEC dbo.sp_get_user_payment_request '02A16ACC-2379-4820-8A01-5E62066914B7'
CREATE OR ALTER PROC [dbo].[sp_get_user_payment_request]
(
  	@user_guid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to get the list of payment requests made by the user */

	SELECT 	
		 bank_name AS [Bank Name]
		,account_number AS [Account Number]
		,beneficiary_name AS [Beneficiary Name]
		,ISNULL(request_withdrawal_amount,0) AS [Withdrawal Amount]
		,'Processing' AS [Status]
		,CONVERT(DATE,createddatetime,103) AS [Requested Date]
	FROM dbo.tbluserpayment (NOLOCK)
	WHERE user_guid = @user_guid
	ORDER BY createddatetime	DESC

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_profile]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_get_user_profile]
(
	@user_guid	VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT 
		 USR.user_guid
		,USR.user_mdid
		,USR.user_email_id
		,USR.user_first_name
		,USR.user_last_name
		,USR.phone_number
		,USR.email_verified
		,USR.phone_verified
		,ADR.useraddress_id
		,ADR.address_1
		,ADR.address_2
		,ADR.address_3
		,ADR.city_name
		,ADR.state_code
		,ADR.state_name
		,ADR.country_name
		,ADR.zip_code
		,USR.user_pwd
		,USR.userlogintype_name
		,USR.last_login_datetime
		,USR.pic_name
		,USR.activeflag
		,USR.accountactiveflag
		,USR.createddatetime
		,USR.createddatetimeutc
		,USR.updateddatetime
		,USR.updateddatetimeutc 
	FROM dbo.tbluser USR (NOLOCK)
		LEFT JOIN dbo.tbluseraddress ADR (NOLOCK)
			ON ADR.user_guid = USR.user_guid
	WHERE USR.user_guid = @user_guid

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_shoppingtrip]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	[Pending] Offer Activated  ~ Validating Purchase ~ Cash Back Approved

	[Approved] Offer Activated ~ Purchase Confirmed ~ Cash Back Approved

	[No Cash back] Offer Activated ~ Missing Purchase ~ Claim Submitted 
	Contact Customer Support for Missing Cash Back  

	[Processing] Offer Activated ~ Missing Purchase ~ Claim Submitted ~ Cash Back Approved 

	[Approved] Offer Activated ~ Missing Purchase ~ Claim Submitted ~ Cash Back Approved

	[No Cash back] Offer Activated ~ Missing Purchase ~ Claim Submitted ~ Cash Back Declined

	EXEC dbo.sp_get_user_shoppingtrip '20EE0548-8B6D-4D07-B08A-9A4945F1391C'
*/
CREATE OR ALTER PROC [dbo].[sp_get_user_shoppingtrip]
(
	 @user_guid VARCHAR(100)
	,@is_cashback_eligible INT = NULL
)
AS
BEGIN

SET NOCOUNT ON
	
	/* this proc is being called from User > My Account > Shopping Trips */

	SELECT 
		 TOP 30
		 USR.user_guid
		,USR.user_email_id
		,SHP.shoppingtrip_id
		,SHP.storecampaign_guid
		,SHP.store_mdid
		,SHP.storeoffer_guid
		,STO.store_mdname
		,STO.store_name
		,ISNULL(SHP.cashback_amt,0.00) AS cash_back
		,ISNULL(LK.lkuplist_name , 'Pending') AS cash_back_status
		,CASE 
			WHEN LK.lkuplist_name = 'No Cash Back' AND MC.missingcashback_guid IS NULL AND DATEDIFF(DD,SHP.updateddatetime,GETDATE()) <= 10
			THEN 1   /* user can raise claim only within 10 days */
			ELSE 0 
		 END AS claim_button_status
		,CASE 
			WHEN LK.lkuplist_name = 'Processing' AND MC.missingcashback_guid IS NOT NULL THEN
			'''Offer Activated~1'',''Validated~1'',''Missing Purchase~1'',''Claim Submitted~1'', ''Cash Back Approved~0'''
			
			WHEN LK.lkuplist_name = 'Approved' AND MC.missingcashback_guid IS NOT NULL THEN
				'''Offer Activated~1'',''Validated~1'',''Missing Purchase~1'',''Claim Submitted~1'',''Cash Back Approved~1'''
					
			WHEN LK.lkuplist_name = 'No Cash Back' AND MC.missingcashback_guid IS NOT NULL THEN
				'''Offer Activated~1'',''Validated~1'',''Missing Purchase~1'',''Claim Submitted~1'',''Cash Back Declined~1'''
						
			WHEN LK.lkuplist_name = 'Pending' THEN
				'''Offer Activated~1'',''Validating Purchase~1'' , ''Cash Back Approved~0'''
				
			WHEN LK.lkuplist_name = 'Approved'  THEN
				'''Offer Activated~1'',''Purchase Confirmed~1'' , ''Cash Back Approved~1'''

			WHEN LK.lkuplist_name = 'No Cash Back'  AND DATEDIFF(DD,SHP.updateddatetime,GETDATE()) <= 10 THEN
				'''Offer Activated~1'',''Validated~1'',''Missing Purchase~1'',''Claim Submitted~0'''

			WHEN LK.lkuplist_name = 'No Cash Back'  AND DATEDIFF(DD,SHP.updateddatetime,GETDATE()) >= 11 THEN
				'''Offer Activated~1'',''Validated~1'',''Missing Purchase~1'''
		END AS shopping_trip_status
		,CONCAT(STO.image_url, STO.logo_small_name)	as image_name
		,CASE 
			WHEN DATEDIFF(SS,SHP.createddatetime, GETDATE()) <= 59 THEN CONCAT(DATEDIFF(SS,SHP.createddatetime, GETDATE()), ' secs ago')
			WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) <= 60 THEN CONCAT(DATEDIFF(MI,SHP.createddatetime, GETDATE()), ' min(s) ago')
			WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) BETWEEN 61 AND 120 THEN CONCAT(DATEDIFF(HH,SHP.createddatetime, GETDATE()), ' hr ago')
			WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) BETWEEN 121 AND 1440 THEN CONCAT(DATEDIFF(HH,SHP.createddatetime, GETDATE()), ' hrs ago')
			ELSE CONCAT(DATEDIFF(DD,SHP.createddatetime, GETDATE()), ' day(s) ago')
		END AS shopping_createddatetime
	FROM dbo.tblshoppingtrip SHP (NOLOCK)
		INNER JOIN dbo.tbluser USR (NOLOCK)
			ON USR.user_guid = SHP.user_guid
			AND USR.activeflag = 1
		INNER JOIN dbo.tblstore STO (NOLOCK)
			ON STO.store_mdid = SHP.store_mdid
		LEFT JOIN dbo.tblmissingcashback MC (NOLOCK)
			ON MC.shoppingtrip_id = SHP.shoppingtrip_id
		LEFT JOIN dbo.tbllkuplist LK (NOLOCK)
			ON LK.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
	WHERE USR.user_guid = @user_guid
	ORDER BY SHP.createddatetime DESC

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_user_shoppingtrip_bkp_19022022]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--[Pending] Offer Activated  ~ Validating Purchase ~ Cash Back Approved

--[Approved] Offer Activated ~ Purchase Confirmed ~ Cash Back Approved

--[Declined] Offer Activated ~ Missing Purchase ~ Claim Submitted 
-- Contact Customer Support for Missing cash back  

--[Processing] Offer Activated ~ Missing Purchase ~ Claim Submitted ~ Cash Back Approved 

--[Approved] Offer Activated ~ Missing Purchase ~ Claim Submitted ~ Cash Back Approved

--[Declined] Offer Activated ~ Missing Purchase ~ Claim Submitted ~ Cash Back Declined

--EXEC dbo.[sp_get_user_shoppingtrip_v2] '20EE0548-8B6D-4D07-B08A-9A4945F1391C'

CREATE OR ALTER PROC [dbo].[sp_get_user_shoppingtrip_bkp_19022022]
(
	 @user_guid VARCHAR(100)
	,@is_cashback_eligible INT = NULL
)
AS
BEGIN

SET NOCOUNT ON

		SELECT 
			 TOP 30
			 USR.user_guid
			,USR.user_email_id
			,SHP.shoppingtrip_id
			,SHP.storecampaign_guid
			,SHP.store_mdid
			,SHP.storeoffer_guid
			,STO.store_mdname
			,STO.store_name
			,ISNULL(SHP.cashback_amt,0.00) AS cash_back
			,ISNULL(LK.lkuplist_name , 'Pending') AS cash_back_status -- [Mani] bring this from cash back status table and also set foregin key constraint
			--,CASE WHEN LK.lkuplist_name = 'Processing' AND MC.missingcashback_guid IS NOT NULL THEN 1 ELSE 0 END AS claim_button_status -- [Mani] bring this from cash back status table and also set foregin key constraint
			,CASE WHEN LK.lkuplist_name = 'No Cash Back' AND MC.missingcashback_guid IS NOT NULL THEN 1 ELSE 0 END AS claim_button_status
			,CASE WHEN LK.lkuplist_name = 'Pending' THEN
						'''Offer Activated~1'',''Validating Purchase~1'' , ''Cash Back Approved~0'''

					WHEN LK.lkuplist_name = 'Approved'  THEN
						'''Offer Activated~1'',''Purchase Confirmed~1'' , ''Cash Back Approved~1'''
					
					WHEN LK.lkuplist_name = 'No Cash back' THEN
						'''Offer Activated~1'',''Missing Purchase~1'',''Claim Submitted~0'''
					
					WHEN LK.lkuplist_name = 'Processing' AND MC.missingcashback_guid IS NOT NULL THEN
						'''Offer Activated~1'',''Validated~1'',''Missing Transaction~1'',''Claim Submitted~1'', ''Cash Back Approved~0'''
					
					WHEN LK.lkuplist_name = 'Approved' AND MC.missingcashback_guid IS NOT NULL THEN
						'''Offer Activated~1'',''Validated~1'',''Missing Transaction~1'',''Claim Submitted~1'',''Cash Back Approved~1'''
					
					WHEN LK.lkuplist_name = 'Declined' AND MC.missingcashback_guid IS NOT NULL THEN
						'''Offer Activated~1'',''Validated~1'',''Missing Transaction~1'',''Claim Submitted~1'',''Cash Back Declined~1'''

					WHEN LK.lkuplist_name = 'Declined' AND MC.missingcashback_guid IS  NULL THEN
						'''Offer Activated~1'',''Validated~1'',''Missing Transaction~1'',''Claim Submitted~0'''

			 END AS shopping_trip_status
			,CONCAT(STO.image_url, STO.logo_small_name)	as image_name
			,CASE 
				WHEN DATEDIFF(SS,SHP.createddatetime, GETDATE()) <= 59 THEN CONCAT(DATEDIFF(SS,SHP.createddatetime, GETDATE()), ' secs ago')
				WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) <= 60 THEN CONCAT(DATEDIFF(MI,SHP.createddatetime, GETDATE()), ' min(s) ago')
				WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) BETWEEN 61 AND 120 THEN CONCAT(DATEDIFF(HH,SHP.createddatetime, GETDATE()), ' hr ago')
				WHEN DATEDIFF(MI,SHP.createddatetime, GETDATE()) BETWEEN 121 AND 1440 THEN CONCAT(DATEDIFF(HH,SHP.createddatetime, GETDATE()), ' hrs ago')
				ELSE CONCAT(DATEDIFF(DD,SHP.createddatetime, GETDATE()), ' day(s) ago')
			END AS shopping_createddatetime
		FROM dbo.tblshoppingtrip SHP (NOLOCK)
			INNER JOIN dbo.tbluser USR (NOLOCK)
				ON USR.user_guid = SHP.user_guid
				AND USR.activeflag = 1
			INNER JOIN dbo.tblstore STO (NOLOCK)
				ON STO.store_mdid = SHP.store_mdid
			LEFT JOIN dbo.tblmissingcashback MC (NOLOCK)
				ON MC.shoppingtrip_id = SHP.shoppingtrip_id
			LEFT JOIN dbo.tbllkuplist LK (NOLOCK)
				ON LK.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
		WHERE USR.user_guid = @user_guid
		ORDER BY SHP.createddatetime DESC

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_viewall_citydeals]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*
	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_citydeals @section = 'Popular', @filter = '', @city_name = '', @limit_from = 1, @limit_to = 100000, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'

	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_citydeals @section = 'All', @filter = '', @city_name = 'navi mumbai', @limit_from = 1, @limit_to = 100000, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'

	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_citydeals @section = 'All', @filter = 'Electronics', @city_name = '', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'
*/

CREATE OR ALTER PROCEDURE [dbo].[sp_get_viewall_citydeals]
(
	 @section		VARCHAR(10)
	,@filter		VARCHAR(200) = NULL
	,@city_name		VARCHAR(30) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @city_name = CASE WHEN ISNULL(@city_name,'') = '' THEN NULL ELSE @city_name END

	--temp table
	DROP TABLE IF exists tempdb.#tmp_all_city_deals

	CREATE TABLE #tmp_all_city_deals 
	(
		r_no				INT,			image_url			VARCHAR(1000),		image_name			VARCHAR(100),	store_type					VARCHAR(100),	store_name		VARCHAR(500),		
		store_mdname		VARCHAR(500),	storeoffer_guid		VARCHAR(100),		offer_title			VARCHAR(1000), 	offer_start_date			VARCHAR(30),	offer_end_date	VARCHAR(30),
		offer_terms			VARCHAR(MAX),	offer_coupon_code	VARCHAR(50),		offer_affiliate_url	VARCHAR(MAX),	offer_type					VARCHAR(30),	store_mdid		VARCHAR(100),
		storecampaign_guid	VARCHAR(100),	offer_cash_back		VARCHAR(60),		city_name			VARCHAR(30) ,dealtype_guid VARCHAR(100), dealtype VARCHAR(30)
	)

	IF @section = 'Popular'
	BEGIN
	
		
		INSERT INTO #tmp_all_city_deals (image_url, image_name,  store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
						, offer_terms, offer_coupon_code, offer_affiliate_url, store_mdid,  offer_cash_back, city_name, dealtype)
		SELECT DISTINCT TOP 10
				image_url												AS image_url
				,logo_small_name										AS image_name
				,store_name												AS store_name
				,store_mdname											AS store_mdname
				,store_campaign_offer_guid								AS storeoffer_guid
				,campaign_offer_title									AS offer_title
				,CONVERT(VARCHAR(30),campaign_offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),campaign_offer_end_date,106)		AS offer_end_date
				,campaign_offer_terms									AS offer_terms
				,NULLIF(campaign_offer_coupon_code,'')					AS offer_coupon_code
				,campaign_offer_affiliate_url							AS offer_affiliate_url
				,store_mdid
				,campaign_offer_max_cash_back_desc						AS	 store_offer_max_cash_back_desc
				,city_name
				,offer_or_campaign AS dealtype
		FROM dbo.vw_city_deals
		WHERE offer_campaign_city_mdname = ISNULL(@city_name, offer_campaign_city_mdname)	
		--WHERE city_name = ISNULL(@city_name, city_name)	
		
		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN
	
		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_all_city_deals ( image_url, image_name,  store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
												, offer_terms, offer_coupon_code, offer_affiliate_url,  store_mdid,  offer_cash_back, city_name, dealtype)
			SELECT DISTINCT
				     image_url												AS image_url
					,logo_small_name										AS image_name
					,store_name												AS store_name
					,store_mdname											AS store_mdname
					,store_campaign_offer_guid								AS store_campaign_offer_guid
					,campaign_offer_title									AS offer_title
					,CONVERT(VARCHAR(30),campaign_offer_start_date,106)		AS offer_start_date
					,CONVERT(VARCHAR(30),campaign_offer_end_date,106)		AS offer_end_date
					,campaign_offer_terms									AS offer_terms
					,NULLIF(campaign_offer_coupon_code,'')					AS offer_coupon_code
					,campaign_offer_affiliate_url							AS offer_affiliate_url
					,store_mdid
					,campaign_offer_max_cash_back_desc						AS store_offer_max_cash_back_desc
					,city_name
					,offer_or_campaign										AS dealtype
			FROM dbo.vw_city_deals
			WHERE offer_campaign_city_mdname = ISNULL(@city_name, offer_campaign_city_mdname)	
			--WHERE city_name = ISNULL(@city_name, city_name)	
			
			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN
			INSERT INTO #tmp_all_city_deals ( image_url, image_name,  store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
												, offer_terms, offer_coupon_code, offer_affiliate_url,  store_mdid,  offer_cash_back, city_name, dealtype)
			SELECT DISTINCT
					 image_url												AS image_url
					,logo_small_name										AS image_name
					,store_name												AS store_name
					,store_mdname											AS store_mdname
					,store_campaign_offer_guid								AS storeoffer_guid
					,campaign_offer_title									AS offer_title
					,CONVERT(VARCHAR(30),campaign_offer_start_date,106)		AS offer_start_date
					,CONVERT(VARCHAR(30),campaign_offer_end_date,106)		AS offer_end_date
					,campaign_offer_terms									AS offer_terms
					,NULLIF(campaign_offer_coupon_code,'')					AS offer_coupon_code
					,campaign_offer_affiliate_url							AS offer_affiliate_url
					,store_mdid
					,campaign_offer_max_cash_back_desc						AS store_offer_max_cash_back_desc
					,city_name
					,offer_or_campaign										AS dealtype
			FROM dbo.vw_city_deals 
			WHERE store_type IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))
			AND  offer_campaign_city_mdname = ISNULL(@city_name, offer_campaign_city_mdname)	
			--AND city_name = ISNULL(@city_name, city_name)	
	
			SELECT @row_count = @@ROWCOUNT
		END
	END
	UPDATE temp
	SET temp.r_no = temp.new_r_no
	FROM (
			SELECT r_no, ROW_NUMBER() OVER (ORDER BY [store_mdid] DESC) AS new_r_no
			FROM #tmp_all_city_deals
		 ) temp
	 
	--final output
	SELECT 
		r_no
		,image_url
		,image_name
		,store_mdid
		,store_name
		,store_mdname
		,storeoffer_guid
		,offer_title
		,offer_start_date
		,offer_end_date
		,offer_cash_back
		,offer_terms
		,offer_coupon_code
		,offer_affiliate_url
		,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type
		,city_name
		,storeoffer_guid AS dealtype_guid
		,			dealtype
	FROM #tmp_all_city_deals A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)
	ORDER BY r_no 

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_viewall_citydeals_deprecate]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*
	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_citydeals @section = 'Popular', @filter = '', @city_name = '', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'

	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_citydeals @section = 'All', @filter = '', @city_name = '', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'

	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_citydeals @section = 'All', @filter = 'Electronics', @city_name = '', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_get_viewall_citydeals_deprecate]
(
	 @section		VARCHAR(10)
	,@filter		VARCHAR(200) = NULL
	,@city_name		VARCHAR(30) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @city_name = CASE WHEN ISNULL(@city_name,'') = '' THEN NULL ELSE @city_name END

	--temp table
	DROP TABLE IF exists tempdb.#tmp_all_city_deals

	CREATE TABLE #tmp_all_city_deals 
	(
		r_no				INT,			image_url			VARCHAR(1000),		image_name			VARCHAR(100),	store_type					VARCHAR(100),	store_name		VARCHAR(500),		
		store_mdname		VARCHAR(500),	storeoffer_guid		VARCHAR(100),		offer_title			VARCHAR(1000), 	offer_start_date			VARCHAR(30),	offer_end_date	VARCHAR(30),
		offer_terms			VARCHAR(MAX),	offer_coupon_code	VARCHAR(50),		offer_affiliate_url	VARCHAR(MAX),	offer_type					VARCHAR(30),	store_mdid		VARCHAR(100),
		storecampaign_guid	VARCHAR(100),	offer_cash_back		VARCHAR(60),		city_name			VARCHAR(30) ,dealtype_guid VARCHAR(100), dealtype VARCHAR(30)
	)

	IF @section = 'Popular'
	BEGIN
		INSERT INTO #tmp_all_city_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
						, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back, city_name,dealtype_guid, dealtype)
		SELECT 
			 TOP 10
			 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
			,image_url				AS image_url
			,logo_small_name		AS image_name
			,storetype				AS store_type
			,store_name				AS store_name
			,store_mdname			AS store_mdname
			,storeoffer_guid		AS storeoffer_guid
			,offer_title			AS offer_title
			,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
			,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
			,offer_terms			AS offer_terms
			,offer_coupon_code		AS offer_coupon_code
			,offer_affiliate_url	AS offer_affiliate_url
			,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
			,store_mdid
			,storecampaign_guid
			,store_offer_max_cash_back_desc
			,campaign_actual_city_name
			,storeoffer_guid		AS 	dealtype_guid
			,'offer'				AS 'dealtype'
		FROM dbo.vw_store_category_offer_info 
		WHERE city_unique_row = 1
		AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date
		----AND campaign_actual_city_mdname = ISNULL(@city_name, campaign_actual_city_mdname)	
		--AND (city_name = 'All Cities'
		--OR city_name = ISNULL(@city_name, city_name))

		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN

		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_all_city_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
							, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back, city_name,dealtype_guid, dealtype)
			SELECT 
				 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
				,image_url				AS image_url
				,logo_small_name		AS image_name
				,storetype				AS store_type
				,store_name				AS store_name
				,store_mdname			AS store_mdname
				,storeoffer_guid		AS storeoffer_guid
				,offer_title			AS offer_title
				,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
				,offer_terms			AS offer_terms
				,offer_coupon_code		AS offer_coupon_code
				,offer_affiliate_url	AS offer_affiliate_url
				,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
				,store_mdid
				,storecampaign_guid
				,store_offer_max_cash_back_desc
				,campaign_actual_city_name
				,storeoffer_guid		AS 	dealtype_guid
				,'offer'				AS 'dealtype'
			FROM dbo.vw_store_category_offer_info 
			WHERE city_unique_row = 1
			AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date
			----AND campaign_actual_city_mdname = ISNULL(@city_name, campaign_actual_city_mdname)	
			--AND (city_name = 'All Cities'
			--OR city_name = ISNULL(@city_name, city_name))

			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN
			INSERT INTO #tmp_all_city_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
							, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back, city_name,dealtype_guid, dealtype)
			SELECT 
				 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
				,image_url				AS image_url
				,logo_small_name		AS image_name
				,storetype				AS store_type
				,store_name				AS store_name
				,store_mdname			AS store_mdname
				,storeoffer_guid		AS storeoffer_guid
				,offer_title			AS offer_title
				,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
				,offer_terms			AS offer_terms
				,offer_coupon_code		AS offer_coupon_code
				,offer_affiliate_url	AS offer_affiliate_url
				,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
				,store_mdid
				,storecampaign_guid
				,store_offer_max_cash_back_desc
				,campaign_actual_city_name
				,storeoffer_guid		AS 	dealtype_guid
				,'offer'				AS 'dealtype'
			FROM dbo.vw_store_category_offer_info 
			WHERE city_unique_row = 1
			AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date
			AND storetype IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))
			----AND campaign_actual_city_mdname = ISNULL(@city_name, campaign_actual_city_mdname)	
			--AND (city_name = 'All Cities'
			--OR city_name = ISNULL(@city_name, city_name))

			SELECT @row_count = @@ROWCOUNT
		END
	END

	--final output
	SELECT
		 r_no
		,image_url
		,image_name
		,store_type
		,store_mdid
		,store_name
		,store_mdname
		,storeoffer_guid
		,offer_title
		,offer_start_date
		,offer_end_date
		,offer_cash_back
		,offer_terms
		,offer_coupon_code
		,offer_affiliate_url
		,offer_type
		,storecampaign_guid
		,city_name
		,dealtype_guid
		,dealtype
	FROM #tmp_all_city_deals A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_viewall_deals]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_deals @section = 'Popular', @filter = '', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'

	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_deals @section = 'All', @filter = '', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'

	DECLARE @row_count inT
	EXEC dbo.sp_get_viewall_deals @section = 'All', @filter = 'Fashion', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_get_viewall_deals]
(
	 @section		VARCHAR(10)
	,@filter		VARCHAR(200) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	--temp table
	DROP TABLE IF exists tempdb..#tmp_all_deals

	CREATE TABLE #tmp_all_deals 
	(
		r_no				INT,			image_url			VARCHAR(1000),		image_name			VARCHAR(100),	store_type					VARCHAR(100),	store_name		VARCHAR(500),		
		store_mdname		VARCHAR(500),	storeoffer_guid		VARCHAR(100),		offer_title			VARCHAR(1000), 	offer_start_date			VARCHAR(30),	offer_end_date	VARCHAR(30),
		offer_terms			VARCHAR(MAX),	offer_coupon_code	VARCHAR(50),		offer_affiliate_url	VARCHAR(MAX),	offer_type					VARCHAR(30),	store_mdid		VARCHAR(100),
		storecampaign_guid	VARCHAR(100),	offer_cash_back		VARCHAR(60) ,		dealtype_guid VARCHAR(100), dealtype VARCHAR(30)
	)

	IF @section = 'Popular'
	BEGIN
		INSERT INTO #tmp_all_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
						, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back,dealtype_guid, dealtype)
		SELECT 
			 TOP 10
			 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
			,image_url				AS image_url
			,logo_small_name		AS image_name
			,storetype				AS store_type
			,store_name				AS store_name
			,store_mdname			AS store_mdname
			,storeoffer_guid		AS storeoffer_guid
			,offer_title			AS offer_title
			,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
			,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
			,offer_terms			AS offer_terms
			,offer_coupon_code		AS offer_coupon_code
			,offer_affiliate_url	AS offer_affiliate_url
			,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
			,store_mdid
			,storecampaign_guid
			,store_offer_max_cash_back_desc
			,storeoffer_guid		AS 	dealtype_guid
			,'offer'				AS 'dealtype'
		FROM dbo.vw_store_category_offer_info 
		WHERE store_offer_unique_row = 1
		AND storeoffer_guid IS NOT NULL
		AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date

		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN

		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_all_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
							, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back,dealtype_guid, dealtype)
			SELECT 
				 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
				,image_url				AS image_url
				,logo_small_name		AS image_name
				,storetype				AS store_type
				,store_name				AS store_name
				,store_mdname			AS store_mdname
				,storeoffer_guid		AS storeoffer_guid
				,offer_title			AS offer_title
				,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
				,offer_terms			AS offer_terms
				,offer_coupon_code		AS offer_coupon_code
				,offer_affiliate_url	AS offer_affiliate_url
				,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
				,store_mdid
				,storecampaign_guid
				,store_offer_max_cash_back_desc
				,storeoffer_guid		AS 	dealtype_guid
				,'offer'				AS 'dealtype'
			FROM dbo.vw_store_category_offer_info 
			WHERE store_offer_unique_row = 1
			AND storeoffer_guid IS NOT NULL
			AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date

			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN
			INSERT INTO #tmp_all_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
							, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back,dealtype_guid, dealtype)
			SELECT 
				 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
				,image_url				AS image_url
				,logo_small_name		AS image_name
				,storetype				AS store_type
				,store_name				AS store_name
				,store_mdname			AS store_mdname
				,storeoffer_guid		AS storeoffer_guid
				,offer_title			AS offer_title
				,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
				,offer_terms			AS offer_terms
				,offer_coupon_code		AS offer_coupon_code
				,offer_affiliate_url	AS offer_affiliate_url
				,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
				,store_mdid
				,storecampaign_guid
				,store_offer_max_cash_back_desc
				,storeoffer_guid		AS 	dealtype_guid
				,'offer'				AS 'dealtype'
			FROM dbo.vw_store_category_offer_info 
			WHERE store_offer_unique_row = 1
			AND storeoffer_guid IS NOT NULL
			AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date
			AND storetype IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))

			SELECT @row_count = @@ROWCOUNT
		END
	END

	--final output
	SELECT
		 r_no
		,image_url
		,image_name
		,store_type
		,store_mdid
		,store_name
		,store_mdname
		,storeoffer_guid
		,offer_title
		,offer_start_date
		,offer_end_date
		,offer_cash_back
		,offer_terms
		,offer_coupon_code
		,offer_affiliate_url
		,offer_type
		,storecampaign_guid
		,dealtype_guid
		,dealtype
	FROM #tmp_all_deals A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_viewall_seasonaldeals]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*
	DECLARE @row_count inT
	EXEC sp_get_viewall_seasonaldeals @section = 'Popular', @filter = '', @festival_mdid = '', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'

	DECLARE @row_count inT
	EXEC sp_get_viewall_seasonaldeals @section = 'All', @filter = '', @festival_mdid = '5aa09e5c-ca0a-4a57-a8d4-649b1fbd7cf1', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'


*/
CREATE OR ALTER PROCEDURE [dbo].[sp_get_viewall_seasonaldeals]
(
	 @section		VARCHAR(10)
	,@filter		VARCHAR(200) = NULL
	,@festival_mdid	VARCHAR(100) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @festival_mdid = CASE WHEN ISNULL(@festival_mdid,'') = '' THEN NULL ELSE @festival_mdid END

	--temp table
	DROP TABLE IF exists tempdb..#tmp_all_seasonal_deals

	CREATE TABLE #tmp_all_seasonal_deals 
	(
		r_no				INT,			image_url			VARCHAR(1000),		image_name					VARCHAR(100),	store_type				VARCHAR(100),	store_name		VARCHAR(500),		
		store_mdname		VARCHAR(500),	storeoffer_guid		VARCHAR(100),		offer_title					VARCHAR(1000), 	offer_start_date		VARCHAR(30),	offer_end_date	VARCHAR(30),
		offer_terms			VARCHAR(MAX),	offer_coupon_code	VARCHAR(50),		offer_affiliate_url			VARCHAR(MAX),	offer_type				VARCHAR(30),	store_mdid		VARCHAR(100),
		storecampaign_guid	VARCHAR(100),	offer_cash_back		VARCHAR(60),		campaign_festival_name		VARCHAR(100) , dealtype_guid VARCHAR(100), dealtype VARCHAR(30)
	)

	IF @section = 'Popular'
	BEGIN
		INSERT INTO #tmp_all_seasonal_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
						, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back, campaign_festival_name,dealtype_guid, dealtype)
		SELECT 
			 TOP 10
			 ROW_NUMBER() OVER (ORDER BY offer_festival_offercondition_mdid) AS r_no
			,image_url				AS image_url
			,logo_small_name		AS image_name
			,storetype				AS store_type
			,store_name				AS store_name
			,store_mdname			AS store_mdname
			,storeoffer_guid		AS storeoffer_guid
			,offer_title			AS offer_title
			,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
			,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
			,offer_terms			AS offer_terms
			,offer_coupon_code		AS offer_coupon_code
			,offer_affiliate_url	AS offer_affiliate_url
			,CASE WHEN ROW_NUMBER() OVER (ORDER BY offer_festival_offercondition_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
			,store_mdid
			,storecampaign_guid
			,store_offer_max_cash_back_desc
			,offer_festival_display_name
			,storeoffer_guid		AS 	dealtype_guid
			,'offer'				AS 'dealtype'
		FROM dbo.vw_store_category_offer_info 
		WHERE store_offer_unique_row = 1
		AND offer_festival_offercondition_lkupmdid = @festival_mdid

		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN

		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_all_seasonal_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
							, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back, campaign_festival_name,dealtype_guid, dealtype)
			SELECT 
				 ROW_NUMBER() OVER (ORDER BY offer_festival_offercondition_mdid) AS r_no
				,image_url				AS image_url
				,logo_small_name		AS image_name
				,storetype				AS store_type
				,store_name				AS store_name
				,store_mdname			AS store_mdname
				,storeoffer_guid		AS storeoffer_guid
				,offer_title			AS offer_title
				,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
				,offer_terms			AS offer_terms
				,offer_coupon_code		AS offer_coupon_code
				,offer_affiliate_url	AS offer_affiliate_url
				,CASE WHEN ROW_NUMBER() OVER (ORDER BY offer_festival_offercondition_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
				,store_mdid
				,storecampaign_guid
				,store_offer_max_cash_back_desc
				,offer_festival_display_name
				,storeoffer_guid		AS 	dealtype_guid
				,'offer'				AS 'dealtype'
			FROM dbo.vw_store_category_offer_info 
			WHERE store_offer_unique_row = 1
			AND offer_festival_offercondition_lkupmdid = @festival_mdid

			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN
			INSERT INTO #tmp_all_seasonal_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
							, offer_terms, offer_coupon_code, offer_affiliate_url, offer_type, store_mdid, storecampaign_guid, offer_cash_back, campaign_festival_name,dealtype_guid, dealtype)
			SELECT 
				 ROW_NUMBER() OVER (ORDER BY offer_festival_offercondition_mdid) AS r_no
				,image_url				AS image_url
				,logo_small_name		AS image_name
				,storetype				AS store_type
				,store_name				AS store_name
				,store_mdname			AS store_mdname
				,storeoffer_guid		AS storeoffer_guid
				,offer_title			AS offer_title
				,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
				,offer_terms			AS offer_terms
				,offer_coupon_code		AS offer_coupon_code
				,offer_affiliate_url	AS offer_affiliate_url
				,CASE WHEN ROW_NUMBER() OVER (ORDER BY offer_festival_offercondition_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS offer_type--temp
				,store_mdid
				,storecampaign_guid
				,store_offer_max_cash_back_desc
				,offer_festival_display_name
				,storeoffer_guid		AS 	dealtype_guid
				,'offer'				AS 'dealtype'
			FROM dbo.vw_store_category_offer_info 
			WHERE store_offer_unique_row = 1
		    AND storetype IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))
			AND offer_festival_offercondition_lkupmdid = @festival_mdid

			SELECT @row_count = @@ROWCOUNT
		END
	END

	--final output
	SELECT
		 r_no
		,image_url
		,image_name
		,store_type
		,store_mdid
		,store_name
		,store_mdname
		,storeoffer_guid
		,offer_title
		,offer_start_date
		,offer_end_date
		,offer_cash_back
		,offer_terms
		,offer_coupon_code
		,offer_affiliate_url
		,offer_type
		,storecampaign_guid
		,campaign_festival_name
		,dealtype_guid
		,dealtype
	FROM #tmp_all_seasonal_deals A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_viewalldeals_deprecated]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @row_count inT
	EXEC [dbo].[sp_get_viewalldeals] @section = 'All', @filter = '', @city_name = 'bangalore', @festival_mdid = '', @limit_from = 1, @limit_to = 10, @row_count = @row_count OUTPUT
	SELECT @row_count  '@row_count'
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_get_viewalldeals_deprecated]
(
	 @section		VARCHAR(10)
	,@filter		VARCHAR(200) = NULL
	,@city_name		VARCHAR(30) = NULL
	,@festival_mdid	VARCHAR(100) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @city_name = CASE WHEN ISNULL(@city_name,'') = '' THEN NULL ELSE @city_name END
	SELECT @festival_mdid = CASE WHEN ISNULL(@festival_mdid,'') = '' THEN NULL ELSE @festival_mdid END

	--temp table
	DROP TABLE IF exists tempdb..#tmp_deals

	CREATE TABLE #tmp_deals 
	(
		r_no				INT,			image_url			VARCHAR(1000),		image_name			VARCHAR(100),	store_type					VARCHAR(100),	store_name		VARCHAR(500),		
		store_mdname		VARCHAR(500),	storeoffer_guid		VARCHAR(100),		offer_title			VARCHAR(1000), 	offer_start_date			VARCHAR(30),	offer_end_date	VARCHAR(30),
		offer_terms			VARCHAR(MAX),	offer_coupon_code	VARCHAR(50),		offer_affiliate_url	VARCHAR(MAX),	deal_type					VARCHAR(30),	store_mdid		VARCHAR(100),
		storecampaign_guid	VARCHAR(100),	offer_cash_back		VARCHAR(60),		city_name			VARCHAR(30),	campaign_festival_name		VARCHAR(100)
	)

	IF @section = 'Popular'
	BEGIN
		INSERT INTO #tmp_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
						, offer_terms, offer_coupon_code, offer_affiliate_url, deal_type, store_mdid, storecampaign_guid, offer_cash_back, city_name, campaign_festival_name)
		SELECT 
			 TOP 10
			 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
			,image_url				AS image_url
			,logo_small_name		AS image_name
			,storetype				AS store_type
			,store_name				AS store_name
			,store_mdname			AS store_mdname
			,storeoffer_guid		AS storeoffer_guid
			,offer_title			AS offer_title
			,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
			,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
			,offer_terms			AS offer_terms
			,offer_coupon_code		AS offer_coupon_code
			,offer_affiliate_url	AS offer_affiliate_url
			,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS deal_type--temp
			,store_mdid
			,storecampaign_guid
			,store_offer_max_cash_back_desc
			,campaign_actual_city_name
			,campaign_festival_display_name
		FROM dbo.vw_store_category_offer_info 
		WHERE store_offer_unique_row = 1
		AND storeoffer_guid IS NOT NULL
		AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date
		--AND campaign_actual_city_mdname = ISNULL(@city_name, campaign_actual_city_mdname)		
		AND ISNULL(campaign_festival_campaigncondition_lkupmdid,'') = ISNULL(@festival_mdid,ISNULL(campaign_festival_campaigncondition_lkupmdid,''))	

		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN

		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
							, offer_terms, offer_coupon_code, offer_affiliate_url, deal_type, store_mdid, storecampaign_guid, offer_cash_back, city_name, campaign_festival_name)
			SELECT 
				 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
				,image_url				AS image_url
				,logo_small_name		AS image_name
				,storetype				AS store_type
				,store_name				AS store_name
				,store_mdname			AS store_mdname
				,storeoffer_guid		AS storeoffer_guid
				,offer_title			AS offer_title
				,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
				,offer_terms			AS offer_terms
				,offer_coupon_code		AS offer_coupon_code
				,offer_affiliate_url	AS offer_affiliate_url
				,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS deal_type--temp
				,store_mdid
				,storecampaign_guid
				,store_offer_max_cash_back_desc
				,campaign_actual_city_name
				,campaign_festival_display_name
			FROM dbo.vw_store_category_offer_info 
			WHERE store_offer_unique_row = 1
			AND storeoffer_guid IS NOT NULL
			AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date
			--AND campaign_actual_city_mdname = ISNULL(@city_name, campaign_actual_city_mdname)
			--AND (city_name = 'All Cities'
			--OR city_name = ISNULL(@city_name, city_name))
			AND ISNULL(campaign_festival_campaigncondition_lkupmdid,'') = ISNULL(@festival_mdid,ISNULL(campaign_festival_campaigncondition_lkupmdid,''))

			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN
			INSERT INTO #tmp_deals (r_no, image_url, image_name, store_type, store_name, store_mdname, storeoffer_guid, offer_title, offer_start_date, offer_end_date
							, offer_terms, offer_coupon_code, offer_affiliate_url, deal_type, store_mdid, storecampaign_guid, offer_cash_back, city_name, campaign_festival_name)
			SELECT 
				 ROW_NUMBER() OVER (ORDER BY store_mdid) AS r_no
				,image_url				AS image_url
				,logo_small_name		AS image_name
				,storetype				AS store_type
				,store_name				AS store_name
				,store_mdname			AS store_mdname
				,storeoffer_guid		AS storeoffer_guid
				,offer_title			AS offer_title
				,CONVERT(VARCHAR(30),offer_start_date,106)		AS offer_start_date
				,CONVERT(VARCHAR(30),offer_end_date,106)		AS offer_end_date
				,offer_terms			AS offer_terms
				,offer_coupon_code		AS offer_coupon_code
				,offer_affiliate_url	AS offer_affiliate_url
				,CASE WHEN ROW_NUMBER() OVER (ORDER BY store_mdid) % 2 = 0 THEN 'Hot Deals' ELSE 'Flash Deals' END AS deal_type--temp
				,store_mdid
				,storecampaign_guid
				,store_offer_max_cash_back_desc
				,campaign_actual_city_name
				,campaign_festival_display_name
			FROM dbo.vw_store_category_offer_info 
			WHERE store_offer_unique_row = 1
			AND storeoffer_guid IS NOT NULL
			AND CONVERT(DATE,GETDATE()) BETWEEN offer_start_date AND offer_end_date
			--AND storetype IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))
			--AND campaign_actual_city_mdname = ISNULL(@city_name, campaign_actual_city_mdname)	
			AND ISNULL(campaign_festival_campaigncondition_lkupmdid,'') = ISNULL(@festival_mdid,ISNULL(campaign_festival_campaigncondition_lkupmdid,''))

			SELECT @row_count = @@ROWCOUNT
		END
	END

	--final output
	SELECT
		 r_no
		,image_url
		,image_name
		,store_type
		,store_mdid
		,store_name
		,store_mdname
		,storeoffer_guid
		,offer_title
		,offer_start_date
		,offer_end_date
		,offer_cash_back
		,offer_terms
		,offer_coupon_code
		,offer_affiliate_url
		,deal_type
		,storecampaign_guid
		,city_name
		,campaign_festival_name
	FROM #tmp_deals A
	WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_get_year]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_get_year]
AS
BEGIN

SET NOCOUNT ON

	SELECT 
		DISTINCT 
		YEAR(CreatedDateTime) AS history_yr
	FROM dbo.tblshoppingtrip (NOLOCK)
	ORDER BY YEAR(CreatedDateTime) DESC

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_grant_proc_execute_permission]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_grant_proc_execute_permission]
(
	@username VARCHAR(500)
)
AS
BEGIN

	DECLARE @STRSQL NVARCHAR(MAX)

	SET @USERNAME='[' + @username + '] '
	SET @STRSQL=''

	select @STRSQL+=CHAR(13)+'GRANT EXECUTE ON ['+ s.name+'].['+obj.name+'] TO'+@USERNAME+';'
	from
		sys.all_objects as obj
	inner join
		sys.schemas s ON obj.schema_id = s.schema_id
	where obj.type in ('P')
	AND s.NAME NOT IN ('SYS','INFORMATION_SCHEMA')

	select @STRSQL

	EXEC SP_EXECUTESQL @STRSQL

 END
GO
/****** Object:  StoredProcedure [dbo].[sp_put_contactus]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_put_contactus]
(
   @user_name			VARCHAR(100)	,
   @user_email_id		VARCHAR(100)	,
   @subject_id			VARCHAR(100)	,
   @subject_label		VARCHAR(500)	,
   @user_message		NVARCHAR(4000)	,
   @is_registered		BIT				,
   @status				BIT OUTPUT 
)
AS 
BEGIN

		DECLARE @user_guid varchar(100)

		IF	(@is_registered = 'true' )
			SELECT  @user_guid = user_guid FROM dbo.tbluser(NOLOCK) WHERE user_email_id = @user_email_id;
		ELSE
			SET @user_guid = NULL;


	   INSERT INTO dbo.tblcontactus
		(
			contactus_guid			, 
			user_guid				,
			registered_name			,
			registered_email_id		,
			subject_id				,
			subject_label			,
			user_message			,
			is_registered			,
			createddatetime			,
			createddatetimeutc		,
			updateddatetime			,
			updateddatetimeutc
		)
	   SELECT
			NEWID()					,
			@user_guid				,
			@user_name				,
			@user_email_id			,
			@subject_id				,
			@subject_label			,
			@user_message			,
			@is_registered			,
			GETDATE()				,
			GETUTCDATE()			,
			GETDATE()				,
			GETUTCDATE()

		IF @@ERROR =  0 
			SET @status = 1 ;
		ELSE 
			SET @status = 0;
END
GO
/****** Object:  StoredProcedure [dbo].[sp_put_subscription]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE 
		@status INT

	EXEC dbo.sp_put_subscription
		 @subscriptiopn_emailid = 'sakthiprku@gmail.com'
		,@status = @status OUTPUT

	SELECT @status
*/
CREATE OR ALTER PROC [dbo].[sp_put_subscription]
(
   @subscriptiopn_emailid	VARCHAR(100)	,
   @status					INT OUTPUT 
)
AS 
BEGIN

SET NOCOUNT ON

	DECLARE 
		@is_registered  INT 
	
	SELECT 
		@is_registered  = COUNT(1) 
	FROM dbo.tblsubscription (NOLOCK) 
	WHERE subscription_email_mdname = LOWER(@subscriptiopn_emailid)

	IF @is_registered > 0
	BEGIN
		SET @status = 2 -- already subscribed
		RETURN
	END 

	INSERT INTO dbo.tblsubscription
	(
		subscription_email_mdid,
		subscription_email_mdname,
		activeflag,
		createddatetime,
		createddatetimeutc,
		updateddatetime,
		updateddatetimeutc 
	)
	SELECT
		dbo.udf_get_mdid(@subscriptiopn_emailid),
		LOWER(@subscriptiopn_emailid),
		1						,
		GETDATE()				,
		GETUTCDATE()			,
		GETDATE()				,
		GETUTCDATE()
		
	IF @@ERROR =  0 
		SET @status = 1 -- success
	ELSE 
		SET @status = 0 -- failure

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_refresh_master_data]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_refresh_master_data]
AS
BEGIN

SET NOCOUNT ON

	BEGIN TRY

		DECLARE 
			@getdate	DATETIME = GETDATE(),
			@getutcdate	DATETIME = GETUTCDATE()

		--truncate staging table
		TRUNCATE TABLE dbo.tbl_stg_store_category_offer_info
		
		--load staging table
		INSERT INTO dbo.tbl_stg_store_category_offer_info
		(
			 store_mdid
			,store_mdname
			,store_name
			,base_url
			,image_url
			,logo_large_name
			,logo_medium_name
			,logo_small_name
			,storetype_mdid
			,storetype_mdname
			,store_type_lkupmdid
			,storetype
			,storetype_image_url
			,storetype_image_name
			,storetype_icon_url
			,storetype_icon_name
			,affiliate_url
			,storecampaign_guid
			,category
			,store_max_cash_back_desc
			,store_offer_max_cash_back_desc
			,campaign_max_cash_cashback
			,campaign_max_cash_cashback_sorted
			,campaign_max_percent_cashback_sorted

			,campaign_image_url
			,campaign_banner_1
			,campaign_banner_2
			,campaign_banner_3

			,is_top_store_cashback
			,is_top_brand
			,is_popular_brand
			,store_unique_row
			,store_store_type_unique_row
			,store_campaign_unique_row
			,store_total_active_campaign
			,storetype_total_active_campaign
			,storetype_total_active_offer
			,storetype_total_active_store
			,storeoffer_guid
			,offer_title
			,offer_start_date
			,offer_end_date
			,offer_terms
			,offer_coupon_code
			,offer_affiliate_url
			,offer_image_url
			,offer_banner_1
			,offer_banner_2
			,store_offer_unique_row
			,store_total_active_offer
			,store_total_active_offer_with_coupon
			
			,storecity_mdid
			,storecity_mdname
			,city_mdid
			,city_name
			,city_mdname			

			,campaign_city_mdid
			,campaign_city_mdname
			,campaign_actual_city_mdid
			,campaign_actual_city_name
			,campaign_actual_city_mdname

			,offer_city_mdid
			,offer_city_mdname
			,offer_actual_city_mdid
			,offer_actual_city_name
			,offer_actual_city_mdname

			,city_total_campaign
			,city_total_offer
			,city_unique_row

			,store_active_flag
			,campaign_active_flag
			,storetype_active_flag
			,offer_active_flag
			,active_flag
			,createddatetime
			,createddatetimeutc

			--festival
			,campaign_festival_campaigncondition_mdid
			,campaign_festival_campaigncondition_mdname
			,campaign_festival_campaigncondition_lkupmdid
			,campaign_festival_campaigncondition_lkupmdmdname
			,campaign_festival_start_date
			,campaign_festival_end_date
			,campaign_festival_display_name
			,offer_festival_offercondition_mdid
			,offer_festival_offercondition_mdname
			,offer_festival_offercondition_lkupmdid
			,offer_festival_offercondition_lkupmdmdname
			,offer_festival_start_date
			,offer_festival_end_date
			,offer_festival_display_name
			--festival
		)
		SELECT		
			STO.store_mdid			,
			STO.store_mdname		,
			STO.store_name			,
			STO.base_url			,
			STO.image_url			,
			STO.logo_large_name		,
			STO.logo_medium_name	,
			STO.logo_small_name		,
			TYP.storetype_mdid		,
			TYP.storetype_mdname	,
			TYP.store_type_lkupmdid	,
			LST.lkuplist_name				AS 'storetype',
			LST.image_url					AS 'storetype_image_url',
			LST.icon_name					AS 'storetype_image_name',
			CONCAT(LST.image_url, 'icon/')	AS 'storetype_icon_url',
			CONCAT('icon_',LST.icon_name)	AS 'storetype_icon_name',
			CPN.affiliate_url		,
			CPN.storecampaign_guid	,
			CPN.category			,	
			CASE 	
					WHEN CAP.comm_calc_type = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart') THEN CONCAT(floor(CAP.max_comm_payout),'% Rewards') 
					WHEN CAP.comm_calc_type = 'Percent' THEN CONCAT(floor(CAP.max_comm_payout),'% Cash Back') 

					WHEN CAP.comm_calc_type = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart') THEN CONCAT('Rs.',' ',floor(CAP.max_comm_payout),' ', 'Rewards')  
					WHEN CAP.comm_calc_type = 'Cash' THEN CONCAT('Rs.',' ',floor(CAP.max_comm_payout),' ', 'Cash Back')  
			END	AS 'store_max_cash_back_desc'								,

			CASE	
					WHEN OSFL.lkuplist_name = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart')  THEN CONCAT(floor(OSF.offer_user_cashback),'% Rewards')  
					WHEN OSFL.lkuplist_name = 'Percent' THEN CONCAT(floor(OSF.offer_user_cashback),'% Cash Back')  

					WHEN OSFL.lkuplist_name = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart')  THEN CONCAT('Rs.',' ',floor(OSF.offer_user_cashback),' ', 'Rewards')  
					WHEN OSFL.lkuplist_name = 'Cash' THEN CONCAT('Rs.',' ',floor(OSF.offer_user_cashback),' ', 'Cash Back')  
			END AS 'store_offer_max_cash_back_desc'		,
			/**** modified for avoid duplicates in showing max cashback uat.cazhon.com/godaddy.store store page 	**/
			CASE	
					WHEN CPNLkp.lkuplist_name = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart') THEN CONCAT(CONVERT(VARCHAR(50),floor(CPN.campaign_user_cashback)),'% Rewards')
					WHEN CPNLkp.lkuplist_name = 'Percent' THEN CONCAT(CONVERT(VARCHAR(50),floor(CPN.campaign_user_cashback)),'% Cash Back')
					
					WHEN CPNLkp.lkuplist_name = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart') THEN CONCAT('Rs.',' ',floor(CPN.campaign_user_cashback),' ', 'Rewards')
					WHEN CPNLkp.lkuplist_name = 'Cash' THEN CONCAT('Rs.',' ',floor(CPN.campaign_user_cashback),' ', 'Cash Back')
					
			END AS 'campaign_max_cash_cashback'						,
			CASE WHEN CAP.comm_calc_type = 'Cash' THEN ROW_NUMBER() OVER (ORDER BY CAP.max_comm_payout DESC) ELSE NULL END AS		'campaign_max_cash_cashback_sorted'		,
			CASE WHEN CAP.comm_calc_type = 'Percent' THEN ROW_NUMBER() OVER (ORDER BY CAP.max_comm_payout DESC) ELSE NULL END AS	'campaign_max_percent_cashback_sorted'		,

			CPN.image_url	AS campaign_image_url	,
			CPN.banner_1	AS campaign_banner_1	,
			CPN.banner_2	AS campaign_banner_2	,
			CPN.banner_3	AS campaign_banner_3	,

			ROW_NUMBER() OVER (PARTITION BY STO.store_mdid ORDER BY STO.store_mdid)													AS 'is_top_store_cashback',
			store_brand_ranking				AS 'is_top_brand'				,
			1								AS 'is_popular_brand'			,
			ROW_NUMBER() OVER (PARTITION BY STO.store_mdid ORDER BY STO.store_mdid)													AS 'store_unique_row',
			ROW_NUMBER() OVER (PARTITION BY STO.store_mdid,TYP.store_type_lkupmdid ORDER BY STO.store_mdid,TYP.store_type_lkupmdid)	AS 'store_store_type_unique_row',
			ROW_NUMBER() OVER (PARTITION BY STO.store_mdid,CPN.storecampaign_guid ORDER BY STO.store_mdid,CPN.storecampaign_guid)	AS 'store_campaign_unique_row',
			DENSE_RANK() OVER (PARTITION BY STO.store_mdid ORDER BY CPN.storecampaign_guid ASC) + DENSE_RANK() OVER (PARTITION BY STO.store_mdid ORDER BY CPN.storecampaign_guid DESC) - 1 AS store_total_active_campaign,
			CASE WHEN CPN.storecampaign_guid IS NOT NULL  THEN 
			DENSE_RANK() OVER (PARTITION BY TYP.store_type_lkupmdid ORDER BY CPN.storecampaign_guid ASC) + DENSE_RANK() OVER (PARTITION BY TYP.store_type_lkupmdid ORDER BY CPN.storecampaign_guid DESC) - 1 ELSE 0 END AS   'storetype_total_active_campaign',
			CASE WHEN OSF.storeoffer_guid IS NOT NULL  THEN 
			DENSE_RANK() OVER (PARTITION BY TYP.store_type_lkupmdid ORDER BY OSF.storeoffer_guid ASC) + DENSE_RANK() OVER (PARTITION BY TYP.store_type_lkupmdid ORDER BY OSF.storeoffer_guid DESC) - 1 ELSE 0 END AS  'storetype_total_active_offer',
			DENSE_RANK() OVER (PARTITION BY TYP.store_type_lkupmdid ORDER BY STO.store_mdid ASC) + DENSE_RANK() OVER (PARTITION BY TYP.store_type_lkupmdid ORDER BY STO.store_mdid DESC) - 1 'storetype_total_active_store',
			OSF.storeoffer_guid			AS	storeoffer_guid			,
			OSF.offer_title				AS	offer_title				,
			OSF.offer_start_date		AS	offer_start_date		,
			OSF.offer_end_date			AS	offer_end_date			,
			OSF.offer_terms				AS	offer_terms				,
			OSF.offer_coupon_code		AS	offer_coupon_code		,
			OSF.affiliate_url			AS	offer_affiliate_url		,
			OSF.image_url				AS	offer_image_url			,
			OSF.banner_1				AS	offer_banner_1			,
			OSF.banner_2				AS	offer_banner_2			,
			CASE WHEN OSF.storeoffer_guid IS NOT NULL THEN 
			ROW_NUMBER() OVER (PARTITION BY STO.store_mdid,OSF.storeoffer_guid ORDER BY STO.store_mdid,OSF.storeoffer_guid)	ELSE 0 END AS 'store_offer_unique_row',
			CASE WHEN OSF.storeoffer_guid IS NOT NULL THEN 
			DENSE_RANK() OVER (PARTITION BY STO.store_mdid ORDER BY OSF.storeoffer_guid ASC) + DENSE_RANK() OVER (PARTITION BY STO.store_mdid ORDER BY OSF.storeoffer_guid DESC) - 1 ELSE 0 END AS store_total_active_offer,
			CASE WHEN OSF.offer_coupon_code IS NOT NULL THEN 
			DENSE_RANK() OVER (PARTITION BY STO.store_mdid ORDER BY OSF.storeoffer_guid ASC) + DENSE_RANK() OVER (PARTITION BY STO.store_mdid ORDER BY OSF.storeoffer_guid DESC) - 1 END AS store_total_active_offer_with_coupon,
			
			--STC.storecity_mdid		AS 'storecity_mdid'			,
			--STC.storecity_mdname	AS 'storecity_mdname'		,
			--STC.store_city_lkupmdid	AS 'city_mdid'				,
			--STCL.lkuplist_name		AS 'city_name'				,
			--REPLACE(LOWER(STCL.lkuplist_name),' ','')		AS 'city_mdname',

			NULL					AS 'storecity_mdid'			,
			NULL					AS 'storecity_mdname'		,
			NULL					AS 'city_mdid'				,
			NULL					AS 'city_name'				,
			NULL					AS 'city_mdname'			,

			--CPN_STC.storecity_mdid		AS 'campaign_city_mdid'			,
			--CPN_STC.storecity_mdname	AS 'campaign_city_mdname'		,
			--CPN_STC.store_city_lkupmdid	AS 'campaign_actual_city_mdid'	,
			--CPN_STCL.lkuplist_name		AS 'campaign_actual_city_name'	,
			--REPLACE(LOWER(CPN_STCL.lkuplist_name),' ','')		AS 'campaign_actual_city_mdname',
			--OSF_STC.storecity_mdid		AS 'offer_city_mdid'		,
			--OSF_STC.storecity_mdname	AS 'offer_city_mdname'		,
			--OSF_STC.store_city_lkupmdid	AS 'offer_actual_city_mdid'	,
			--OSF_STCL.lkuplist_name		AS 'offer_actual_city_name'	,
			--REPLACE(LOWER(OSF_STCL.lkuplist_name),' ','')		AS 'offer_actual_city_mdname',
			NULL AS campaign_city_mdid,
			NULL AS campaign_city_mdname,
			NULL AS campaign_actual_city_mdid,
			NULL AS campaign_actual_city_name,
			NULL AS campaign_actual_city_mdname,
			NULL AS offer_city_mdid,
			NULL AS offer_city_mdname,
			NULL AS offer_actual_city_mdid,
			NULL AS offer_actual_city_name,
			NULL AS offer_actual_city_mdname,

--			COUNT_BIG(CPN_STC.storecampaign_guid) OVER (PARTITION BY CPN_STC.store_city_lkupmdid)		AS 'city_total_campaign',
--			COUNT_BIG(OSF_STC.storecampaign_guid) OVER (PARTITION BY OSF_STC.store_city_lkupmdid)		AS 'city_total_offer',
			--CASE WHEN CPN_STC.storecampaign_guid IS NOT NULL  
			--THEN DENSE_RANK() OVER (PARTITION BY CPN_STC.store_city_lkupmdid ORDER BY CPN_STC.storecampaign_guid ASC) 
			--+ DENSE_RANK() OVER (PARTITION BY CPN_STC.storecampaign_guid ORDER BY CPN_STC.store_city_lkupmdid DESC) - 1 ELSE 0 END AS   'city_total_campaign',
			NULL as 'city_total_campaign',
			--CASE WHEN OSF_STC.storecampaign_guid IS NOT NULL  
			--THEN DENSE_RANK() OVER (PARTITION BY OSF_STC.store_city_lkupmdid ORDER BY OSF_STC.storecampaign_guid ASC) 
			--+ DENSE_RANK() OVER (PARTITION BY OSF_STC.storecampaign_guid ORDER BY OSF_STC.store_city_lkupmdid DESC) - 1 ELSE 0 END AS  'city_total_offer',
			NULL as 'city_total_offer',

--			ROW_NUMBER() OVER (PARTITION BY CPN_STCL.lkuplist_name,OSF.storeoffer_guid ORDER BY CPN_STCL.lkuplist_name)	 AS 'city_unique_row',
			NULL AS 'city_unique_row',
			--CASE WHEN OSF.storeoffer_guid IS NOT NULL THEN  RANK() OVER (PARTITION BY CPN_STCL.lkuplist_name ORDER BY CPN_STCL.lkuplist_name)	ELSE 0 END AS 'city_unique_row',

			STO.active_flag			AS 'store_active_flag'		,
			CPN.active_flag			AS 'campaign_active_flag'	,
			TYP.active_flag			AS 'storetype_active_flag'	,
			OSF.active_flag			AS 'offer_active_flag'
			,1 AS active_flag
			,@getdate
			,@getutcdate

			--festival
			,CMPL.campaigncondition_mdid AS campaign_festival_campaigncondition_mdid
			,CMPL.campaigncondition_mdname AS campaign_festival_campaigncondition_mdname
			,CMPL.campaigncondition_lkupmdid AS	campaign_festival_campaigncondition_lkupmdid

			,CMPL.festival_mdname AS campaign_festival_campaigncondition_lkupmdmdname
			,CMPL.start_date AS campaign_festival_start_date
			,CMPL.end_date AS campaign_festival_end_date
			,CMPL.festival_name AS campaign_festival_display_name


			,OFPL.offercondition_mdid AS offer_festival_offercondition_mdid
			,OFPL.offercondition_mdname AS offer_festival_offercondition_mdname
			,OFPL.offercondition_lkupmdid AS	offer_festival_offercondition_lkupmdid

			,OFPL.festival_mdname AS offer_festival_offercondition_lkupmdmdname
			,OFPL.start_date AS offer_festival_start_date
			,OFPL.end_date AS offer_festival_end_date
			,OFPL.festival_name AS offer_festival_display_name

			--,NULL AS offer_festival_offercondition_mdid
			--,NULL AS offer_festival_offercondition_mdname
			--,NULL AS	offer_festival_offercondition_lkupmdid

			--,NULL AS offer_festival_offercondition_lkupmdmdname
			--,NULL AS offer_festival_start_date
			--,NULL AS offer_festival_end_date
			--,NULL AS offer_festival_display_name

			--festival

		FROM		dbo.tblstore					STO	(NOLOCK)		
		LEFT JOIN	dbo.tblstorecampaign			CPN	(NOLOCK)
		ON			STO.store_mdid				=	CPN.store_mdid
		AND			CPN.active_flag				=	1	
		LEFT Join	dbo.tbllkuplist					CPNLkp	(NOLOCK)
		on			CPN.comm_calc_type_lkupmdid =	CPNLkp.lkuplist_mdid
		LEFT JOIN	dbo.vw_active_store_offer		OSF	(NOLOCK)
		ON			STO.store_mdid				=	OSF.store_mdid
		LEFT JOIN	dbo.tbllkuplist					OSFL (NOLOCK)
		ON			OSF.comm_calc_type_lkupmdid	=	OSFL.lkuplist_mdid
		AND			OSF.active_flag				=	1
		LEFT JOIN 	[dbo].[vw_active_store_type]	TYP (NOLOCK)
--		LEFT JOIN 	dbo.tblstoretype				TYP (NOLOCK)
		ON			STO.store_mdid				=	TYP.store_mdid	
		AND			TYP.active_flag				=	1
		LEFT JOIN	dbo.tbllkuplist					LST (NOLOCK)
		ON			LST.lkuplist_mdid			=	TYP.store_type_lkupmdid
		LEFT JOIN 	vw_storecampaignmaxpayout		CAP
		ON			STO.store_mdid				=	CAP.store_mdid
		--LEFT JOIN	dbo.tblstorecity				STC (NOLOCK)
		--ON			STC.store_mdid				=	STO.store_mdid
		--AND			STC.storecampaign_guid		IS NULL
		--AND			STC.active_flag				=	1
		--LEFT JOIN	dbo.tbllkuplist					STCL (NOLOCK)
		--ON			STCL.lkuplist_mdid			=	STC.store_city_lkupmdid

		--LEFT JOIN	dbo.tblstorecity				CPN_STC (NOLOCK)
		--ON			CPN_STC.store_mdid			=	STO.store_mdid
		--AND			CPN_STC.storecampaign_guid	=	CPN.storecampaign_guid
		--AND			CPN_STC.active_flag			=	1
		--AND			CPN_STC.storecity_mdname	NOT LIKE '%all cities%'
		--LEFT JOIN	dbo.tbllkuplist					CPN_STCL (NOLOCK)
		--ON			CPN_STCL.lkuplist_mdid		=	CPN_STC.store_city_lkupmdid
	
		--LEFT JOIN	dbo.tblstorecity				OSF_STC (NOLOCK)
		--ON			OSF_STC.store_mdid			=	STO.store_mdid
		--anD			OSF_STC.storeoffer_guid		=	OSF.storeoffer_guid
		--AND			OSF_STC.active_flag			=	1
		--AND			OSF_STC.storecity_mdname	NOT LIKE '%all cities%'
		--LEFT JOIN	dbo.tbllkuplist					OSF_STCL (NOLOCK)
		--ON			OSF_STCL.lkuplist_mdid		=	OSF_STC.store_city_lkupmdid

		--festival
		LEFT JOIN	[dbo].[vw_active_festivals_campaign]		CMPL (NOLOCK)
		ON			CMPL.storecampaign_guid		=	CPN.storecampaign_guid

		LEFT JOIN	[dbo].[vw_active_festivals_offer]		OFPL (NOLOCK)
		ON			OFPL.storeoffer_guid		=	OSF.storeoffer_guid
		

		--LEFT JOIN	dbo.tbllkuplist					CMPL (NOLOCK)
		--ON			CMPL.lkuplist_mdid			=	CMPC.campaigncondition_lkupmdid
		--AND			CONVERT(DATE,GETDATE())	BETWEEN CMPL.start_date AND CMPL.end_date
		--AND			(CMPL.start_date IS NOT NULL AND CMPL.end_date IS NOT NULL)
		
		--festival

		WHERE		STO.active_flag				=	1
		AND			(CPN.active_flag			=   1 OR OSF.active_flag =1)

		PRINT 'No: of records inserted into dbo.tbl_stg_store_category_offer_info - ' + CONVERT(VARCHAR,@@ROWCOUNT)

		--*************PENDING - do data validation & cleansing

		--truncate final table
		TRUNCATE TABLE dbo.tbl_store_category_offer_info

		--load final table froms staging table
		INSERT INTO dbo.tbl_store_category_offer_info
		(
			 store_mdid
			,store_mdname
			,store_name
			,base_url
			,image_url
			,logo_large_name
			,logo_medium_name
			,logo_small_name
			,storetype_mdid
			,storetype_mdname
			,store_type_lkupmdid
			,storetype
			,storetype_image_url
			,storetype_image_name
			,storetype_icon_url
			,storetype_icon_name
			,affiliate_url
			,storecampaign_guid
			,category
			,store_max_cash_back_desc
			,store_offer_max_cash_back_desc
			,campaign_max_cash_cashback
			,campaign_max_cash_cashback_sorted
			,campaign_max_percent_cashback_sorted

			,campaign_image_url
			,campaign_banner_1
			,campaign_banner_2
			,campaign_banner_3

			,is_top_store_cashback
			,is_top_brand
			,is_popular_brand
			,store_unique_row
			,store_store_type_unique_row
			,store_campaign_unique_row
			,store_total_active_campaign
			,storetype_total_active_campaign
			,storetype_total_active_offer
			,storetype_total_active_store
			,storeoffer_guid
			,offer_title
			,offer_start_date
			,offer_end_date
			,offer_terms
			,offer_coupon_code
			,offer_affiliate_url
			,offer_image_url
			,offer_banner_1
			,offer_banner_2
			,store_offer_unique_row
			,store_total_active_offer
			,store_total_active_offer_with_coupon
			,storecity_mdid
			,storecity_mdname
			,city_mdid
			,city_name
			,city_mdname
			
			,campaign_city_mdid
			,campaign_city_mdname
			,campaign_actual_city_mdid
			,campaign_actual_city_name
			,campaign_actual_city_mdname

			,offer_city_mdid
			,offer_city_mdname
			,offer_actual_city_mdid
			,offer_actual_city_name
			,offer_actual_city_mdname

			,city_total_campaign
			,city_total_offer
			,city_unique_row

			,store_active_flag
			,campaign_active_flag
			,storetype_active_flag
			,offer_active_flag
			,active_flag
			,createddatetime
			,createddatetimeutc

			--festival
			,campaign_festival_campaigncondition_mdid
			,campaign_festival_campaigncondition_mdname
			,campaign_festival_campaigncondition_lkupmdid
			,campaign_festival_campaigncondition_lkupmdmdname
			,campaign_festival_start_date
			,campaign_festival_end_date
			,campaign_festival_display_name
			,offer_festival_offercondition_mdid
			,offer_festival_offercondition_mdname
			,offer_festival_offercondition_lkupmdid
			,offer_festival_offercondition_lkupmdmdname
			,offer_festival_start_date
			,offer_festival_end_date
			,offer_festival_display_name
			--festival
		)
		SELECT
			 store_mdid
			,store_mdname
			,store_name
			,base_url
			,image_url
			,logo_large_name
			,logo_medium_name
			,logo_small_name
			,storetype_mdid
			,storetype_mdname
			,store_type_lkupmdid
			,storetype
			,storetype_image_url
			,storetype_image_name
			,storetype_icon_url
			,storetype_icon_name
			,affiliate_url
			,storecampaign_guid
			,category
			,store_max_cash_back_desc
			,store_offer_max_cash_back_desc
			,campaign_max_cash_cashback
			,campaign_max_cash_cashback_sorted
			,campaign_max_percent_cashback_sorted

			,campaign_image_url
			,campaign_banner_1
			,campaign_banner_2
			,campaign_banner_3

			,is_top_store_cashback
			,is_top_brand
			,is_popular_brand
			,store_unique_row
			,store_store_type_unique_row
			,store_campaign_unique_row
			,store_total_active_campaign
			,storetype_total_active_campaign
			,storetype_total_active_offer
			,storetype_total_active_store
			,storeoffer_guid
			,offer_title
			,offer_start_date
			,offer_end_date
			,offer_terms
			,offer_coupon_code
			,offer_affiliate_url
			,offer_image_url
			,offer_banner_1
			,offer_banner_2
			,store_offer_unique_row
			,store_total_active_offer
			,store_total_active_offer_with_coupon
			,storecity_mdid
			,storecity_mdname
			,city_mdid
			,city_name
			,city_mdname

			,campaign_city_mdid
			,campaign_city_mdname
			,campaign_actual_city_mdid
			,campaign_actual_city_name
			,campaign_actual_city_mdname

			,offer_city_mdid
			,offer_city_mdname
			,offer_actual_city_mdid
			,offer_actual_city_name
			,offer_actual_city_mdname

			,city_total_campaign
			,city_total_offer
			,city_unique_row

			,store_active_flag
			,campaign_active_flag
			,storetype_active_flag
			,offer_active_flag
			,active_flag
			,createddatetime
			,createddatetimeutc

			--festival
			,campaign_festival_campaigncondition_mdid
			,campaign_festival_campaigncondition_mdname
			,campaign_festival_campaigncondition_lkupmdid
			,campaign_festival_campaigncondition_lkupmdmdname
			,campaign_festival_start_date
			,campaign_festival_end_date
			,campaign_festival_display_name
			,offer_festival_offercondition_mdid
			,offer_festival_offercondition_mdname
			,offer_festival_offercondition_lkupmdid
			,offer_festival_offercondition_lkupmdmdname
			,offer_festival_start_date
			,offer_festival_end_date
			,offer_festival_display_name
			--festival

		FROM dbo.tbl_stg_store_category_offer_info (NOLOCK)
		WHERE active_flag = 1

		PRINT 'No: of records inserted into dbo.tbl_store_category_offer_info - ' + CONVERT(VARCHAR,@@ROWCOUNT)

		--DBCC SHRINKFILE('cazhon_log',1)--we have space issue in F: drive due to log file

	END TRY
	BEGIN CATCH
	
		DECLARE @error_ln INT, @error_msg VARCHAR(500)

		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()

		RAISERROR('%s',16,1,@error_msg)
		RETURN

	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_save_cashbackstatus]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROC [dbo].[sp_save_cashbackstatus]
(
	 @globalpostbackstatus	VARCHAR(100)
	,@shoppingtripstatus	VARCHAR(100)
	,@vendorname			VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	DECLARE
		 @globalpostbackstatus_lkupmdid VARCHAR(100)
		,@shoppingtripstatus_lkupmdid	VARCHAR(100)
	
	--get global postback status lookup mdid
	SELECT 
		@globalpostbackstatus_lkupmdid =  ll.lkuplist_mdid
	FROM dbo.tbllkuplist ll (NOLOCK)
		INNER JOIN dbo.tbllkupgroupcode lg (NOLOCK)
			ON lg.lkupgroupcode_mdid = ll.lkupgroupcode_mdid
			AND lg.lkupgroupcode_code = '@globalpostbackstatus'
	WHERE ll.lkuplist_name = @globalpostbackstatus

	--get shopping trip status lookup mdid
	SELECT 
		@shoppingtripstatus_lkupmdid =  ll.lkuplist_mdid
	FROM dbo.tbllkuplist ll (NOLOCK)
		INNER JOIN dbo.tbllkupgroupcode lg (NOLOCK)
			ON lg.lkupgroupcode_mdid = ll.lkupgroupcode_mdid
			AND lg.lkupgroupcode_code = '@shoppingtripstatus'
	WHERE ll.lkuplist_name = @shoppingtripstatus

	IF EXISTS (SELECT 1 FROM dbo.tblcashbackstatus (NOLOCK) 
		WHERE globalpostbackstatus_lkupmdid = @globalpostbackstatus_lkupmdid AND shoppingtripstatus_lkupmdid = @shoppingtripstatus_lkupmdid 
		AND vendorname = @vendorname)
	BEGIN
		RAISERROR('Global Postback Status & Shopping Trip Status combination already exists for the Vendor(%s)',16,1,@vendorname)
		RETURN
	END
	ELSE
	BEGIN
		INSERT INTO dbo.tblcashbackstatus (globalpostbackstatus_lkupmdid, shoppingtripstatus_lkupmdid, active_flag, createddatetime, vendorname)
		SELECT @globalpostbackstatus_lkupmdid, @shoppingtripstatus_lkupmdid, 1, GETDATE(), @vendorname
	END

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_save_shoppingtrip]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_save_shoppingtrip]
(
	 @storecampaign_guid VARCHAR(100)
  	,@user_guid	VARCHAR(100)
	,@store_mdid VARCHAR(100)
	,@storeoffer_guid VARCHAR(100)
	,@sub_id VARCHAR(100)
	,@affiliate_url VARCHAR(4000)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is being called when "Shop Now" button is clicked from any store page */

	BEGIN TRY

		DECLARE 
			@shoppingtripstatus_lkupmdid VARCHAR(100)

		/* get the shoppingtrip status - Pending lkupmdid */
		SELECT 
			@shoppingtripstatus_lkupmdid = LKP.lkuplist_mdid
		FROM dbo.tbllkuplist LKP (NOLOCK) 
			INNER JOIN dbo.tbllkupgroupcode GRP (NOLOCK) 
				ON GRP.lkupgroupcode_mdid = LKP.lkupgroupcode_mdid
				AND GRP.lkupgroupcode_code = '@shoppingtripstatus'
				AND LKP.lkuplist_name = 'Pending'

		/* save the details in tblshoppingtrip table */
		INSERT INTO dbo.tblshoppingtrip
		(
			 storecampaign_guid
			,user_guid
			,store_mdid
			,storeoffer_guid
			,sub_id
			,cashback_amt
			,shoppingtripstatus_lkupmdid
			,affiliate_url
			,createddatetime
			,createddatetimeutc
			,is_cashback_updated
			,timestamp_cnt
		)
		SELECT
			 @storecampaign_guid
			,@user_guid
			,@store_mdid
			,@storeoffer_guid
			,@sub_id
			,NULL as cashback_amt
			,@shoppingtripstatus_lkupmdid
			,@affiliate_url
			,GETDATE() as createddatetime
			,GETDATE() as createddatetimeutc
			,0 as is_cashback_updated
			,1 as timestamp_cnt

		IF @@ERROR =  0 
			SELECT @status = 1--success
		ELSE 
			SELECT @status = 0--failure

	END TRY
	BEGIN CATCH
	
		DECLARE @error_ln INT, @error_msg VARCHAR(500)

		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()

		SET @status = 0--failure

		RAISERROR('%s',16,1,@error_msg)
		RETURN
	
	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_save_user_bank_details]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_save_user_bank_details]
(
  	@user_guid			VARCHAR(100),
	@ifsc_code			VARCHAR(50)	,
	@bank_name			VARCHAR(50)	,
	@account_number		VARCHAR(50)	,
	@beneficiary_name	VARCHAR(50)	,
	@bank_state			VARCHAR(50)	,
	@bank_city			VARCHAR(50)	,
	@bank_addresss		VARCHAR(500),
	@bank_district		VARCHAR(50)	,
	@bank_branch		VARCHAR(50)	,
	@bank_center		VARCHAR(50)	,
	@bank_json			VARCHAR(4000),
	@status				INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to save the user bank details. User > My Account > Cash Withdraw */

	SELECT @status = 0 -- failure

	BEGIN TRY

		BEGIN TRAN

			/* check if the bank account details already saved for the member */
			IF EXISTS(SELECT 1 FROM dbo.tbluserbank (NOLOCK) WHERE user_guid = @user_guid AND ifsc_code = @ifsc_code AND account_number = @account_number)
			BEGIN
				SELECT @user_guid = @user_guid
			END
			ELSE
			BEGIN
				INSERT INTO dbo.tbluserbank
				(
					 user_bank_guid
					,user_guid
					,ifsc_code
					,bank_name
					,account_number
					,beneficiary_name
					,bank_state
					,bank_city
					,bank_addresss
					,bank_district
					,bank_branch		
					,bank_center			
					,bank_json			
					,activeflag
					,createddatetime
					,createddatetimeutc
				)
				SELECT
					 NEWID() as user_bank_guid
					,@user_guid
					,@ifsc_code
					,@bank_name
					,@account_number
					,@beneficiary_name
					,@bank_state			
					,@bank_city			
					,@bank_addresss
					,@bank_district
					,@bank_branch		
					,@bank_center
					,@bank_json
					,1 as activeflag			
					,GETDATE() as createddatetime		
					,GETUTCDATE() as createddatetimeutc
			END

			IF @@ERROR =  0 
				SELECT @status = 1 -- success
			ELSE 
				SELECT @status = 0 -- failure

		COMMIT TRAN

	END TRY 
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_save_user_email_notification]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @status INT
	EXEC dbo.sp_save_user_email_notification
		 @user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
		,@reference_type = 'Shopping Trip'
		,@reference_id = '93'
		,@email_template_nm = 'shopping_trip'
		,@status = @status OUTPUT
*/

CREATE OR ALTER PROCEDURE [dbo].[sp_save_user_email_notification]
(
    @user_guid VARCHAR(100)
   ,@reference_type VARCHAR(100) -- this could be SHOPPING TRIP/WELCOME BONUS
   ,@reference_id VARCHAR(100) -- this id should be relavent to reference_type
   ,@email_template_nm VARCHAR(120)
   ,@status INT OUTPUT
)
AS 
BEGIN

SET NOCOUNT ON

	/*this proc is called to save the details which are requried for email notification  */

	BEGIN TRY

		BEGIN TRAN
			
			DECLARE
				 @user_email_id VARCHAR(100)
				,@user_nm VARCHAR(200)
				,@email_template_guid VARCHAR(100)
				,@email_body NVARCHAR(MAX)

			/* get the user details from tbluser based on user_guid */
			SELECT 
				 @user_email_id = user_email_id
				,@user_nm = CASE WHEN ISNULL(user_first_name,'') = '' THEN user_email_id ELSE CONCAT(user_first_name,' ', user_last_name) END
			FROM dbo.tbluser (NOLOCK)
			WHERE user_guid = @user_guid 

			/* get email template information */
			SELECT
				 @email_template_guid = email_template_guid
				,@email_body = email_template_body
			FROM dbo.tbl_email_template (NOLOCK)
			WHERE email_template_nm = @email_template_nm

			/* get template dynamic variables */ -- TEMPORARILY COMMENTED - CHANGE AS DYNAMIC USING LOOP RATHER THAN HARDCODIGN LIKE BELOW
			--SELECT
			--	ROW_NUMBER() OVER (ORDER BY email_template_variable_guid) AS row_num
			--	,variable_nm
			--FROM dbo.tbl_email_template_variable (NOLOCK) 
			--WHERE email_template_guid = @email_template_guid

			--if the details are pushed from shopping trip proc
			IF @reference_type = 'Shopping Trip'
			BEGIN
				DECLARE @shoppingtrip_amt VARCHAR(20), @shoppingtrip_status VARCHAR(100)

				SELECT 
					@shoppingtrip_amt = ISNULL(SHP.cashback_amt,0)
					,@shoppingtrip_status = LKP.lkuplist_name
				FROM dbo.tblshoppingtrip SHP (NOLOCK)
					INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
						ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
				WHERE SHP.shoppingtrip_id = @reference_id

				SELECT @email_body 
					= REPLACE(REPLACE(REPLACE(REPLACE(@email_body,'@@USER_NM',@user_nm),'@@SHOPPINGTRIP_ID',@reference_id)
														,'@@AMOUNT',@shoppingtrip_amt),'@@STATUS',@shoppingtrip_status)
			END

			/* save the details in dbo.tbluseremailnotification based on input from Batch Processing/UI */

			INSERT INTO dbo.tbluseremailnotification
			(
				 email_date
				,user_guid
				,user_email_id
				,reference_type
				,reference_id
				,email_template_guid
				,email_body
				,is_email_sent
				,created_by
				,createddatetime
				,createddatetimeutc
			)
			SELECT 
				 GETDATE() AS email_date
				,@user_guid
				,@user_email_id
				,@reference_type
				,@reference_id
				,@email_template_guid
				,@email_body
				,0 AS is_email_sent
				,'AUTO' AS created_by
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc
			
			PRINT 'No: of records inserted into dbo.tbluseremailnotification : ' + CONVERT(VARCHAR,@@ROWCOUNT)
			
			IF @@ERROR = 0
				SELECT @status = 1 --success
			ELSE
				SELECT @status = 0 --failure

		COMMIT TRAN

	END TRY

	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure
	
	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_save_user_payment_request]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_save_user_payment_request]
(
  	 @user_guid VARCHAR(100)
	,@user_bank_guid VARCHAR(100)
	,@ifsc_code VARCHAR(50)
	,@bank_name VARCHAR(50)
	,@account_number VARCHAR(50)
	,@beneficiary_name VARCHAR(50)
	,@bank_state VARCHAR(50)
	,@bank_city VARCHAR(50)
	,@bank_addresss VARCHAR(500)
	,@bank_district VARCHAR(50)
	,@bank_branch VARCHAR(50)
	,@bank_center VARCHAR(50)
	,@avail_withdrawal_amount DECIMAL(18,2) 
	,@request_withdrawal_amount	DECIMAL(18,2)
	,@balance_withdrawal_amount DECIMAL(18,2)
	,@status INT OUTPUT 
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to save the user payment requests User > My Account > Cash Withdraw */

	SELECT @status = 0 -- failure

	BEGIN TRY  
		
		IF (((@request_withdrawal_amount + @balance_withdrawal_amount) != @avail_withdrawal_amount) OR (@avail_withdrawal_amount < 0))
			RETURN	@status -- failure
			
		IF EXISTS (SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE user_guid = @user_guid AND available_withdrawl_cash_amt <= @balance_withdrawal_amount) 
		BEGIN
			SELECT @status = 0 -- failure
		END
		ELSE
		BEGIN

			BEGIN TRAN 

				/* get cashback "processing" status lkupid */

				DECLARE @payment_status_lkupid VARCHAR(100)

				SELECT
					@payment_status_lkupid = lkuplist_mdid
				FROM dbo.tbllkuplist LKP (NOLOCK)
				WHERE LKP.lkuplist_code = '@cashbackstatus_processing'

				UPDATE USR SET
					USR.available_withdrawl_cash_amt = @balance_withdrawal_amount
				FROM dbo.tbluser USR
				WHERE USR.user_guid = @user_guid

				INSERT INTO dbo.tbluserpayment
				(
					user_payment_guid		,
					user_bank_guid			,
					user_guid				,
					ifsc_code				,
					bank_name				,
					account_number			,
					beneficiary_name		,
					bank_state				,
					bank_city				,
					bank_addresss			,
					bank_district			,
					bank_branch				,
					bank_center				,
					payment_status_lkupid	,
					avail_withdrawal_amount	, 
					request_withdrawal_amount,	
					balance_withdrawal_amount,	
					activeflag				,
					createddatetime			,
					createddatetimeutc
				)
				VALUES
				(
					NEWID()					,
					@user_bank_guid			,
					@user_guid				,
					@ifsc_code				,
					@bank_name				,
					@account_number			,
					@beneficiary_name		,
					@bank_state				,
					@bank_city				,
					@bank_addresss			,
					@bank_district			,
					@bank_branch			,
					@bank_center			,
					@payment_status_lkupid	,
					@avail_withdrawal_amount,
					@request_withdrawal_amount,
					@balance_withdrawal_amount,
					1						,	
					CONVERT(datetime, SWITCHOFFSET(GETDATE(), DATEPART(TZOFFSET, GETDATE() AT TIME ZONE 'India Standard Time'))),
					CONVERT(datetime, SWITCHOFFSET(GETDATE(), DATEPART(TZOFFSET, GETDATE() AT TIME ZONE 'India Standard Time')))
				)

				IF @@ERROR =  0 
					SELECT @status = 1 -- success
				ELSE 
					SELECT @status = 0 -- failure
				END

			COMMIT TRAN
	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_save_user_profile]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_save_user_profile]
(
	 @user_email_id			VARCHAR(100)
	,@user_first_name		VARCHAR(100)
	,@user_last_name		VARCHAR(100)
	,@phone_number			VARCHAR(15)
	,@user_pwd				VARCHAR(200)
	,@userlogintype_name	VARCHAR(50)
	,@pic_name				VARCHAR(15)
	,@address_1				VARCHAR(50)
	,@address_2				VARCHAR(250)
	,@address_3				VARCHAR(250)
	,@city_name				VARCHAR(100)
	,@state_code			VARCHAR(100)
	,@state_name			VARCHAR(100)
	,@country_name			VARCHAR(100)
	,@zip_code				VARCHAR(10)
	,@status				BIT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is being called from "Join now" button in Registration page */

	BEGIN TRY

		DECLARE
			 @user_guid				VARCHAR(100) = NEWID()
			,@createddatetime		DATETIME = GETDATE()
			,@createddatetimeutc	DATETIME = GETUTCDATE()

		/* check if the emailid is already exists */
		IF EXISTS(SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE user_email_id = @user_email_id)
		BEGIN
			RAISERROR('Email(%s) already exists',16,1,@user_email_id)
			RETURN
		END

		/* save the details in tbluser based on the inputs from UI */

		INSERT INTO dbo.tbluser
		(
			 user_guid
			,user_mdid
			,user_email_id
			,user_first_name
			,user_last_name
			,phone_number
			,email_verified
			,phone_verified
			,user_pwd
			,userlogintype_name
			,last_login_datetime
			,pic_name
			,activeflag
			,accountactiveflag
			,createddatetime
			,createddatetimeutc
			,updateddatetime
			,updateddatetimeutc
		) 
		SELECT
			 @user_guid
			,dbo.udf_get_mdid(@user_guid)
			,@user_email_id
			,@user_first_name
			,@user_last_name
			,@phone_number
			,NULL AS email_verified
			,NULL AS phone_verified
			,@user_pwd
			,@userlogintype_name
			,NULL AS last_login_datetime
			,@pic_name
			,1 AS activeflag
			,1 AS accountactiveflag
			,@createddatetime AS createddatetime
			,@createddatetimeutc AS createddatetimeutc
			,@createddatetime AS updateddatetime
			,@createddatetimeutc AS updateddatetimeutc

		/* call common proc to generate referral_code*/
		DECLARE @referral_code VARCHAR(8)
		EXEC dbo.sp_get_referral_code @user_guid = @user_guid, @referral_code = @referral_code OUTPUT

		/* save the address details in tbluseraddress table in case user wants to update their info in later stage */
		INSERT INTO dbo.tbluseraddress
		(
			 address_1
			,address_2
			,address_3
			,city_name
			,state_code
			,state_name
			,country_name
			,zip_code
			,activeflag
			,address_type_lkupid
			,createddatetime
			,createddatetimeutc
			,updateddatetime
			,updateddatetimeutc
			,user_guid
		)
		SELECT
			 @address_1
			,@address_2
			,@address_3
			,@city_name
			,@state_code
			,@state_name
			,@country_name
			,@zip_code
			,1 AS activeflag
			,NULL AS address_type_lkupid
			,@createddatetime AS createddatetime
			,@createddatetimeutc AS createddatetimeutc
			,@createddatetime AS updateddatetime
			,@createddatetimeutc AS updateddatetimeutc
			,@user_guid

		IF @@ERROR =  0 
			SET @status = 1--success
		ELSE 
			SET @status = 0--failure

	END TRY
	BEGIN CATCH
	
		DECLARE @error_ln INT, @error_msg VARCHAR(500)

		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()

		SET @status = 0--failure

		RAISERROR('%s',16,1,@error_msg)
		RETURN
	
	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_save_user_referral]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_save_user_referral]
(
	 @user_guid VARCHAR(100)
	,@referred_by_user_guid VARCHAR(100)
  	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	BEGIN TRY

		BEGIN TRAN

			INSERT INTO dbo.tbluserreferral
			(
				 referral_guid
				,user_guid
				,referred_by_user_guid
				,referral_amt
				,is_purchase_completed
				,active_flag
				,createddatetime
				,createddatetimeutc
			)
			SELECT
				 NEWID() as referral_guid
				,@user_guid
				,@referred_by_user_guid
				,0--NEED TO GET IT FROM CONFIG TABLE
				,0 as is_purchase_completed
				,1 as active_flag
				,GETDATE() as createddatetime
				,GETDATE() as createddatetimeutc

			IF @@ERROR =  0 
				SELECT @status = 1 -- success
			ELSE 
				SELECT @status = 0 -- failure

		COMMIT TRAN

	END TRY  

	BEGIN CATCH 
		IF @@TRANCOUNT > 0 
			ROLLBACK
		
		SELECT @status = 0 -- failure
	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_save_welcome_bonus]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @status INT
	EXEC dbo.sp_save_welcome_bonus
		 @welcomebonus_name = 'Joining Bonus'
		,@welcomebonus_desc= 'Joining Bonus'
		,@bonus_amt = 50
		,@start_date = '20220301'
		,@end_date = '20220331'
		,@rewardtype_lkupmdid = '775e45c3-c93c-4ccf-a13f-be34906da773'
		,@is_redeemable = 1
		,@status = @status OUTPUT
*/
CREATE OR ALTER PROC [dbo].[sp_save_welcome_bonus]
(
	@welcomebonus_name VARCHAR(60)
   ,@welcomebonus_desc VARCHAR(500)
   ,@bonus_amt DECIMAL(18,2)
   ,@start_date DATE
   ,@end_date DATE
   ,@rewardtype_lkupmdid VARCHAR(100) 
   ,@is_redeemable BIT
   ,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON
	
	/* this proc is used for welcome bonus details save */
	
	BEGIN TRY
		
		BEGIN TRAN

			/* check if the start_dt or end_dt overlapping with existing bonus */
			IF EXISTS(SELECT 1 FROM dbo.tblwelcomebonus (NOLOCK) 
				WHERE (@start_date BETWEEN start_date AND end_date OR @end_date BETWEEN start_date AND end_date AND active_flag = 1))
			BEGIN
				RAISERROR('Start Date (Or) End Date overlapping with existing Welcome Bonus',16,1)
				RETURN
			END
			ELSE
			BEGIN

				/*save the details in the tblwelcomebonus based on inputfrom Back Office UI */
				INSERT INTO dbo.tblwelcomebonus
				(
					 welcomebonus_guid
					,welcomebonus_name
					,welcomebonus_desc
					,bonus_amt
					,start_date
					,end_date
					,rewardtype_lkupmdid
					,is_redeemable
					,active_flag
					,created_by
					,createddatetime
					,createddatetimeutc
				)
				SELECT 
					 NEWID()
					,@welcomebonus_name
					,@welcomebonus_desc
					,@bonus_amt
					,@start_date
					,@end_date
					,@rewardtype_lkupmdid
					,1 AS is_redeemable
					,1 AS active_flag
					,'ADMIN' AS created_by
					,GETDATE() AS createddatetime
					,GETUTCDATE() AS createddatetimeutc

				PRINT 'No: of records inserted into dbo.tblwelcomebonus : ' + CONVERT(VARCHAR,@@ROWCOUNT)
			END

			IF @@ERROR = 0
				SELECT @status = 1 --success
			ELSE
				SELECT @status = 0 --failure

		COMMIT TRAN

	END TRY

	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure
	
	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_sp]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROC [dbo].[sp_sp] 
(
	@name VARCHAR(30)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @name = '%' + @name + '%'

	EXEC sp_stored_procedures @name

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_submit_missing_cashback]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	declare @p9 int
	set @p9=0
	exec sp_executesql N'EXEC sp_submit_missing_cashback @P0, @P1, @P2, @P3, @P4, @P5, @P6 OUT                                                    ',N'
		@P0 nvarchar(4000),@P1 bigint,@P2 nvarchar(4000),@P3 nvarchar(4000),@P4 decimal(38,0),@P5 nvarchar(4000),@P6 int OUTPUT',N'02A16ACC-2379-4820-8A01-5E62066914B7',N'93'
		,N'CazhOn399x399.jpg',N'https://s3.ap-south-1.amazonaws.com//www.dev.cazhon.com/app/assets/images/claimticket/93/CazhOn399x399.jpg',200,N'I have completed my purchase, plz check attached',@p9 output
	select @p9
*/
CREATE OR ALTER PROC [dbo].[sp_submit_missing_cashback]
(
  	 @user_guid VARCHAR(100)
	,@shoppingtrip_id BIGINT
	,@image_name VARCHAR(500)
	,@image_url VARCHAR(MAX)
	,@billing_amt DECIMAL(18,2)
	,@user_cmt VARCHAR(2000)
	,@status INT OUTPUT 
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is being called on the submission of "Claim" button from User > My Dashboard > Shopping Trip */

	DECLARE 
		@UNI UNIQUEIDENTIFIER = NEWID()

	BEGIN TRY  

		BEGIN TRAN

			/* get the Inprogress missing cashback status lkupmdid from reference table */
			DECLARE
				@missingcashbackstatus_lkupmdid VARCHAR(100), @shoppingtripstatus_lkupmdid VARCHAR(100)

			--Processing - missing cashback status
			SELECT
				@missingcashbackstatus_lkupmdid = LKP.lkuplist_mdid
			FROM dbo.tbllkuplist LKP (NOLOCK)
				INNER JOIN dbo.tbllkupgroupcode GRP (NOLOCK)
					ON GRP.lkupgroupcode_mdid = LKP.lkupgroupcode_mdid
					AND GRP.lkupgroupcode_code = '@missingcashbackstatus'
					AND LKP.lkuplist_name = 'Processing'

			--Processing - shoppingtrip status
			SELECT
				@shoppingtripstatus_lkupmdid = LKP.lkuplist_mdid
			FROM dbo.tbllkuplist LKP (NOLOCK)
				INNER JOIN dbo.tbllkupgroupcode GRP (NOLOCK)
					ON GRP.lkupgroupcode_mdid = LKP.lkupgroupcode_mdid
					AND GRP.lkupgroupcode_code = '@shoppingtripstatus'
					AND LKP.lkuplist_name = 'Processing'

			/* save the details in missing cashback table */
			INSERT INTO dbo.tblmissingcashback
			(
				 missingcashback_guid
				,user_guid
				,shoppingtrip_id
				,image_name
				,image_url
				,billing_amt
				,cashback_amt
				,user_cmt
				,approved_amt
				,missingcashbackstatus_lkupmdid
				,createddatetime
				,createddatetimeutc
			)
			SELECT
				 @UNI
				,@user_guid
				,@shoppingtrip_id
				,@image_name
				,@image_url
				,@billing_amt
				,0 as cashback_amt --reset to 0 on save 
				,@user_cmt
				,0 as approved_amt --reset to 0 on save 
				,@missingcashbackstatus_lkupmdid -- save as "Processing" status
				,GETDATE() as createddatetime
				,GETDATE() as createddatetimeutc

			PRINT 'No: of records inserted into dbo.tblmissingcashback : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* update cashback details in shopping trip based on the Misisng Cashback Submisison from UI */
			UPDATE SHP SET
				 SHP.shoppingtripstatus_lkupmdid = @shoppingtripstatus_lkupmdid
				,SHP.is_cashback_updated = 1
				,SHP.status_updated_by = 'AUTO'
				,SHP.updateddatetime = GETDATE()
				,SHP.updateddatetimeutc = GETDATE()
				,SHP.timestamp_cnt = SHP.timestamp_cnt + 1
			FROM dbo.tblshoppingtrip SHP
			WHERE SHP.shoppingtrip_id = @shoppingtrip_id

			PRINT 'No: of records updated in tblshoppingtrip : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

			/* capture shoppingtrip changes in shoppingtriphistory table */
			INSERT INTO dbo.tblshoppingtriphistory
			(
				 shoppingtrip_id
				,user_guid
				,shoppingtripstatus_lkupmdid
				,cashback_amt
				,status_comments
				,sub_id
				,globalpostbackstatus_lkupmdid
				,transactiondate
				,transactiontime
				,createddatetime
				,createddatetimeutc
				,status_updated_by
			)
			SELECT
				 SHP.shoppingtrip_id
				,SHP.user_guid
				,SHP.shoppingtripstatus_lkupmdid
				,SHP.cashback_amt
				,NULL AS status_comments
				,SHP.sub_id
				,SHP.globalpostbackstatus_lkupmdid
				,SHP.transactiondate
				,SHP.transactiontime
				,GETDATE() AS createddatetime
				,GETDATE() AS createddatetimeutc
				,SHP.status_updated_by
			FROM dbo.tblshoppingtrip SHP
			WHERE SHP.shoppingtrip_id = @shoppingtrip_id

			PRINT 'No: of records inserted into tblshoppingtriphistory : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

			IF @@ERROR =  0 
				SELECT @status = 1 -- success
			ELSE 
				SELECT @status = 0 -- failure

		COMMIT TRAN

	END TRY  
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH  

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_test_shoppingtriptransaction]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_test_shoppingtriptransaction fn]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_update_missing_cashback]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @status INT
	EXEC dbo.sp_update_missing_cashback 2,'e69a7bd6-eaf8-4d85-9628-7e9451759a4b',250, @status OUTPUT
	SELECT @status
*/
CREATE OR ALTER PROC [dbo].[sp_update_missing_cashback]
(
	 @missingcashback_guid VARCHAR(100)
	,@shoppingtrip_id BIGINT
	,@missingcashbackstatus_lkupmdid VARCHAR(100)
	,@approved_amt DECIMAL(18,2)
	,@admin_cmt VARCHAR(2000)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is called from Back Office > Admin > Missing Cashback */
	/* update the tblshoppingtrip, tblshoppingtriphistory, tbluser.cashback tables ONLY when the claim ticket is either APPROVED/DECLINED */	

	BEGIN TRY

		BEGIN TRAN

			/* update the missing cash back details based on the details from BackOffice UI */
			UPDATE mcb SET
				 mcb.missingcashbackstatus_lkupmdid = @missingcashbackstatus_lkupmdid
				,mcb.admin_cmt = @admin_cmt
				,mcb.approved_amt = ISNULL(@approved_amt,0)
				,mcb.updateddatetime = GETDATE()
				,mcb.updateddatetimeutc = GETDATE()
				,mcb.timestamp_cnt = mcb.timestamp_cnt + 1
			FROM dbo.tblmissingcashback mcb
			WHERE missingcashback_guid = @missingcashback_guid

			PRINT 'No: of records updated in tblmissingcashback : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

			/* update the status in shopping trip table */
			DECLARE @missingcashbackstatus VARCHAR(100), @shoppingtripstatus_lkupmdid VARCHAR(100), @row_count INT

			/* get the missing cashback status desc based on the status id from UI */
			SELECT @missingcashbackstatus = lkuplist_name FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_mdid = @missingcashbackstatus_lkupmdid

			/* get the equivalent shopping trip status */
			SELECT 
				@shoppingtripstatus_lkupmdid = ll.lkuplist_mdid
			FROM dbo.tbllkuplist ll (NOLOCK)
				INNER JOIN dbo.tbllkupgroupcode lg (NOLOCK)
					ON lg.lkupgroupcode_mdid = ll.lkupgroupcode_mdid
					AND lg.lkupgroupcode_code = '@shoppingtripstatus'
			WHERE ll.lkuplist_name = @missingcashbackstatus

			IF (@missingcashbackstatus IN ('Approved','No Cash Back'))
			BEGIN
				/* update cashback details in shopping trip based on the shoppingtrip_id from UI */
				UPDATE SHP SET
					 SHP.cashback_amt = ISNULL(@approved_amt,0)
					,SHP.shoppingtripstatus_lkupmdid = @shoppingtripstatus_lkupmdid
					,SHP.is_cashback_updated = 1
					,SHP.status_updated_by = 'ADMIN'
					,SHP.updateddatetime = GETDATE()
					,SHP.updateddatetimeutc = GETDATE()
					,SHP.timestamp_cnt = SHP.timestamp_cnt + 1
				FROM dbo.tblshoppingtrip SHP
				WHERE SHP.shoppingtrip_id = @shoppingtrip_id
				AND ISNULL(shoppingtripstatus_lkupmdid,'') <> @shoppingtripstatus_lkupmdid -- dont perform the updates if the same status is already available

				SELECT @row_count = @@ROWCOUNT

				PRINT 'No: of records updated in tblshoppingtrip : ' + CAST(@row_count AS VARCHAR(10))

				/* capture the change in tblshoppingtriphistory table */
				IF @row_count > 0
				BEGIN
					INSERT INTO dbo.tblshoppingtriphistory
					(
						 shoppingtrip_id
						,user_guid
						,shoppingtripstatus_lkupmdid
						,cashback_amt
						,status_comments
						,sub_id
						,globalpostbackstatus_lkupmdid
						,transactiondate
						,transactiontime
						,createddatetime
						,createddatetimeutc
						,status_updated_by
					)
					SELECT
						 shoppingtrip_id
						,user_guid
						,shoppingtripstatus_lkupmdid
						,cashback_amt
						,NULL AS status_comments
						,sub_id
						,globalpostbackstatus_lkupmdid
						,transactiondate
						,transactiontime
						,GETDATE() AS createddatetime
						,GETDATE() AS createddatetimeutc
						,status_updated_by
					FROM dbo.tblshoppingtrip SHP (NOLOCK)
					WHERE SHP.shoppingtrip_id = @shoppingtrip_id

					PRINT 'No: of records inserted into tblshoppingtriphistory : ' + CAST(@row_count AS VARCHAR(10))

					/* save the details for email notification */
					DECLARE @ex_status INT, @user_guid VARCHAR(100)

					SELECT @user_guid = SHP.user_guid FROM dbo.tblshoppingtrip SHP (NOLOCK) WHERE SHP.shoppingtrip_id = @shoppingtrip_id

					EXEC dbo.sp_save_user_email_notification
						 @user_guid = @user_guid
						,@reference_type = 'Shopping Trip'
						,@reference_id = @shoppingtrip_id
						,@email_template_nm = 'shopping_trip'
						,@status = @ex_status OUTPUT
				END

				-- PENDING - DONT UPDATE TBLUSER.CASHBACK HERE INSTEAD MOVE IT TO COMMON PROC

				/* update the lifetime cashback, available withdrawal cash in tbluser table based on approval status */ 
				IF @missingcashbackstatus = 'Approved' AND @row_count > 0
				BEGIN
					UPDATE USR SET
						 USR.lifetime_cash_back_amt = USR.lifetime_cash_back_amt + ISNULL(CSH.cashback_amt,0)
						,USR.available_withdrawl_cash_amt = USR.available_withdrawl_cash_amt + ISNULL(CSH.cashback_amt,0)
					FROM dbo.tbluser USR
						INNER JOIN 
						(
							SELECT user_guid, SUM(cashback_amt) as cashback_amt FROM dbo.tblshoppingtrip SHP (NOLOCK) WHERE shoppingtrip_id = @shoppingtrip_id 
							AND is_cashback_updated = 0
							GROUP BY user_guid
						)CSH
						ON CSH.user_guid = USR.user_guid
				END
			END

			SELECT @status = 1--success

		COMMIT TRAN

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_update_pending_shoppingtrip_job]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_update_pending_shoppingtrip_job]
(
	@days	INT = 5
)
AS
BEGIN

SET NOCOUNT ON

	/*	this proc is scheduled to run every 5 days once - 
		update the shoppingtrip_stauts as "NO CASH BACK" for the shoppingtrips which was not in last 5 days either by GLOBALPOSTBACK OR ADMIN */

	BEGIN TRY

		BEGIN TRAN

			DECLARE
				@pending_lkupmdid VARCHAR(100), @nocashback_lkupmdid VARCHAR(100), @cur_date DATETIME = GETDATE()

			/* get the lkupmdid for Pending & No Cash Back from reference table */
			SELECT
				@pending_lkupmdid = LKP.lkuplist_mdid
			FROM dbo.tbllkuplist LKP (NOLOCK)
				INNER JOIN dbo.tbllkupgroupcode GRP (NOLOCK)
					ON GRP.lkupgroupcode_mdid = LKP.lkupgroupcode_mdid
					AND GRP.lkupgroupcode_code = '@shoppingtripstatus'
					AND LKP.lkuplist_code = '@shoppingtripstatus_pending'
			
			/* no cash back lkupmdid */
			SELECT
				@nocashback_lkupmdid = LKP.lkuplist_mdid
			FROM dbo.tbllkuplist LKP (NOLOCK)
				INNER JOIN dbo.tbllkupgroupcode GRP (NOLOCK)
					ON GRP.lkupgroupcode_mdid = LKP.lkupgroupcode_mdid
					AND GRP.lkupgroupcode_code = '@shoppingtripstatus'
					AND LKP.lkuplist_code = '@shoppingtripstatus_nocashback'

			/* update the tblshoppingtrip status as "NO CASH BACK" */
			DROP TABLE IF EXISTS #t_shptrp_status

			/* capture the shoppingtrip_id in temp table */
			SELECT
				SHP.shoppingtrip_id
			INTO #t_shptrp_status 
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
			WHERE ISNULL(status_updated_by,'') <> 'ADMIN' --ignore it has been updated by BACKOFFICE "ADMIN"
			AND DATEDIFF(DD,createddatetime,@cur_date) > @days
			AND shoppingtripstatus_lkupmdid = @pending_lkupmdid --pick only pending status

			/* update the tblshoppingtrip status base on the temp table */
			UPDATE SHP SET  
				 SHP.shoppingtripstatus_lkupmdid = @nocashback_lkupmdid
				,SHP.status_updated_by = 'AUTO'
				,SHP.updateddatetime = @cur_date
				,SHP.updateddatetimeutc = @cur_date
				,SHP.timestamp_cnt = SHP.timestamp_cnt + 1
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
			WHERE shoppingtrip_id IN (SELECT shoppingtrip_id FROM #t_shptrp_status)

			PRINT 'No: of records updated in dbo.tblshoppingtrip : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* insert latest record of tblshoppingtrip to tblshoppingtriphistory */
			INSERT INTO dbo.tblshoppingtriphistory
			(
				 shoppingtrip_id
				,user_guid
				,shoppingtripstatus_lkupmdid
				,cashback_amt
				,status_comments
				,sub_id
				,globalpostbackstatus_lkupmdid
				,transactiondate
				,transactiontime
				,createddatetime
				,createddatetimeutc
				,status_updated_by
			)
			SELECT
				 SHP.shoppingtrip_id
				,SHP.user_guid
				,SHP.shoppingtripstatus_lkupmdid
				,SHP.cashback_amt
				,NULL AS  status_comments
				,SHP.sub_id
				,globalpostbackstatus_lkupmdid
				,SHP.transactiondate
				,SHP.transactiontime
				,@cur_date AS createddatetime
				,@cur_date AS createddatetimeutc
				,status_updated_by
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
			WHERE shoppingtrip_id IN (SELECT shoppingtrip_id FROM #t_shptrp_status)

			PRINT 'No: of records updated in dbo.tblshoppingtriphistory : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		COMMIT TRAN

	END TRY
	BEGIN CATCH
		
		IF @@TRANCOUNT > 0
			ROLLBACK	

		DECLARE @error_ln INT, @error_msg VARCHAR(500)
			
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_update_shopping_cashback]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @shopping_cashback_list typ_shopping_cashback_list
	INSERT INTO @shopping_cashback_list (shoppingtrip_id, shoppingtripstatus_lkupmdid, cashback_amt)
	SELECT 1,'397ab385-6ad4-4ac8-933d-509cc6cd9d9a',100 UNION
	SELECT 3,'397ab385-6ad4-4ac8-933d-509cc6cd9d9a',100 UNION
	SELECT 4,'397ab385-6ad4-4ac8-933d-509cc6cd9d9a',100

	EXEC dbo.sp_update_shopping_cashback
		@shopping_cashback_list = @shopping_cashback_list
*/
CREATE OR ALTER PROC [dbo].[sp_update_shopping_cashback]
(
	 @shopping_cashback_list typ_shopping_cashback_list READONLY
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is being called from Back Office > Admin > Shopping Cashback */
	/* update the tblshoppingtrip, tblshoppingtriphistory & tbluser tables */	

	BEGIN TRY

		BEGIN TRAN

			/* update cashback details in shopping trip based on the input from UI */
			UPDATE SHP SET
				 SHP.cashback_amt = ISNULL(CSH.cashback_amt,0)
				,SHP.shoppingtripstatus_lkupmdid = CSH.shoppingtripstatus_lkupmdid
				,SHP.is_cashback_updated = 1
				,SHP.status_updated_by = 'ADMIN'
				,SHP.updateddatetime = GETDATE()
				,SHP.updateddatetimeutc = GETDATE()
				,SHP.timestamp_cnt = SHP.timestamp_cnt + 1
			FROM dbo.tblshoppingtrip SHP
				INNER JOIN @shopping_cashback_list CSH
					ON CSH.shoppingtrip_id = SHP.shoppingtrip_id

			PRINT 'No: of records updated in tblshoppingtrip : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

			/* capture shoppingtrip changes in shoppingtriphistory table */
			INSERT INTO dbo.tblshoppingtriphistory
			(
				 shoppingtrip_id
				,user_guid
				,shoppingtripstatus_lkupmdid
				,cashback_amt
				,status_comments
				,sub_id
				,globalpostbackstatus_lkupmdid
				,transactiondate
				,transactiontime
				,createddatetime
				,createddatetimeutc
				,status_updated_by
			)
			SELECT
				 SHP.shoppingtrip_id
				,SHP.user_guid
				,SHP.shoppingtripstatus_lkupmdid
				,SHP.cashback_amt
				,NULL AS status_comments
				,SHP.sub_id
				,SHP.globalpostbackstatus_lkupmdid
				,SHP.transactiondate
				,SHP.transactiontime
				,GETDATE() AS createddatetime
				,GETDATE() AS createddatetimeutc
				,SHP.status_updated_by
			FROM dbo.tblshoppingtrip SHP
				INNER JOIN @shopping_cashback_list CSH
					ON CSH.shoppingtrip_id = SHP.shoppingtrip_id

			PRINT 'No: of records inserted into tblshoppingtriphistory : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

			/* update the lifetime cashback, available withdrawal cash in tbluser table based on approval status */
			UPDATE USR SET
				USR.lifetime_cash_back_amt = USR.lifetime_cash_back_amt + ISNULL(CSH.cashback_amt,0)
				,USR.available_withdrawl_cash_amt = USR.available_withdrawl_cash_amt + ISNULL(CSH.cashback_amt,0)
			FROM dbo.tbluser USR
				INNER JOIN 
				(
					SELECT SHP.user_guid, SUM(SHP.cashback_amt) as cashback_amt 
					FROM dbo.tblshoppingtrip SHP (NOLOCK) 
						INNER JOIN @shopping_cashback_list INP
							ON INP.shoppingtrip_id = SHP.shoppingtrip_id
					GROUP BY user_guid
				)CSH
				ON CSH.user_guid = USR.user_guid

			PRINT 'No: of records updated in tbluser : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

			SELECT @status = 1--success

		COMMIT TRAN

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT ON

END
GO
/****** Object:  StoredProcedure [dbo].[sp_update_shoppingtrip_status_deprecated]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_update_shoppingtrip_status_deprecated]

AS


BEGIN

SET NOCOUNT ON

	BEGIN TRY

			BEGIN TRAN

				TRUNCATE TABLE dbo.tbl_stg_globalpostback
	
				DECLARE @globalpostbackidList CURSOR;
				DECLARE @globalpostbackid NVARCHAR(100);
				DECLARE @TotalRecords INT

				/*UPDATE S SET
						S.cashback_amt = 0,
						S.cashback_status = 'Incomplete'
				FROM dbo.tblshoppingtrip S
				LEFT  JOIN dbo.tblglobalpostback G			(NOLOCK) ON G.subid = S.sub_id
				INNER JOIN dbo.tblcashback_trackhour C  (NOLOCK) ON S.store_mdid = C.store_mdid
				WHERE  DATEADD(day, C.pending, S.createddatetime) < GETDATE()
				AND	   G.globalpostbackid is null 
				AND	   S.createddatetime >= DATEADD(day,-10,GETDATE()) 
				AND	   S.createddatetime <= getdate() 
				AND    S.status_updated_by != 'Admin'*/

				/***** Copy the data from the actual tblglobalpostback table to a staging table for last 10 days to perform updates in the shoppingtrip table *******/

				INSERT INTO dbo.tbl_stg_globalpostback 
							(
								globalpostbackid,
								transactionid,
								advertisername,
								transactiondate,
								transactiontime,
								saleamount,
								commission,
								ipaddress,
								status,
								subid,
								source,
								vendor,
								createddatetime,
								updateddatetime,
								cashback_status_id

							)
				SELECT GPB.*,TCS.cashback_status_id  AS cashbackstatusid 
				FROM		 dbo.tblglobalpostback GPB		(NOLOCK) 
				INNER JOIN	 dbo.tblcashbackstatus TCS	(NOLOCK) 
				ON			 GPB.vendor = TcS.vendorname
				INNER JOIN	 dbo.tbllkuplist LK (NOLOCK) 
				ON			 TCS.globalpostbackstatus_lkupmdid = LK.lkuplist_mdid 
							 AND
							 LK.lkuplist_name = GPB.status 
				WHERE		 GPB.createddate >= DATEADD(day,-1000,GETDATE()) 
				AND			 GPB.createddate <= getdate() 
				ORDER BY	 GPB.createddate ASC


				SET @TotalRecords = 0

				/**** Cursor to traverse through each row of staging table ****/
				SET @globalpostbackidList = CURSOR FOR 
				SELECT globalpostbackid 
				FROM dbo.tbl_stg_globalpostback (NOLOCK)  
				ORDER BY createddatetime ASC

				OPEN @globalpostbackidList 

				FETCH NEXT FROM @globalpostbackidList
				INTO @globalpostbackid

				WHILE @@FETCH_STATUS = 0
				BEGIN
					/***Check if  cashback status and commission amount already present in shoppingtriphistory table***/
					IF NOT EXISTS (SELECT TSH.* 
								   FROM   dbo.tblshoppingtriphistory TSH  (NOLOCK)
								   JOIN   dbo.tbl_stg_globalpostback GPB (NOLOCK) 
								   ON     TSH.sub_id = GPB.subid 
								   --AND	  GPB.cashbackstatusid = TSH.cashbackstatusid
								   AND    GPB.commission = TSH.cashback_amt
								   JOIN   dbo.tblcashbackstatus CB (NOLOCK)
								   ON	  CB.cashback_status_id = GPB.cashback_status_id 
								   AND    CB.globalpostbackstatus_lkupmdid = TSH.globalpostbackstatus_lkupmdid
								   AND	  CB.shoppingtripstatus_lkupmdid = TSH.shoppingtripstatus_lkupmdid
								   WHERE  GPB.globalpostbackid=@globalpostbackid )
					BEGIN
									
						/***update tblshoppingtrip with cashback status and amount***/
						UPDATE TST SET  TST.shoppingtripstatus_lkupmdid = TCS.shoppingtripstatus_lkupmdid,
										TST.globalpostbackstatus_lkupmdid = TCS.globalpostbackstatus_lkupmdid,
										TST.cashback_amt = GPB.commission ,
										TST.transactiondate = GPB.transactiondate,
										TST.transactiontime = GPB.transactiontime,
										TST.status_updated_by = 'Auto'
						FROM  dbo.tblshoppingtrip TST  
						JOIN  dbo.tbl_stg_globalpostback  GPB (NOLOCK) 
						ON	  TST.sub_id = GPB.subid
						JOIN  dbo.tblcashbackstatus TCS (NOLOCK) 
						ON	  TCS.cashback_status_id = GPB.cashback_status_id
						WHERE GPB.globalpostbackid = @globalpostbackid 
					
						DECLARE @UNI UNIQUEIDENTIFIER
						SET @UNI = NEWID()

						/***insert latest record of tblshoppingtrip to tblshoppingtriphistory****/

						INSERT INTO dbo.tblshoppingtriphistory 
									(
										shoppingtrip_id,
										cashback_amt,
										status_comments,
										createddatetime,
										createddatetimeutc,
										updateddatetime,
										updateddatetimeutc,
										sub_id,
										transactiondate,
										transactiontime,
										user_guid,
										status_updated_by,
										shoppingtripstatus_lkupmdid,
										globalpostbackstatus_lkupmdid
									)
						 SELECT DISTINCT
									TST.shoppingtrip_id,
									TST.cashback_amt,
									'',
									GETDATE(),
									GETUTCDATE(),
									GETDATE(),
									GETUTCDATE(),
									TST.sub_id,
									TST.transactiondate,
									TST.transactiontime,
									TST.user_guid,
									TST.status_updated_by,
									TST.shoppingtripstatus_lkupmdid,
									TST.globalpostbackstatus_lkupmdid
						FROM dbo.tblshoppingtrip TST  (NOLOCK)
						JOIN dbo.tbl_stg_globalpostback GPB (NOLOCK)
						ON   TST.sub_id = GPB.subid 
						AND  GPB.globalpostbackid = @globalpostbackid 

						SET @TotalRecords = @TotalRecords + 1

				END;
			
				FETCH NEXT FROM @globalpostbackidList
				INTO @globalpostbackid

				END;
				CLOSE @globalpostbackidList;
				DEALLOCATE @globalpostbackidList;

				PRINT 'Total Records Processed today : '+ CAST(@TotalRecords AS VARCHAR)

				EXEC dbo.sp_update_cashback_amount	
			
			COMMIT TRAN
			
	END TRY
		
		BEGIN CATCH
			DECLARE @error_ln INT, @error_msg VARCHAR(500)
			SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
			RAISERROR('%s',16,1,@error_msg)
			RETURN
		END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_update_shoppingtrip_status_job]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_update_shoppingtrip_status_job]
(
	@days	INT = 1
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is scheduled to run every day - Consolidates the data from globalpostback api call and updates the shoppingtrip table status and maintains history */

	BEGIN TRY

		BEGIN TRAN

			/* truncate the staging table */
			TRUNCATE TABLE dbo.tbl_stg_globalpostback

			/* Copy the data from the actual tblglobalpostback table to a staging table for last 10 days to perform updates in the shoppingtrip table */
			INSERT INTO dbo.tbl_stg_globalpostback 
			(
				 globalpostbackid
				,transactionid
				,advertisername
				,transactiondate
				,transactiontime
				,saleamount
				,commission
				,ipaddress
				,status
				,subid
				,source
				,vendor
				,createddatetime
				,updateddatetime
				,cashback_status_id
				,jobrundatetime
			)
			SELECT 
				 globalpostbackid
				,transactionid
				,advertisername
				,transactiondate
				,transactiontime
				,saleamount
				,commission
				,ipaddress
				,status
				,subid
				,source
				,vendor
				,createddate
				,updateddate
				,CBS.cashback_status_id
				,GETDATE()
			FROM dbo.tblglobalpostback GPB (NOLOCK) 
				INNER JOIN dbo.tblcashbackstatus CBS (NOLOCK) 
					ON CBS.vendorname = GPB.vendor
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK) 
					ON LKP.lkuplist_name = GPB.status
					AND LKP.lkuplist_mdid = CBS.globalpostbackstatus_lkupmdid
			WHERE GPB.createddate >= DATEADD(DAY,(-1 * @days),GETDATE())
			AND GPB.createddate <= GETDATE()
			ORDER BY GPB.createddate ASC

			DECLARE @run INT = 1, @globalpostbackid BIGINT, @rec_count INT = 0

			/* loop through each row of staging table */
			WHILE @run <= (SELECT COUNT(1) FROM dbo.tbl_stg_globalpostback (NOLOCK))
			BEGIN
				SELECT @globalpostbackid = globalpostbackid FROM dbo.tbl_stg_globalpostback (NOLOCK) WHERE stg_globalpostback_id = @run
	
				/* Check if cashback status and commission amount combination already available in shoppingtriphistory table */
				IF EXISTS(SELECT STH.* FROM dbo.tbl_stg_globalpostback GPB (NOLOCK)
								INNER JOIN dbo.tblshoppingtriphistory STH (NOLOCK)
									ON STH.sub_id = GPB.subid
									AND STH.cashback_amt = GPB.commission
								INNER JOIN dbo.tblcashbackstatus CBS (NOLOCK)
									ON CBS.cashback_status_id = GPB.cashback_status_id
									AND CBS.globalpostbackstatus_lkupmdid = STH.globalpostbackstatus_lkupmdid
									AND CBS.shoppingtripstatus_lkupmdid = STH.shoppingtripstatus_lkupmdid
							WHERE GPB.globalpostbackid = @globalpostbackid)
				BEGIN			
					SELECT @globalpostbackid = @globalpostbackid
				END
				ELSE
				BEGIN
					/* update tblshoppingtrip with cashback status and amount */
					UPDATE STP SET  
						 STP.shoppingtripstatus_lkupmdid = CBS.shoppingtripstatus_lkupmdid
						,STP.globalpostbackstatus_lkupmdid = CBS.globalpostbackstatus_lkupmdid
						,STP.cashback_amt = ISNULL(GPB.commission,0)
						,STP.transactiondate = GPB.transactiondate
						,STP.transactiontime = GPB.transactiontime
						,STP.status_updated_by = 'AUTO'
						,STP.updateddatetime = GETDATE()
						,STP.updateddatetimeutc = GETDATE()
						,STP.timestamp_cnt = STP.timestamp_cnt + 1
					FROM dbo.tblshoppingtrip STP  
						INNER JOIN dbo.tbl_stg_globalpostback GPB (NOLOCK) 
							ON GPB.subid = STP.sub_id 
						INNER JOIN dbo.tblcashbackstatus CBS (NOLOCK) 
							ON CBS.cashback_status_id = GPB.cashback_status_id
					WHERE GPB.globalpostbackid = @globalpostbackid
					AND ISNULL(STP.status_updated_by,'') <> 'ADMIN' --ignore the record which was updated by ADMIN from Backoffice
					 
					/* insert latest record of tblshoppingtrip to tblshoppingtriphistory */
					IF @@ROWCOUNT > 0 --check if there has been any update in prior step
					BEGIN
						INSERT INTO dbo.tblshoppingtriphistory
						(
							 shoppingtrip_id
							,user_guid
							,shoppingtripstatus_lkupmdid
							,cashback_amt
							,status_comments
							,sub_id
							,globalpostbackstatus_lkupmdid
							,transactiondate
							,transactiontime
							,createddatetime
							,createddatetimeutc
							,status_updated_by
						)
						SELECT
							 STP.shoppingtrip_id
							,STP.user_guid
							,STP.shoppingtripstatus_lkupmdid
							,STP.cashback_amt
							,NULL AS  status_comments
							,STP.sub_id
							,globalpostbackstatus_lkupmdid
							,STP.transactiondate
							,STP.transactiontime
							,GETDATE() AS createddatetime
							,GETDATE() AS createddatetimeutc
							,status_updated_by
						FROM dbo.tblshoppingtrip STP (NOLOCK)
							INNER JOIN dbo.tbl_stg_globalpostback GPB (NOLOCK)
								ON GPB.subid = STP.sub_id
								AND GPB.globalpostbackid = @globalpostbackid 

						SELECT @rec_count =  @rec_count + 1
					END
				END
			
				SELECT @run = @run + 1
			END

			PRINT 'No: of records updated in dbo.tblshoppingtrip : ' + CONVERT(VARCHAR,@rec_count)

			--global proc to calculate user cashback amount
			EXEC dbo.sp_update_user_cashback_amt

		COMMIT TRAN

	END TRY
	BEGIN CATCH
		
		IF @@TRANCOUNT > 0
			ROLLBACK	

		DECLARE @error_ln INT, @error_msg VARCHAR(500)
			
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_update_user_bank_details]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_update_user_bank_details]
(
	 @user_bank_guid VARCHAR(100)
	,@user_guid VARCHAR(100)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to update the user bank account status. User > My Account > Cash Withdraw */

	UPDATE BNK SET
		BNK.activeflag = 0
	FROM dbo.tbluserbank BNK
	WHERE BNK.user_bank_guid = @user_bank_guid
	AND BNK.user_guid = @user_guid

	IF @@ERROR =  0 
		SELECT @status = 1 -- success
	ELSE 
		SELECT @status = 0 -- failure

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_update_user_cashback_amt]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROC [dbo].[sp_update_user_cashback_amt]
AS
BEGIN

SET NOCOUNT ON

	BEGIN TRY
		
		BEGIN TRAN 

			TRUNCATE TABLE dbo.tbl_stg_cashback

			/*****copy today's total cashback amount of 'x' user into temp table *******/

			INSERT INTO dbo.tbl_stg_cashback
			(
				user_guid,
				cashback
			)
			SELECT TSH.User_guid , 
					SUM(TSH.cashback_amt) AS cashback_amt
			FROM
			dbo.tblshoppingtrip TSH (NOLOCK)
			JOIN tbllkuplist LK 
			ON    LK.lkuplist_mdid = TSH.shoppingtripstatus_lkupmdid
			WHERE TSH.createddatetime >= DATEADD(day,-10,GETDATE()) 
			AND	TSH.createddatetime	  <= getdate() 
		--	AND	TSH.globalcashbackstatus IN ('Validated', 'Approved')
			AND LK.lkuplist_name = 'Approved'
			AND ISNULL(TSH.is_cashback_updated,0) = 0
			GROUP BY TSH.user_guid
			
			/***update the lifetime_cash_back,available_withdrawl_cash of tbluser *****/

			UPDATE TUS SET TUS.lifetime_cash_back_amt		= TUS.lifetime_cash_back_amt	   + TSC.cashback,
							TUS.available_withdrawl_cash_amt = TUS.available_withdrawl_cash_amt + TSC.cashback
			FROM	dbo.tbluser	  TUS  
			INNER JOIN 
			dbo.tbl_stg_cashback  TSC (NOLOCK) 
			ON	TUS.user_guid = TSC.user_guid
					
			/*****update the flag as '1' for the validated records - those are updated today*************/
			UPDATE TSH SET is_cashback_updated = 1 
			FROM	dbo.tblshoppingtrip		   TSH 
			JOIN    dbo.tbl_stg_cashback	   TSC (NOLOCK)	
			ON		TSH.user_guid			 = TSC.user_guid 
			JOIN	dbo.tbllkuplist				LK  (NOLOCK) 
			ON    LK.lkuplist_mdid = TSH.shoppingtripstatus_lkupmdid
			WHERE TSH.createddatetime >= DATEADD(day,-10,GETDATE()) 
			AND	TSH.createddatetime	  <= getdate() 
			--	AND	TSH.globalcashbackstatus IN ('Validated', 'Approved')
			AND LK.lkuplist_name = 'Approved'
			AND ISNULL(TSH.is_cashback_updated,0) = 0

		COMMIT TRAN

	END TRY
	BEGIN CATCH
	
		DECLARE @error_ln INT, @error_msg VARCHAR(500)
		
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)
		RETURN

	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_update_user_email_notification]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @email_notification_batch dbo.typ_email_notification_batch, @status INT 

	INSERT INTO @email_notification_batch
	SELECT 1,1,'SUCCESS' UNION ALL 
	SELECT 1,2,'SUCCESS' UNION ALL 
	SELECT 1,3,'SUCCESS' UNION ALL 
	SELECT 1,4,'SUCCESS' UNION ALL 
	SELECT 1,5,'FAILURE' UNION ALL 
	SELECT 2,6,'FAILURE'

	EXEC dbo.sp_update_user_email_notification 
		 @email_notification_batch = @email_notification_batch
		,@status = @status OUTPUT
*/
CREATE OR ALTER PROC [dbo].[sp_update_user_email_notification]
(
	 @email_notification_batch typ_email_notification_batch READONLY
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc update the infor about email sent status and batch processing info */

	BEGIN TRY

		BEGIN TRAN

			/* update the details in user email notification table */
			UPDATE UEN SET
				 UEN.is_email_sent = CASE WHEN ENB.status = 'SUCCESS'  THEN 1 ELSE 0 END
				,UEN.batch_id = ENB.batch_id
				,UEN.updated_by = 'AUTO'
				,UEN.updateddatetime = GETDATE()
				,UEN.updateddatetimeutc = GETDATE()
 			FROM dbo.tbluseremailnotification UEN
				INNER JOIN @email_notification_batch ENB
					ON ENB.emailnotification_id = UEN.emailnotification_id

			PRINT 'No : of records updated in dbo.tbluseremailnotification : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* update the batch information in batch processing table */

			UPDATE ENB SET
				 ENB.batch_end_datetime = GETDATE()
				,ENB.batch_status =  CASE WHEN (CONVERT(DECIMAL(18,2),STA.failure_count / (ENB.total_email_count * 1.00)) * 100) > 10 THEN 'FAILURE' ELSE 'SUCCESS' END
				,ENB.success_count = STA.success_count
				,ENB.failure_count = STA.failure_count
				,ENB.updated_by = 'AUTO'
				,ENB.updateddatetime = GETDATE()
				,ENB.updateddatetimeutc = GETDATE()
			FROM dbo.tblemailnotificationbatch ENB
				INNER JOIN
				(
					SELECT
						 batch_id
						,SUM(CASE WHEN status = 'SUCCESS' THEN 1 ELSE 0 END) as success_count
						,SUM(CASE WHEN status = 'FAILURE' THEN 1 ELSE 0 END) as failure_count
					FROM @email_notification_batch
					GROUP BY batch_id
				)STA
				ON STA.batch_id = ENB.batch_id

			PRINT 'No : of records updated in dbo.tbluseremailnotification : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			SELECT @status = 1--success

		COMMIT TRAN

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO
/****** Object:  StoredProcedure [dbo].[sp_update_user_payment_request_status]    Script Date: 01/03/2022 20:28:59 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
	DECLARE @status INT
	EXEC dbo.sp_update_user_payment_request_status '59CE326C-E3E9-4F59-886D-F17330903468','f69e95e6-2d5d-4ab3-bae7-afe36098519e', @status OUTPUT
	SELECT @status
*/
CREATE OR ALTER PROC [dbo].[sp_update_user_payment_request_status]
(
	 @user_payment_guid VARCHAR(100)
	,@payment_status_lkupid VARCHAR(100)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is being called from Back Office > Admin > Payment Request Update */
	/* update the tbluserpayment with payment status */

	BEGIN TRY

		BEGIN TRAN

			DECLARE @paymentstatus VARCHAR(100)
			
			UPDATE PAY SET PAY.payment_status_lkupid = @payment_status_lkupid
			FROM dbo.tbluserpayment PAY 
			WHERE PAY.user_payment_guid = @user_payment_guid

			SELECT @paymentstatus = lkuplist_name FROM dbo.tbllkuplist (NOLOCK) where lkuplist_mdid= @payment_status_lkupid

			/* update the tbluser available_withdrawl_cash_amt in case of rejection */
			
			IF(@paymentstatus = 'Rejected')
			BEGIN
				UPDATE US SET 
					US.available_withdrawl_cash_amt = ISNULL(US.available_withdrawl_cash_amt,0) + ISNULL(UP.request_withdrawal_amount,0)
				FROM dbo.tbluser US
					INNER JOIN dbo.tbluserpayment UP (NOLOCK)
						ON UP.user_guid = US.user_guid
						AND UP.user_payment_guid = @user_payment_guid
			END

			SELECT @status = 1--success

		COMMIT TRAN

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO