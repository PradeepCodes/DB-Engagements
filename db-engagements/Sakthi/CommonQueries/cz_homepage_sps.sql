exec sp_executesql N'EXEC sp_stored_procedures @P0, @P1, @P2                        ',N'@P0 nvarchar(4000),@P1 nvarchar(4000),@P2 nvarchar(4000)',N'sp_get_seocontentbypage',NULL,NULL
go
exec sp_executesql N'EXEC sp_sproc_columns_100 @P0, @P1, @P2,@P3,@P4                                        ',N'@P0 nvarchar(4000),@P1 nvarchar(4000),@P2 nvarchar(4000),@P3 nvarchar(4000),@P4 nvarchar(4000)',N'sp_get_seocontentbypage',NULL,NULL,NULL,N'3'
go
exec sp_executesql N'EXEC sp_get_seocontentbypage @P0        ',N'@P0 nvarchar(4000)',N'india-home'
go
exec sp_executesql N'sp_get_topcashbackdeals;'
go
exec sp_executesql N'EXEC sp_get_todayspopulardeals @P0        ',N'@P0 int',6
go
exec sp_executesql N'EXEC sp_get_topcategories '
go
exec sp_executesql N'EXEC sp_get_dynamic_homepage_banners @P0        ',N'@P0 nvarchar(4000)',N'hometopbanner'
go
go
exec sp_executesql N'EXEC sp_get_dynamic_homepage_banners @P0        ',N'@P0 nvarchar(4000)',N'hometopbannermobile'
go
exec sp_executesql N'EXEC sp_get_dynamic_homepage_banners @P0        ',N'@P0 nvarchar(4000)',N'homesideupperbanner'
go
exec sp_executesql N'EXEC sp_get_dynamic_homepage_banners @P0        ',N'@P0 nvarchar(4000)',N'homesidelowerbanner'
go
exec sp_executesql N'EXEC sp_get_storebysegmenttype '
go
exec sp_executesql N'EXEC sp_get_search_topstores '
go
exec sp_executesql N'EXEC sp_get_user_notification @P0        ',N'@P0 nvarchar(4000)',NULL
go
declare @p7 int
set @p7=14
exec sp_executesql N'EXEC sp_get_brandsdetails @P0, @P1, @P2, @P3, @P4 OUT                                    ',N'@P0 nvarchar(4000),@P1 nvarchar(4000),@P2 int,@P3 int,@P4 int OUTPUT',N'Popular',NULL,NULL,NULL,@p7 output
select @p7
go