USE cazhon
GO

select 
	'SELECT ' + CHAR(39) + name + CHAR(39) + ' as table_nm, COUNT(1) as row_cnt FROM dbo.' + name + ' UNION ALL'
	,* 
from sysobjects 
where type = 'u' 
and name not like '%2023%' 
and name not like '%2024%'
and name not like '%raw%'
and name not like '%stg%'
and name not like '%bkp%'



SELECT 'tbluserlogintype' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluserlogintype UNION ALL
SELECT 'tblsmstemplate' as table_nm, COUNT(1) as row_cnt FROM dbo.tblsmstemplate UNION ALL
SELECT 'tbluseremailnotification' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluseremailnotification UNION ALL
SELECT 'tbluserpaymenthistory' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluserpaymenthistory UNION ALL
SELECT 'tbluserpwdreset' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluserpwdreset UNION ALL
SELECT 'tblusersignupconfirm' as table_nm, COUNT(1) as row_cnt FROM dbo.tblusersignupconfirm UNION ALL
SELECT 'tblvendor' as table_nm, COUNT(1) as row_cnt FROM dbo.tblvendor UNION ALL
SELECT 'tblshoppingtriphistory' as table_nm, COUNT(1) as row_cnt FROM dbo.tblshoppingtriphistory UNION ALL
SELECT 'tbljobprocesshdr' as table_nm, COUNT(1) as row_cnt FROM dbo.tbljobprocesshdr UNION ALL
SELECT 'tbljobprocessdtl' as table_nm, COUNT(1) as row_cnt FROM dbo.tbljobprocessdtl UNION ALL
SELECT 'tbluserbank' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluserbank UNION ALL
SELECT 'tblcashbackstatus' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcashbackstatus UNION ALL
SELECT 'tbldthoperator' as table_nm, COUNT(1) as row_cnt FROM dbo.tbldthoperator UNION ALL
SELECT 'tbljobeventdtl' as table_nm, COUNT(1) as row_cnt FROM dbo.tbljobeventdtl UNION ALL
SELECT 'tbldthoperatormargin' as table_nm, COUNT(1) as row_cnt FROM dbo.tbldthoperatormargin UNION ALL
SELECT 'tbldthrechargeplandetail' as table_nm, COUNT(1) as row_cnt FROM dbo.tbldthrechargeplandetail UNION ALL
SELECT 'tbldthrechargetransaction' as table_nm, COUNT(1) as row_cnt FROM dbo.tbldthrechargetransaction UNION ALL
SELECT 'tbl_store_category_offer_info' as table_nm, COUNT(1) as row_cnt FROM dbo.tbl_store_category_offer_info UNION ALL
SELECT 'tbluserpayment' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluserpayment UNION ALL
SELECT 'tblb2bcustomer' as table_nm, COUNT(1) as row_cnt FROM dbo.tblb2bcustomer UNION ALL
SELECT 'tblapirequestresponselogs' as table_nm, COUNT(1) as row_cnt FROM dbo.tblapirequestresponselogs UNION ALL
SELECT 'tblcouponfeed' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcouponfeed UNION ALL
SELECT 'tblcouponfeedmissingstore' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcouponfeedmissingstore UNION ALL
SELECT 'tblusernotification' as table_nm, COUNT(1) as row_cnt FROM dbo.tblusernotification UNION ALL
SELECT 'tblrechargeplandetail' as table_nm, COUNT(1) as row_cnt FROM dbo.tblrechargeplandetail UNION ALL
SELECT 'tbltrackingtemp' as table_nm, COUNT(1) as row_cnt FROM dbo.tbltrackingtemp UNION ALL
SELECT 'tblstore' as table_nm, COUNT(1) as row_cnt FROM dbo.tblstore UNION ALL
SELECT 'tblsmssent' as table_nm, COUNT(1) as row_cnt FROM dbo.tblsmssent UNION ALL
SELECT 'tblstorecampaign' as table_nm, COUNT(1) as row_cnt FROM dbo.tblstorecampaign UNION ALL
SELECT 'tbllkupgroupcode' as table_nm, COUNT(1) as row_cnt FROM dbo.tbllkupgroupcode UNION ALL
SELECT 'tbllkuplist' as table_nm, COUNT(1) as row_cnt FROM dbo.tbllkuplist UNION ALL
SELECT 'tblcircle' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcircle UNION ALL
SELECT 'tbloperator' as table_nm, COUNT(1) as row_cnt FROM dbo.tbloperator UNION ALL
SELECT 'tblstoreoffer' as table_nm, COUNT(1) as row_cnt FROM dbo.tblstoreoffer UNION ALL
SELECT 'tblrechargetransaction' as table_nm, COUNT(1) as row_cnt FROM dbo.tblrechargetransaction UNION ALL
SELECT 'tblcampaigncondition' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcampaigncondition UNION ALL
SELECT 'tbl_email_template_variable' as table_nm, COUNT(1) as row_cnt FROM dbo.tbl_email_template_variable UNION ALL
SELECT 'tblstoremeta' as table_nm, COUNT(1) as row_cnt FROM dbo.tblstoremeta UNION ALL
SELECT 'tblstoretype' as table_nm, COUNT(1) as row_cnt FROM dbo.tblstoretype UNION ALL
SELECT 'tblbonusrewards' as table_nm, COUNT(1) as row_cnt FROM dbo.tblbonusrewards UNION ALL
SELECT 'affiliatellink' as table_nm, COUNT(1) as row_cnt FROM dbo.affiliatellink UNION ALL
SELECT 'tblmissingcashback' as table_nm, COUNT(1) as row_cnt FROM dbo.tblmissingcashback UNION ALL
SELECT 'tbluserreferral' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluserreferral UNION ALL
SELECT 'tblcouponcode' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcouponcode UNION ALL
SELECT 'tblusertransaction' as table_nm, COUNT(1) as row_cnt FROM dbo.tblusertransaction UNION ALL
SELECT 'tbl_email_template' as table_nm, COUNT(1) as row_cnt FROM dbo.tbl_email_template UNION ALL
SELECT 'tblnotificationlist' as table_nm, COUNT(1) as row_cnt FROM dbo.tblnotificationlist UNION ALL
SELECT 'tbladmin' as table_nm, COUNT(1) as row_cnt FROM dbo.tbladmin UNION ALL
SELECT 'tblaudittrail' as table_nm, COUNT(1) as row_cnt FROM dbo.tblaudittrail UNION ALL
SELECT 'tblcashback_trackhour' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcashback_trackhour UNION ALL
SELECT 'tblbanner' as table_nm, COUNT(1) as row_cnt FROM dbo.tblbanner UNION ALL
SELECT 'tblemailnotificationbatch' as table_nm, COUNT(1) as row_cnt FROM dbo.tblemailnotificationbatch UNION ALL
SELECT 'tblglobalpostback' as table_nm, COUNT(1) as row_cnt FROM dbo.tblglobalpostback UNION ALL
SELECT 'tblrechargeplandetailhst' as table_nm, COUNT(1) as row_cnt FROM dbo.tblrechargeplandetailhst UNION ALL
SELECT 'tblcampaignterms' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcampaignterms UNION ALL
SELECT 'tblcategoryorder' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcategoryorder UNION ALL
SELECT 'tblcontactus' as table_nm, COUNT(1) as row_cnt FROM dbo.tblcontactus UNION ALL
SELECT 'tblofferhistory' as table_nm, COUNT(1) as row_cnt FROM dbo.tblofferhistory UNION ALL
SELECT 'tblstoreproduct' as table_nm, COUNT(1) as row_cnt FROM dbo.tblstoreproduct UNION ALL
SELECT 'tblofferlatest' as table_nm, COUNT(1) as row_cnt FROM dbo.tblofferlatest UNION ALL
SELECT 'tblshoppingtrip_ex' as table_nm, COUNT(1) as row_cnt FROM dbo.tblshoppingtrip_ex UNION ALL
SELECT 'tblseocontent' as table_nm, COUNT(1) as row_cnt FROM dbo.tblseocontent UNION ALL
SELECT 'tblseocontentbypage' as table_nm, COUNT(1) as row_cnt FROM dbo.tblseocontentbypage UNION ALL
SELECT 'tblshoppingtrip' as table_nm, COUNT(1) as row_cnt FROM dbo.tblshoppingtrip UNION ALL
SELECT 'tblusermoney' as table_nm, COUNT(1) as row_cnt FROM dbo.tblusermoney UNION ALL
SELECT 'tblstorecity' as table_nm, COUNT(1) as row_cnt FROM dbo.tblstorecity UNION ALL
SELECT 'tblproducttype' as table_nm, COUNT(1) as row_cnt FROM dbo.tblproducttype UNION ALL
SELECT 'tblsubscription' as table_nm, COUNT(1) as row_cnt FROM dbo.tblsubscription UNION ALL
SELECT 'tbluser' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluser UNION ALL
SELECT 'tbluser_history' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluser_history UNION ALL
SELECT 'tbluseraddress' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluseraddress UNION ALL
SELECT 'tblrole' as table_nm, COUNT(1) as row_cnt FROM dbo.tblrole UNION ALL
SELECT 'tbluserfavoritestore' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluserfavoritestore UNION ALL
SELECT 'tbloperatormargin' as table_nm, COUNT(1) as row_cnt FROM dbo.tbloperatormargin UNION ALL
SELECT 'tblrolemapping' as table_nm, COUNT(1) as row_cnt FROM dbo.tblrolemapping UNION ALL
SELECT 'tbloperatortype' as table_nm, COUNT(1) as row_cnt FROM dbo.tbloperatortype UNION ALL
SELECT 'tbluserloginhistory' as table_nm, COUNT(1) as row_cnt FROM dbo.tbluserloginhistory