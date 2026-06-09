USE cazhondev
GO
/*
	EXEC sp_grant_execute_permission 'P', 'cazhonbo'
	GO
	EXEC sp_grant_execute_permission 'P', 'cazhonfo'
	GO
	EXEC sp_grant_execute_permission 'P', 'cazhonro'
	GO

	EXEC sp_grant_execute_permission 'T', 'cazhonbo'
	GO
	EXEC sp_grant_execute_permission 'T', 'cazhonfo'
	GO
	EXEC sp_grant_execute_permission 'T', 'cazhonro'
	GO

	EXEC sp_allow_deny_delete_to_tables 'cazhonbo','allow'
	GO
	EXEC sp_allow_deny_delete_to_tables 'cazhonfo','allow'
	GO

	EXEC sp_allow_deny_alter_to_tables 'cazhonbo','deny'
	GO
	EXEC sp_allow_deny_alter_to_tables 'cazhonfo','deny'
	GO

	EXEC dbo.sp_allow_truncate_tables @username = 'cazhonbo'
	GO

	EXEC dbo.sp_allow_truncate_tables @username = 'cazhonfo'
	GO
*/

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'OTPSMS' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT 'A0B55326-DC7F-4676-BF3B-3B34129833D1', 'OTPSMS','1207164854468518398','Dear Customer, Your OTP is {#var#}. Thanks, CazhOn',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

----------------------------

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@redeemtype' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '26a78cd1-140c-44bd-9db7-5c78f798cb2f','@redeemtype','Redeem Type','@redeemtype',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@redeemtype_instant' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'a392cb2b-6c79-47fe-ae01-934fc51b7dfc','26a78cd1-140c-44bd-9db7-5c78f798cb2f','Instant','@redeemtype_instant',1,getdate(),getutcdate() union all
	SELECT '3b9bb41f-bfe9-4361-810d-49ab57f9fb64','26a78cd1-140c-44bd-9db7-5c78f798cb2f','Only LifetimeCashback','@redeemtype_onlylifetimecashback',1,getdate(),getutcdate()
END
GO

--exec sp_rename 'tblbonusrewards.is_redeemable','redeemtype_lkupmdid'
--GO

IF NOT EXISTS ( SELECT 1 FROM sys.columns where name = 'redeemtype_lkupmdid' AND object_id = object_id ('tblbonusrewards') AND user_type_id <> 167 )
BEGIN
	ALTER TABLE tblbonusrewards ALTER COLUMN redeemtype_lkupmdid VARCHAR(100)
END
GO

--data type conversion
UPDATE B SET B.redeemtype_lkupmdid = 'a392cb2b-6c79-47fe-ae01-934fc51b7dfc' FROM dbo.tblbonusrewards B WHERE redeemtype_lkupmdid = '1' AND redeemtype_lkupmdid <> 'a392cb2b-6c79-47fe-ae01-934fc51b7dfc'
GO

----------------------------

--select * from tbllkuplist where lkuplist_code like '%reward%type%' order by lkuplist_code

--sELECT * FROM tblnotificationtype
	
--SELECT NEWID()

--IF NOT EXISTS ( SELECT 1 FROM dbo.tblnotificationtype WHERE notification_type_mdid = '6D885731-7C35-4F35-9F6C-44FEC4E088F0' )
--BEGIN
--	INSERT INTO dbo.tblnotificationtype ( notification_type_mdid, title, description, open_new_tab, url, active_flag, created_by, createddatetime, createddatetimeutc )

--	SELECT '6D885731-7C35-4F35-9F6C-44FEC4E088F0','Welcome Bonus','We are happy to have you as our valuable member of the CazhOn Family',0,NULL,1,'ADMIN',GETDATE(),GETUTCDATE() UNION ALL
--	SELECT '3D583611-2FAD-4D92-B315-F3434C6CC3C1','Refer-a-friend','Hurray!! You earned Referral Cashback by referring your Friend',0,NULL,1,'ADMIN',GETDATE(),GETUTCDATE() UNION ALL
--	SELECT 'DCB29895-5992-452A-A936-3B75F652C71C','Giveaway','Congrats! You won a giveway. Please contact our Team at contact@cazhon.com',1,'https://twitter.com/CazhOn/status/1516401209107570690',1,'ADMIN',GETDATE(),GETUTCDATE() UNION ALL
--	SELECT '337CF526-CFC2-48DD-8C85-D8B522262EA4','Cashback','Congrats! You won super cool cashback on the shopping trip you made. Please visit myearnings/shopping trip',0,NULL,1,'ADMIN',GETDATE(),GETUTCDATE()
--END
--GO

----------------------------

--Notification Type
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@notificationtype' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '02c9cbc9-e398-4e9a-a224-a5278f57ae54','@notificationtype','Notification Type','@notificationtype',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@notificationtype_welcomebonus' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '1fb53efa-e8f2-421b-929c-2153d8d3839b','02c9cbc9-e398-4e9a-a224-a5278f57ae54','Welcome Bonus','@notificationtype_welcomebonus',1,getdate(),getutcdate() union all
	SELECT '9681b7f4-54ba-4e24-945f-2861f1b9e7d4','02c9cbc9-e398-4e9a-a224-a5278f57ae54','Refer-a-friend','@notificationtype_referafriend',1,getdate(),getutcdate() union all
	SELECT 'c7375290-7c4c-4cd5-8a85-e247fb8cda10','02c9cbc9-e398-4e9a-a224-a5278f57ae54','Cashback','@notificationtype_cashback',1,getdate(),getutcdate() union all
	SELECT 'c7fa3bfb-bb35-4dbb-abf1-056fbd12b1f4','02c9cbc9-e398-4e9a-a224-a5278f57ae54','Giveaway','@notificationtype_giveaway',1,getdate(),getutcdate() union all
	SELECT 'd45d1051-96e4-4f8f-b757-bce472118a22','02c9cbc9-e398-4e9a-a224-a5278f57ae54','Deal of the Day','@notificationtype_dealoftheday',1,getdate(),getutcdate() union all
	SELECT 'deb1e0f0-8b75-4c21-8c1a-935f22d2752c','02c9cbc9-e398-4e9a-a224-a5278f57ae54','Campaign Offer','@notificationtype_campaignoffers',1,getdate(),getutcdate()
END
GO

----------------------------

--Notification Publish Type
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@notificationpublishtype' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '35621044-3ed7-4816-8b31-624880ce6384','@notificationpublishtype','Notification Publish Type','@notificationpublishtype',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@notificationpublishtype_individual' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '9fbaa816-2910-41d4-97b8-f3b97d97fc54','35621044-3ed7-4816-8b31-624880ce6384','Individual','@notificationpublishtype_individual',1,getdate(),getutcdate() union all
	SELECT '68ec0b92-caa2-419b-9001-a160dc66e7d9','3562104s4-3ed7-4816-8b31-624880ce6384','All Registered Users','@notificationpublishtype_allregisteredusers',1,getdate(),getutcdate() union all
	SELECT '545598da-9f42-4cec-9cae-3401021ab027','35621044-3ed7-4816-8b31-624880ce6384','All Users','@notificationpublishtype_allusers',1,getdate(),getutcdate()
END
GO

----------------------------

--Recharge Status	
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@rechargetxnstatus' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT 'a6a12073-521c-4324-953a-9e75a7c1d2e4','@rechargetxnstatus','Recharge Txn Status','@rechargetxnstatus',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@rechargetxnstatus_success' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT '1c794ecc-5d2e-4663-bdeb-d0b3546d3d71','a6a12073-521c-4324-953a-9e75a7c1d2e4','Failed','@rechargetxnstatus_failed',1,getdate(),getutcdate(),-1 union all
	SELECT '17e20690-1c62-4fe0-b2da-879bb3ca0e39','a6a12073-521c-4324-953a-9e75a7c1d2e4','Pending/Request Accepted','@rechargetxnstatus_pendingrequestaccepted',1,getdate(),getutcdate(),0 union all
	SELECT '31702223-ba91-4220-9ce8-f97acbb37716','a6a12073-521c-4324-953a-9e75a7c1d2e4','Success','@rechargetxnstatus_success',1,getdate(),getutcdate(),1 union all
	SELECT '71cffbd6-fe41-495b-9bcc-bbae701e6132','a6a12073-521c-4324-953a-9e75a7c1d2e4','Operator Failed'	,'@rechargetxnstatus_operatorfailed',1,getdate(),getutcdate(),2 union all
	SELECT '82867b84-c24c-4472-8d02-95e534c34bd8','a6a12073-521c-4324-953a-9e75a7c1d2e4','System Failed','@rechargetxnstatus_systemfailed',1,getdate(),getutcdate(),3 union all
	SELECT 'd59db937-4696-4c7d-af42-f09e1bc6ca3e','a6a12073-521c-4324-953a-9e75a7c1d2e4','On Hold','@rechargetxnstatus_onhold',1,getdate(),getutcdate(),4 union all
	SELECT '6c6dcb4d-8269-4141-81bd-d0d61918a191','a6a12073-521c-4324-953a-9e75a7c1d2e4','Refunded','@rechargetxnstatus_refunded',1,getdate(),getutcdate(),5 union all
	SELECT '067ebaf3-0ed7-4ac6-b278-2a33e260d5fd','a6a12073-521c-4324-953a-9e75a7c1d2e4','In Process','@rechargetxnstatus_inprocess',1,getdate(),getutcdate(),6
END
GO
----------------------------

---email template > shopping_incomplete

IF NOT EXISTS ( SELECT 1 FROM dbo.tbl_email_template WHERE email_template_nm = 'cashback_offer_activated' )
BEGIN
	INSERT INTO dbo.tbl_email_template (email_template_guid, email_template_nm, email_template_body, email_template_subject, activeflag, createddatetime, createddatetimeutc)
	SELECT '1DA5DD88-50CC-4901-BF79-C993B4681D53', 'cashback_offer_activated'
	,'<!DOCTYPE html ><html xmlns="http://www.w3.org/1999/xhtml" xmlns:v="urn:schemas-microsoft-com:vml"      xmlns:o="urn:schemas-microsoft-com:office:office">
   <head>
      <!--[if gte mso 9]>         
      <xml>
         <o:OfficeDocumentSettings>
            <o:AllowPNG/>
            <o:PixelsPerInch>96</o:PixelsPerInch>
         </o:OfficeDocumentSettings>
      </xml>
      <![endif]-->              
      <meta http-equiv="Content-type" content="text/html; charset=utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1" />
      <meta http-equiv="X-UA-Compatible" content="IE=edge" />
      <meta name="format-detection" content="date=no" />
      <meta name="format-detection" content="address=no" />
      <meta name="format-detection" content="telephone=no" />
      <meta name="x-apple-disable-message-reformatting" />
      <!--[if !mso]><!-->              
      <link href="https://fonts.googleapis.com/css?family=Kreon:400,700|Playfair+Display:400,400i,700,700i|Raleway:400,400i,700,700i|Roboto:400,400i,700,700i"          rel="stylesheet" />
      <!--<![endif]-->              
      <title>Cashback Offer Activated</title>
      <!--[if gte mso 9]>         
      <style type="text/css" media="all">  sup { font-size: 100% !important; } </style>
      <![endif]-->              
      <style type="text/css" media="screen">  /* Linked Styles */  body { padding:0 !important; margin:0 !important; display:block !important; min-width:100% !important; width:100% !important; background:#ccc; -webkit-text-size-adjust:none }  a { color:#000001; text-decoration:none }  p { padding:0 !important; margin:0 !important }   img { -ms-interpolation-mode: bicubic; /* Allow smoother rendering of resized image in Internet Explorer */ }  .mcnPreviewText { display: none !important; }  .text-footer2 a { color: #ffffff; }     /* Mobile styles */  @media only screen and (max-device-width: 480px), only screen and (max-width: 480px) {   .mobile-shell { width: 100% !important; min-width: 100% !important; }      .m-center { text-align: center !important; }   .m-left { text-align: left !important; margin-right: auto !important; }      .center { margin: 0 auto !important; }   .content2 { padding: 8px 15px 12px !important; }   .t-left { float: left !important; margin-right: 30px !important; }   .t-left-2  { float: left !important; }      .td { width: 100% !important; min-width: 100% !important; }   .content { padding: 30px 15px !important; }   .section { padding: 30px 15px 0px !important; }   .m-br-15 { height: 15px !important; }   .mpb5 { padding-bottom: 5px !important; }   .mpb15 { padding-bottom: 15px !important; }   .mpb20 { padding-bottom: 20px !important; }   .mpb30 { padding-bottom: 30px !important; }   .mp30 { padding-bottom: 30px !important; }   .m-padder { padding: 0px 15px !important; }   .m-padder2 { padding-left: 15px !important; padding-right: 15px !important; }   .p70 { padding: 30px 0px !important; }   .pt70 { padding-top: 30px !important; }   .p0-15 { padding: 0px 15px !important; }   .p30-15 { padding: 30px 15px !important; }      .p30-15-0 { padding: 30px 15px 0px 15px !important; }      .p0-15-30 { padding: 0px 15px 30px 15px !important; }      .m-td,   .m-hide { display: none !important; width: 0 !important; height: 0 !important; font-size: 0 !important; line-height: 0 !important; min-height: 0 !important; }   .m-block { display: block !important; }   .fluid-img img { width: 100% !important; max-width: 100% !important; height: auto !important; }   .column,   .column-dir,   .column-top,   .column-empty,   .column-top-30,   .column-top-60,   .column-empty2,   .column-bottom { float: left !important; width: 100% !important; display: block !important; }   .column-empty { padding-bottom: 15px !important; }   .column-empty2 { padding-bottom: 30px !important; }   .content-spacing { width: 15px !important; }  } </style>
   </head>
   <body class="body" style="padding: 0 !important; margin: 0 !important; display: block !important;      min-width: 100% !important; width: 100% !important; -webkit-text-size-adjust: none;">
      <!--*|IF:MC_PREVIEW_TEXT|*-->      <!--[if !gte mso 9]><!-->      <span class="mcnPreviewText" style="display: none; font-size: 0px; line-height: 0px;          max-height: 0px; max-width: 0px; opacity: 0; overflow: hidden; visibility: hidden;          mso-hide: all;">Wel Come</span>      <!--<![endif]-->      <!--*|END:IF|*-->              
      <table width="100%" cellspacing="0" cellpadding="0" border="0">
      <tbody>
         <tr>
            <td valign="top" align="center">
               <!-- Main -->                                       
               <table class="mobile-shell" width="650" cellspacing="0" cellpadding="0" border="0">
                  <tbody>
                     <tr>
                        <td class="td" style="width: 650px; min-width: 650px; font-size: 0pt; line-height: 0pt;                                      padding: 0; margin: 0; font-weight: normal;">
                           <!-- Header -->                                                                   
                           <table width="100%" cellspacing="0" cellpadding="0" border="0">
                              <tbody>
                                 <tr>
                                    <td class="p30-15" style="padding: 40px 0px 20px 0px;">
                                       <table width="100%" cellspacing="0" cellpadding="0" border="0">
                                          <tbody>
                                             <tr>
                                                <th class="column-top" style="font-size: 0pt; line-height: 0pt; padding: 0; margin: 0;                                                                      font-weight: normal; vertical-align: top;" width="200">
                                                   <table width="100%" cellspacing="0" cellpadding="0" border="0">
                                                      <tbody>
                                                         <tr>
                                                            <td class="text-top m-center mpb5" style="color: #9babdb; font-family: ''Times New Roman'', Georgia, serif;                                                                                      font-size: 11px; line-height: 22px; text-align: left; text-transform: uppercase;">                                                                                  </td>
                                                         </tr>
                                                      </tbody>
                                                   </table>
                                                </th>
                                             </tr>
                                          </tbody>
                                       </table>
                                    </td>
                                 </tr>
                                 <!-- END Top bar -->                                              <!-- Logo -->                                                                                 
                                 <tr>
                                    <td class="p30-15 img-center" style="padding: 30px; border-radius: 3px 3px 0px 0px;                                                      font-size: 0pt; line-height: 0pt; text-align: center; border-bottom: 1px solid #e1e0e0;                                                      background-color: #fff;">                                                      <a href="#" target="_blank">                                                          <img src="cid:logo.png" mc:edit="logom.svg" style="max-width: 146px;" alt="" width="146"                                                              height="30" border="0"></a></td>
                                 </tr>
                                 <!-- END Logo -->                                                                          
                              </tbody>
                           </table>
                           <!-- END Header -->                                      <!-- Section 1 -->                                                                   
                           <div mc:repeatable="Select" mc:variant="Section 1">
                              <table width="100%" cellspacing="0" cellpadding="0" border="0" bgcolor="#fff">
                                 <tbody>
                                    <tr>
                                       <td class="text-center" style="color: #70AA18; font-family: ''Raleway'', Arial,sans-serif;                                                          font-size: 24px; line-height: 30px; text-align: center; font-weight: 700; padding-top: 20px;">
                                          <div mc:edit="text_5">                                                              Cashback Offer Activated</div>
                                       </td>
                                    </tr>
                                    <tr>
                                       <td class="text-center" style="color: #000000; font-family: ''Raleway'',sans-serif; font-size: 24px;                                                          line-height: 30px; text-align: center; font-weight: 100; padding-top: 8px; padding-bottom: 10px;">
                                          <div mc:edit="text_5" style="color: #000000; font-weight: 700;">                                                              Navigate to Cazhon.com to complete your shopping</div>
                                       </td>
                                    </tr>
                                    <tr style="text-align: center;">
                                       <td class="fluid-img" style="font-size: 0pt; line-height: 0pt;" width="40">                                                          <a href="#" target="_blank">                                                              <img src="cid:gifPath.gif" style="max-width: 400px;" alt="" width="400" border="0"></a></td>
                                    </tr>
                                    <tr>
                                       <td class="p30-15-0" style="padding: 0px 30px 0px;" bgcolor="#ffffff">
                                          <table width="100%" cellspacing="0" cellpadding="0" border="0">
                                             <tbody>
                                                <tr>
                                                   <td class="text-left" style="color: #5d5c5c; font-family: ''Raleway'', Arial,sans-serif;                                                                          font-size: 14px; line-height: 22px; text-align: left; padding-bottom: 22px;                                                                          padding-top: 10px;">
                                                      <div mc:edit="text_5">                                                                                               We noticed that you have activated the below store deals. Complete your shopping to earn cashback or reply "Yes" to this email if you already completed the shopping <br/><br/>    @@STORE_NM : @@CASHBACK_AMT<br/><br/>    Have questions? Visit our <a href="https://www.cazhon.com/faq" target="_blank" class="link-grey" style="color: #5d5c5c; text-decoration: underline;"><span class="link-grey" style="color: #5d5c5c; text-decoration: none;"> FAQ</span></a><br/><br/>    For further assistance, Visit our contact us<br/><br/>    We are happy to help you save money every day<br/><br/>    Shop, Save, and Earn with CazhOn! <br/><br/>    Regards, <br/>  Team CazhOn                 </div>
                                                   </td>
                                                </tr>
                                                <!--<tr>                                                     <td class="text-center" style="color: #5d5c5c; font-family: ''Raleway'', Arial,sans-serif;                                                                          font-size: 14px; line-height: 22px; text-align: center; padding-bottom: 22px;">                                                        <div mc:edit="text_5">                                                                              We are sharing a verification code to access your account. The code is valid for                                                                              <span style="color: #1072D6;">10 minutes</span> and usable only once.</div>                                                     </td>                                                  </tr>                                                  <tr>                                                     <td class="text-center" style="color: #5d5c5c; font-family: ''Raleway'', Arial,sans-serif;                                                                          font-size: 14px; line-height: 22px; text-align: center; padding-bottom: 22px;">                                                        <div mc:edit="text_5">                                                                              Once you have verified the code, you''ll be prompted to set a new password immediately.                                                                              This is to ensure that only you have access to your account.</div>                                                     </td>                                                  </tr>-->                                               
                                             </tbody>
                                          </table>
                                       </td>
                                    </tr>
                                 </tbody>
                              </table>
                           </div>
                           <!-- END Section 1 -->                                      <!-- Footer -->                                                                   
                           <table width="100%" cellspacing="0" cellpadding="0" border="0">
                              <tbody>
                                 <tr>
                                    <td style="border-radius: 0px 0px 3px 3px;" bgcolor="#fff">
                                       <table width="100%" cellspacing="0" cellpadding="0" border="0">
                                          <tbody>
                                             <tr>
                                                <td class="m-padder2 pb30" style="padding-bottom: 30px;" align="center">
                                                   <table class="center" style="text-align: center;" cellspacing="0" cellpadding="0"                                                                          border="0">
                                                      <tbody>
                                                         <tr>
                                                            <td class="img" style="font-size: 0pt; line-height: 0pt; text-align: left;" width="40">                                                                                      <a href="https://www.facebook.com/CazhOn-103972091776537/?ref=pages_you_manage" target="_blank">                                                                                          <img src="cid:fb.png" mc:edit="image_27" style="max-width: 26px;" alt="" width="26"                                                                                              height="26" border="0"></a></td>
                                                            <td class="img" style="font-size: 0pt; line-height: 0pt; text-align: left;" width="40">                                                                                      <a href="https://twitter.com/CazhOn" target="_blank">                                                                                          <img src="cid:tw.png" mc:edit="image_28" style="max-width: 26px;" alt="" width="26"                                                                                              height="26" border="0"></a></td>
                                                            <td class="img" style="font-size: 0pt; line-height: 0pt; text-align: left;" width="40">                                                                                      <a href="https://www.instagram.com/cazhonindia/" target="_blank">                                                                                          <img src="cid:insta.png" mc:edit="image_31" style="max-width: 26px;" alt="" width="26"                                                                                              height="26" border="0"></a></td>
                                                         </tr>
                                                      </tbody>
                                                   </table>
                                                </td>
                                             </tr>
                                             <tr>
                                                <td class="p30-15" style="border-top: 1px solid #ebebeb; padding: 30px; border-bottom: 1px solid #ebebeb;                                                                      background-color: #F6F7FB;" align="center">
                                                   <table cellspacing="0" cellpadding="0" border="0">
                                                      <tbody>
                                                         <tr>
                                                            <th class="column-top" style="font-size: 0pt; line-height: 0pt; padding: 0; margin: 0;                                                                                      font-weight: normal; vertical-align: top; float: left;">
                                                               <table cellspacing="0" cellpadding="0" border="0">
                                                                  <tbody>
                                                                     <tr>
                                                                        <td class="text-footer" style="color: #5d5c5c; font-family: ''Raleway'', Arial,sans-serif;                                                                                                      font-size: 13px; line-height: 22px; text-align: left;">
                                                                           <div>                                                                                                          <strong>About CazhOn</strong><br>                                                                                                          <a href="https://www.cazhon.com/aboutus" target="_blank" class="link-grey" style="color: #5d5c5c;                                                                                                              text-decoration: none;"><span class="link-grey" style="color: #5d5c5c; text-decoration: none;">                                                                                                                  About Us</span></a>                                                                                                          <br>                                                                                                          <a href="https://www.cazhon.com/privacy-policy" target="_blank" class="link-grey"                                                                                                              style="color: #5d5c5c; text-decoration: none;"><span class="link-grey" style="color: #5d5c5c;                                                                                                                  text-decoration: none;">Privacy Policy</span></a>                                                                                                          <br>                                                                                                          <a href="https://www.cazhon.com/terms-conditions" target="_blank" class="link-grey"                                                                                                              style="color: #5d5c5c; text-decoration: none;"><span class="link-grey" style="color: #5d5c5c;                                                                                                                  text-decoration: none;">Terms & Conditions</span></a>                                                                                                      </div>
                                                                        </td>
                                                                        <td class="text-footer" style="color: #5d5c5c; font-family: ''Raleway'', Arial,sans-serif;                                                                                                      font-size: 13px; line-height: 22px; text-align: left; padding-left: 20px;">
                                                                           <div>                                                                                                          <strong>Help & Support</strong><br>                                                                                                          <a href="https://www.cazhon.com/faq" target="_blank" class="link-grey" style="color: #5d5c5c; text-decoration: none;"><span class="link-grey" style="color: #5d5c5c; text-decoration: none;"> FAQ</span></a><br><a href="https://www.cazhon.com/how-cazhon-works" target="_blank" class="link-grey"                                                                                                              style="color: #5d5c5c; text-decoration: none;"><span class="link-grey" style="color: #5d5c5c;                                                                                                                  text-decoration: none;">Contact Us</span></a><br>                                                                                                          <a href="https://www.cazhon.com/contactus" target="_blank" class="link-grey"                                                                                                              style="color: #5d5c5c; text-decoration: none;"><span class="link-grey" style="color: #5d5c5c;                                                                                                                  text-decoration: none;">How CazhOn Works</span></a><br>                                                                                                      </div>
                                                                        </td>
                                                                     </tr>
                                                                  </tbody>
                                                               </table>
                                                            </th>
                                                            <th class="column-empty" style="font-size: 0pt; line-height: 0pt; padding: 0; margin: 0;                                                                                      font-weight: normal; direction: ltr;" width="20">                                                                                  </th>
                                                            <th class="column-top" style="font-size: 0pt; line-height: 0pt; padding: 0; margin: 0;                                                                                      font-weight: normal; vertical-align: top;" width="180">
                                                               <table width="100%" cellspacing="0" cellpadding="0" border="0">
                                                                  <tbody>
                                                                     <tr>
                                                                        <td class="text-footer" style="color: #5d5c5c; font-family: ''Raleway'', Arial,sans-serif;                                                                                                      font-size: 13px; line-height: 22px; text-align: left;">
                                                                           <div>                                                                                                          <strong>CazhOn Collections</strong><br>                                                                                                          <a href="https://www.cazhon.com/all/categories" target="_blank" class="link-grey" style="color: #5d5c5c;                                                                                                              text-decoration: none;"><span class="link-grey" style="color: #5d5c5c; text-decoration: none;">                                                                                                                  See All Categories</span></a>                                                                                                          <br>                                                                                                          <a href="https://www.cazhon.com/all/stores" target="_blank" class="link-grey" style="color: #5d5c5c;                                                                                                              text-decoration: none;"><span class="link-grey" style="color: #5d5c5c; text-decoration: none;">                                                                                                                  See All Stores</span></a>                                                                                                          <br>                                                                                                          <a href="https://www.cazhon.com/all/brands" target="_blank" class="link-grey" style="color: #5d5c5c;                                                                                                              text-decoration: none;"><span class="link-grey" style="color: #5d5c5c; text-decoration: none;">                                                                                                                  See All Brands</span></a>                                                                                                          <br>                                                                                                          <a href="https://www.cazhon.com/all/seasonalpages" target="_blank" class="link-grey" style="color: #5d5c5c; text-decoration: none;">                                                                                                              <span class="link-grey" style="color: #5d5c5c; text-decoration: none;">See All Festivals</span></a>                                                                                                          <br>                                                                                                          <a href="https://www.cazhon.com/all/cities" target="_blank" class="link-grey"                                                                                                              style="color: #5d5c5c; text-decoration: none;"><span class="link-grey" style="color: #5d5c5c;                                                                                                                  text-decoration: none;">See All Cities Deals</span></a>                                                                                                          <br>                                                                                                                                                                                                                </div>
                                                                        </td>
                                                                     </tr>
                                                                  </tbody>
                                                               </table>
                                                            </th>
                                                         </tr>
                                                      </tbody>
                                                   </table>
                                                </td>
                                             </tr>
                                             <tr>
                                                <td class="m-padder2" style="padding-bottom: 10px; background-color: #19244F;" align="center">
                                                   <table class="center" style="text-align: center;" cellspacing="0" cellpadding="0"                                                                          border="0">
                                                      <tbody>
                                                         <tr>
                                                            <td class="text-footer" style="color: #FFF; font-family: ''Raleway'', Arial,sans-serif;                                                                                      font-size: 13px; line-height: 22px; text-align: center; padding-top: 10px;">                                                                                      (&copy;) Copyright 2021,<a href="https://www.cazhon.com/" target="_blank" style="color: #8ad338;                                                                                          font-weight: 700;"> CazhOn</a>, all rights reserved.</td>
                                                         </tr>
                                                      </tbody>
                                                      </td>                                                              </tr>                                                          </tbody>                                                                                                           
                                                   </table>
                                                </td>
                                             </tr>
                                          </tbody>
                                       </table>
                                       <!-- END Footer -->                                                                        
                                    </td>
                                 </tr>
                              </tbody>
                           </table>
                           <!-- END Main -->                                            
                        </td>
                     </tr>
                  </tbody>
               </table>
   </body>
</html>'
	,'CazhOn | Offer Activated  - @@STORE_NM',1,GETDATE(),GETUTCDATE()
END
GO

--INSERT INTO dbo.tblnotificationlist 
--(
--	 notification_list_mdid, notification_type_mdid, notification_title, notification_description, open_new_tab, redirect_url, image_url, image_name
--	,start_date, end_date, notification_publish_type_mdid, active_flag, created_by, createddatetime, createddatetimeutc
--)

--SELECT '337CF526-CFC2-48DD-8C85-D8B522262EA4','c7375290-7c4c-4cd5-8a85-e247fb8cda10','Super Cool Cashback'	,'Congrats! You won super cool cashback on the shopping trip you made. Please visit myearnings/shopping trip'	,'0','','https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/','cashback_approved.jpg'		,'2022-01-17','2022-12-31','9fbaa816-2910-41d4-97b8-f3b97d97fc54',1,'ADMIN',GETDATE(),GETUTCDATE() UNION ALL
--SELECT '3D583611-2FAD-4D92-B315-F3434C6CC3C1','9681b7f4-54ba-4e24-945f-2861f1b9e7d4','Referral Bonus'		,'Hurray!! You earned Referral Cashback by referring your Friend'												,'0','','https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/','referral_approved.jpg'		,'2022-02-17','2022-12-31','9fbaa816-2910-41d4-97b8-f3b97d97fc54',1,'ADMIN',GETDATE(),GETUTCDATE() UNION ALL
--SELECT '6D885731-7C35-4F35-9F6C-44FEC4E088F0','1fb53efa-e8f2-421b-929c-2153d8d3839b','Welcome to CazhOn'	,'We are happy to have you as our valuable member of the CazhOn Family'											,'0','','https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/','welcome_bonus.jpg'			,'2022-03-17','2022-12-31','9fbaa816-2910-41d4-97b8-f3b97d97fc54',1,'ADMIN',GETDATE(),GETUTCDATE() UNION ALL
--SELECT 'A15336A1-6529-4ABB-8E96-AD7E1569CFA6','deb1e0f0-8b75-4c21-8c1a-935f22d2752c','CazhOn Campaign Offer','Summer Fashion Festival is Back, Get ready to enjoy a happy Summer'											,'0','','https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/','cahon_alert.jpg'				,'2022-04-17','2022-12-31','545598da-9f42-4cec-9cae-3401021ab027',1,'ADMIN',GETDATE(),GETUTCDATE() UNION ALL
--SELECT 'C4E4AB60-7E33-4BB0-B731-AA7CC593599B','d45d1051-96e4-4f8f-b757-bce472118a22','CazhOn Days Deal'		,'This 24-hour deal is coming in Hot! Browse our Deal of the Day.'												,'0','','https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/','wow_wednesday.jpg'			,'2022-06-01','2022-12-31','545598da-9f42-4cec-9cae-3401021ab027',1,'ADMIN',GETDATE(),GETUTCDATE() UNION ALL
--SELECT 'DCB29895-5992-452A-A936-3B75F652C71C','c7fa3bfb-bb35-4dbb-abf1-056fbd12b1f4','CazhOn Giveaway'		,'Congrats! You won a giveway. Please contact our Team at contact@cazhon.com'									,'1','https://twitter.com/CazhOn/status/1516401209107570690','https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/','cazhon_giveaway.jpg','2022-05-17','2022-12-31','9fbaa816-2910-41d4-97b8-f3b97d97fc54',1,'ADMIN',GETDATE(),GETUTCDATE()
--GO


--mobile recharge operator
IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'Airtel' )
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT 'A812BFD3-5DE3-41A1-956A-169A5489949A','Airtel','AR',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','airtel.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'BSNL')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT 'D74D4E90-CD15-4B29-A574-61EB84DABFDF','BSNL','BS',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','bsnl.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'Idea')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT 'E48B1774-F0AE-409F-BA66-1776BB3ADDC7','Idea','ID',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','idea.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'Jio')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT '2EBF08D0-9135-45CF-9D02-D9C567D8FD60','Jio','RJ',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','jio.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'Vodafone')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT '31D2EFE8-9380-4D70-B913-423D1190642A','Vodafone','VF',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','vodafone.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'Docomo')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT 'A4017278-CFDE-4C5B-8B19-76DAC5C0CCCD','Docomo','DC',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','docomo.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'MTNL')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT '840D5CDE-EFCA-469A-9BE1-94E8E54D8B28','MTNL','MT',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','mtnl.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblcircle WHERE circle_displayname = 'Andhra Pradesh' )
BEGIN
	INSERT INTO dbo.tblcircle (circle_guid, circle_displayname, circle_value, activeflag, createddatetime, createddatetimeutc)
	SELECT '0C18E9DE-37F2-468F-8C8F-A084A496065D','Andhra Pradesh','AP',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '0E0016DA-33D4-4A8C-87BD-FF2165D1F4F6','Assam','AS',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '0ED881AC-0593-4D5E-8699-C44FEEE4D7FB','Bihar Jharkhand','BR',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '235CD2EF-A9E6-4C77-A821-BC9018EA70B3','Chennai','MAA',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '307B7261-64CB-4677-9C8F-D64375A3629E','Delhi NCR','DL',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '3646E5EB-B5C8-4799-BD0A-73136094D67D','Gujarat','GJ',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '385B074B-177C-4050-B9A2-17AB5E188252','Haryana','HR',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '5BAC91D3-A37B-41CF-BFF2-28CC8F2E01A6','Himachal Pradesh','HP',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '5C936623-44A2-47D5-9B7E-8FB79C8937C1','Jammu Kashmir','JK',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '8444F827-B1C5-4A2C-8246-453CB6CA994A','Karnataka','KA',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '8CF25E54-F623-44AF-91DD-79249FB3AF92','Kerala','KL',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '9326719D-D823-4570-BCF2-F4A1A56CF632','Kolkata','KO',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT '9CECFE14-18F5-4795-91E8-A3CCB9D52295','Madhya Pradesh Chhattisgarh','MP',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'A29D1623-F74A-4065-8485-B037DE775A2B','Maharashtra','MH',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'AD244187-A033-45CB-A81E-CA9B2090A615','Mumbai','MU',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'C81456A2-1EB3-46B9-9A82-8BDBAEA169D3','North East','NE',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'D8B58843-7D5D-4EAC-B906-54B33FFFE3D9','Odishaa','OR',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'D9DA168E-625F-47EA-A21D-B7A47B010308','Punjab','PB',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'EE19837F-8285-4CF1-85E2-2028A22952C6','Rajasthan','RJ',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'F81DD3EA-E229-4653-8B83-A1AFBB3A6FB1','Tamil Nadu','TN',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'FAFBEDDA-6BFC-415D-B0D9-812D14BE5D41','UP East','UE',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'FD8DF17F-3D0E-48A4-8616-658DEF961A97','UP West','UW',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'FFB79464-3AA0-4DD4-8CDD-0DA599E64659','West Bengal','WB',1,GETDATE(),GETUTCDATE()
END
GO

IF ( SELECT COUNT(1) FROM dbo.tblstoremeta ) = 0
BEGIN
	INSERT INTO dbo.tblstoremeta (store_mdid, store_mdname, store_name, vendor_name, vendor_name_guid, active_flag, createddatetime, createddatetimeutc)
	SELECT
		A.store_mdid, A.store_mdname, A.store_name, B.lkuplist_name as vendor_name, B.lkuplist_mdid as vendor_name_guid, 1, GETDATE(), GETUTCDATE()
	FROM
	( SELECT DISTINCT store_mdid, store_mdname, store_name FROM dbo.tblstore )A
	LEFT JOIN dbo.tblstoremeta S ON S.store_mdid = A.store_mdid
	CROSS JOIN (SELECT lkuplist_mdid, lkuplist_name, lkuplist_code FROM dbo.tbllkuplist WHERE lkuplist_code LIKE '@vendorname%' AND active_flag = 1) B
	WHERE S.store_meta_id IS NULL
	ORDER BY B.lkuplist_name, A.store_name

	UPDATE S SET S.vendor_store_name = C.vendor
	FROM dbo.tblstoremeta S
		INNER JOIN ( SELECT DISTINCT store_name, vendor from tblcouponfeed ) C
			ON C.store_name = S.store_name
			AND C.vendor = S.vendor_name
	WHERE S.vendor_store_name IS NULL

	UPDATE S SET S.vendor_store_name = 'Goibibo (Flights)' FROM dbo.tblstoremeta S WHERE S.store_mdname = 'goibibo' AND vendor_name =  'Inrdeals'
	UPDATE S SET S.vendor_store_name = 'Makemytrip(Domestic Flights)' FROM dbo.tblstoremeta S WHERE S.store_mdname = 'makemytrip' AND vendor_name =  'Inrdeals'
	UPDATE S SET S.vendor_store_name = 'Paytm_App' FROM dbo.tblstoremeta S WHERE S.store_mdname = 'paytmmall' AND vendor_name =  'Inrdeals'

	UPDATE S SET color_code = '#1d96dd' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'flipkart'
	UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'boat'
	UPDATE S SET color_code = '#e53086' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'myntra'
	UPDATE S SET color_code = '#131921' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'amazonindia'
	UPDATE S SET color_code = '#93d042' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'MamaEarth'
	UPDATE S SET color_code = '#020202' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'wow'
	UPDATE S SET color_code = '#f43397' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'meesho'
	UPDATE S SET color_code = '#693991' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'freshtohome'
	UPDATE S SET color_code = '#d11243' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'licious'
	UPDATE S SET color_code = '#1a1a1a' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lakme'
																  
	UPDATE S SET color_code = '#007437' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mothersparsh'
	UPDATE S SET color_code = '#005baa' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'durex'
	UPDATE S SET color_code = '#2274e0' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'goibibo'
	UPDATE S SET color_code = '#0b7846' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'biotique'
	UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tata1img'
	UPDATE S SET color_code = '#00d9cc' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'happilyunmarried'
	UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'adidas'
	UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cromaretail'
	UPDATE S SET color_code = '#5f2267' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'arata'
	UPDATE S SET color_code = '#e40046' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'snapdeal'
	UPDATE S SET color_code = '#006491' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dominos'
	UPDATE S SET color_code = '#FC6C63' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = '1mg'


END
GO

--------------

--Run Frequency

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@runfrequency' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '2c93ae4a-e766-4e3b-aa44-95cb2026676b','@runfrequency','Run Frequency','@runfrequency',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@runfrequency_dailyevery2hrs' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '08d96d09-0f4f-4a45-9dca-b50e29ac403c','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Every 1 Hr','@runfrequency_dailyevery1hr',1,getdate(),getutcdate() union all
	SELECT '1406084d-c99f-48c5-b397-0bb3c10da1b3','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Every 2 Hrs','@runfrequency_dailyevery2hrs',1,getdate(),getutcdate() union all
	SELECT 'cf63da16-feda-4d2e-919e-8fef8a10312f','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Every 4 Hrs','@runfrequency_dailyevery4hrs',1,getdate(),getutcdate() union all
	SELECT '0f321047-c3cc-4b2e-b68a-607845a3ce22','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Every 6 Hrs','@runfrequency_dailyevery6hrs',1,getdate(),getutcdate()
END
GO

--------------

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@sectionstoreorderby')
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc)
	SELECT '3ec2f82b-32d6-4661-a9e2-556dbc160dd7','@sectionstoreorderby','Section Store Order By','@sectionstoreorderby',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@sectionstoreorderby_todayspopulardeals' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT 'a8be4529-5d94-4316-a23e-7c484f6bae2f','3ec2f82b-32d6-4661-a9e2-556dbc160dd7','Top Cash Back Deals','@sectionstoreorderby_topcashbackdeals',1,getdate(),getutcdate(),'Top Cash Back Deals' union all
	SELECT '8169981a-636f-4c68-a039-59a66b9a1f2e','3ec2f82b-32d6-4661-a9e2-556dbc160dd7','Todays Popular Deals','@sectionstoreorderby_todayspopulardeals',1,getdate(),getutcdate(),'Today''s Popular Deals' union all
	SELECT '06912ca0-51d1-43b1-8632-84e95e4dd5b2','3ec2f82b-32d6-4661-a9e2-556dbc160dd7','Food Category','@sectionstoreorderby_foodcategory',1,getdate(),getutcdate(),'Food Category' union all
	SELECT 'd3bb571a-4991-462c-9039-72bf66e360ae','3ec2f82b-32d6-4661-a9e2-556dbc160dd7','Daily Deals','@sectionstoreorderby_dailydeals',1,getdate(),getutcdate(),'Daily Deals' union all
	SELECT 'cd3b2280-c81c-4bcb-af67-c03d6dc03596','3ec2f82b-32d6-4661-a9e2-556dbc160dd7','Travel Category','@sectionstoreorderby_travelcategory',1,getdate(),getutcdate(),'Travel Category' union all
	SELECT '385e9d81-de67-436a-bf96-18468b27a893','3ec2f82b-32d6-4661-a9e2-556dbc160dd7','Deals of the week','@sectionstoreorderby_dealsoftheweek',1,getdate(),getutcdate(),'Deals of the week' union all
	SELECT 'be07ec50-9dc1-4ce3-9183-8d60e4c606b4','3ec2f82b-32d6-4661-a9e2-556dbc160dd7','Top Store Search','@sectionstoreorderby_topstoresearch',1,getdate(),getutcdate(),'Top Store Search'
END
GO

--------------

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@globalpostbackstatus_verified' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc)
	SELECT '0feb4f4c-5916-4524-bdab-1a6ba276e721', '83ac9dd0-f3e5-4773-80a0-079e64d77a80', 'Verified','@globalpostbackstatus_verified',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'Coupon Feed - INRDeals')
BEGIN

	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'Coupon Feed - INRDeals','0f321047-c3cc-4b2e-b68a-607845a3ce22','This process updates "dbo.tblstoreoffer" table based on the data from API call - "dbo.tbl_stg_couponfeed"',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'Global Post Back - Missing Entries','cf63da16-feda-4d2e-919e-8fef8a10312f','This process updates the missing globalpostback entires from "dbo.tbl_raw_globalpostback" table based on the data from API call',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'Global Post Back - Shoppingtrip','cf63da16-feda-4d2e-919e-8fef8a10312f','This process updates "dbo.tblshoppingtrip" table based on the data from "dbo.tblglobalpostback"s table',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'Shopping Trip - No Cash Back','cf63da16-feda-4d2e-919e-8fef8a10312f','This process updates the shopping trip as "No Cash Back" on 6th day when there is no data received from globalpostback in last 5 days',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'Referral Bonus - User','0f321047-c3cc-4b2e-b68a-607845a3ce22','This process updates the referral bonus amount to the referred by user when the referral user completes their first succesful txn',1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 'Shopping Trip - Cashback Offer Activated','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process identifies the User has just activated the cashback and did not complete shopingtrip',1,GETDATE(),GETUTCDATE()

END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_couponfeed_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 1,'STORED PROC','dbo.sp_update_couponfeed_job',1,1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 2,'STORED PROC','dbo.sp_update_globalpostback_from_apidata_job ',1,1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 3,'STORED PROC','dbo.sp_update_shoppingtrip_status_job',1,1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 4,'STORED PROC','dbo.sp_update_pending_shoppingtrip_job',1,1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 5,'STORED PROC','dbo.sp_update_user_referral_amount_job',1,1,GETDATE(),GETUTCDATE() UNION ALL
	SELECT 6,'STORED PROC','dbo.sp_save_user_email_notification_cashback_offer_activated_job',1,1,GETDATE(),GETUTCDATE()
END
GO

--------------------------------

--26/10/2022

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbloperatortype WHERE operatortype = 'Prepaid')
BEGIN
	INSERT INTO dbo.tbloperatortype (operatortype_guid, operatortype, activeflag, createddatetime, createddatetimeutc)
	SELECT '6F84479C-59C5-4294-B98D-7E674F1B67F4','Prepaid',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbloperatormargin WHERE operatormargin_guid = 'F91FAD71-9C9F-4BB9-A9A5-DAF0011907DF' 
			AND operator_guid = 'A812BFD3-5DE3-41A1-956A-169A5489949A' AND operatortype_guid = '6F84479C-59C5-4294-B98D-7E674F1B67F4')
BEGIN
	INSERT INTO dbo.tbloperatormargin ( operatormargin_guid, operator_guid, operatortype_guid, margin_commission_lkupmdid, value_from, value_to, margin_value, comments, activeflag, createddatetime, createddatetimeutc )
	SELECT 'F91FAD71-9C9F-4BB9-A9A5-DAF0011907DF', 'A812BFD3-5DE3-41A1-956A-169A5489949A', '6F84479C-59C5-4294-B98D-7E674F1B67F4', 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, 100, 2.35, 'Below 101=2.35% Rest 3.1%', 1, GETDATE(), GETUTCDATE() UNION ALL
	SELECT '23734A7C-9EC5-47C2-ACDF-AF7552170DB6', 'A812BFD3-5DE3-41A1-956A-169A5489949A', '6F84479C-59C5-4294-B98D-7E674F1B67F4', 'a36b1181-d423-4af3-9b17-5a361a510b61', 101, 999999, 3.1, 'Below 101=2.35% Rest 3.1%', 1, GETDATE(), GETUTCDATE() UNION ALL
	SELECT '618CAE70-438B-42C5-B453-D853861242F3', 'D74D4E90-CD15-4B29-A574-61EB84DABFDF', '6F84479C-59C5-4294-B98D-7E674F1B67F4', 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, 999999, 6.5, '', 1, GETDATE(), GETUTCDATE() UNION ALL
	SELECT '59570569-6155-4439-8745-D34403661592', 'E48B1774-F0AE-409F-BA66-1776BB3ADDC7', '6F84479C-59C5-4294-B98D-7E674F1B67F4', 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, 999999, 4.25, '', 1, GETDATE(), GETUTCDATE() UNION ALL
	SELECT '63CF23FD-CECA-4CFE-833D-A2E4F7607500', '31D2EFE8-9380-4D70-B913-423D1190642A', '6F84479C-59C5-4294-B98D-7E674F1B67F4', 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, 999999, 4.25, '', 1, GETDATE(), GETUTCDATE() UNION ALL
	SELECT 'C04ECFFF-E71A-4536-949A-DF67C61550DB', '2EBF08D0-9135-45CF-9D02-D9C567D8FD60', '6F84479C-59C5-4294-B98D-7E674F1B67F4', 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, 999999, 4, '', 1, GETDATE(), GETUTCDATE()
END
GO


IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'Mobile Recharge - Cashback')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'Mobile Recharge - Cashback','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tblusertransaction & dbo.tbluser" tables based on the success mobile recharge',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_recharge_transaction_cashback_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 7,'STORED PROC','dbo.sp_update_recharge_transaction_cashback_job',1,1,GETDATE(),GETUTCDATE()
END
GO


IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_mobilerecharge' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'a7e378c9-d464-43c2-bc60-d7d6006e9b21','44d0e318-7a50-43df-95f9-32932a63ddd1','Mobile Recharge','@transactiontype_mobilerecharge',1,getdate(),getutcdate()
END
GO

UPDATE O SET activeflag = 0 FROM dbo.tbloperator O WHERE activeflag = 1 AND operator_value IN ('DC','MT')
GO

UPDATE S SET color_code = '#72046B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'libas'
UPDATE S SET color_code = '#181818' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'puma'
UPDATE S SET color_code = '#BD8B13' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'etihadairways'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hp'
GO

UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = '1mg'
UPDATE S SET color_code = '#C21E2E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = '2gud'
UPDATE S SET color_code = '#306EE5' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = '360totalsecurity'
UPDATE S SET color_code = '#C0083E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = '5paisa'
UPDATE S SET color_code = '#313030' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = '99designs'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'abebooks'
UPDATE S SET color_code = '#032146' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ace2three'
UPDATE S SET color_code = '#85CAA8' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'acer'
UPDATE S SET color_code = '#7C47E1' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ackocar'
UPDATE S SET color_code = '#E21221' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'adda247'
UPDATE S SET color_code = '#FF1212' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'adda52'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'adidas'
UPDATE S SET color_code = '#003F7F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'adorama'
UPDATE S SET color_code = '#414142' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'adorna'
UPDATE S SET color_code = '#5A5B5B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'agoda'
UPDATE S SET color_code = '#FF0000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'airasia'
UPDATE S SET color_code = '#FF385C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'airbnb'
UPDATE S SET color_code = '#582C4F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'airvistara'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'airycloth'
UPDATE S SET color_code = '#6596AE' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ajio'
UPDATE S SET color_code = '#07162D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'akbartravels'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'alamy'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'alchemlife'
UPDATE S SET color_code = '#FF6600' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'alibaba'
UPDATE S SET color_code = '#091626' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'allensolly'
UPDATE S SET color_code = '#0F0F12' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'altbalajicpi'
UPDATE S SET color_code = '#FF9900' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'amazonindia'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'andindia'
UPDATE S SET color_code = '#084480' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'angelbroking'
UPDATE S SET color_code = '#0E83A5' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'apollo247'
UPDATE S SET color_code = '#D5D5D5' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'apple'
UPDATE S SET color_code = '#5F2267' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'arata'
UPDATE S SET color_code = '#F6CA35' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'artcraft'
UPDATE S SET color_code = '#001E62' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'asics'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'autodesk'
UPDATE S SET color_code = '#04121A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'avast'
UPDATE S SET color_code = '#0C73FE' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'aviasales'
UPDATE S SET color_code = '#737574' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'axiobiostore'
UPDATE S SET color_code = '#81003C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'axisdirect'
UPDATE S SET color_code = '#006AD0' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bajaj'
UPDATE S SET color_code = '#FD6C24' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'banggood'
UPDATE S SET color_code = '#FCC604' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'basicslife'
UPDATE S SET color_code = '#E60000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bata'
UPDATE S SET color_code = '#191919' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'beardo'
UPDATE S SET color_code = '#1AA1A8' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'beato'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bebodywise'
UPDATE S SET color_code = '#2B2F33' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'behrouzbiryani'
UPDATE S SET color_code = '#1C1C1C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bellavita'
UPDATE S SET color_code = '#222222' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bellewholesale'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'berrylook'
UPDATE S SET color_code = '#006AB2' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bestsourcenutrition'
UPDATE S SET color_code = '#1A674B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'betwinner'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bewakoof'
UPDATE S SET color_code = '#F68420' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bharatmatrimony'
UPDATE S SET color_code = '#B3212B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'biba'
UPDATE S SET color_code = '#EC1C24' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bigbasket'
UPDATE S SET color_code = '#002D5E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bigcommerce'
UPDATE S SET color_code = '#F48120' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bigrock'
UPDATE S SET color_code = '#0389FE' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bigsmall'
UPDATE S SET color_code = '#0F5640' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'biotique'
UPDATE S SET color_code = '#023F85' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'birkenstock'
UPDATE S SET color_code = '#56C0AD' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bisleri'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bitdefender'
UPDATE S SET color_code = '#054752' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'blablacar'
UPDATE S SET color_code = '#00C75F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'blackshark'
UPDATE S SET color_code = '#98C9FF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'blinctrip'
UPDATE S SET color_code = '#002F54' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'blinkist'
UPDATE S SET color_code = '#3776B9' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bluehost'
UPDATE S SET color_code = '#001E38' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bluestone'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'boat'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'boddess'
UPDATE S SET color_code = '#111111' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bodybuilding'
UPDATE S SET color_code = '#004236' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bodyshop'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'boldcare'
UPDATE S SET color_code = '#434341' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'bombayshavingcompany'
UPDATE S SET color_code = '#231F21' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'brandfactory'
UPDATE S SET color_code = '#FD8431' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'burgerking'
UPDATE S SET color_code = '#813588' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'byjus'
UPDATE S SET color_code = '#2D006B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cadburygifting'
UPDATE S SET color_code = '#333333' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cafago'
UPDATE S SET color_code = '#343433' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'candere'
UPDATE S SET color_code = '#24282C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cardekho'
UPDATE S SET color_code = '#FCDF00' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'carehealthinsurance'
UPDATE S SET color_code = '#241F21' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'carnival'
UPDATE S SET color_code = '#0059A3' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cars24'
UPDATE S SET color_code = '#193950' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'carwale'
UPDATE S SET color_code = '#42C8B7' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cashify'
UPDATE S SET color_code = '#0053AA' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ceat'
UPDATE S SET color_code = '#2A8DD0' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cesdeals'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'charleskeith'
UPDATE S SET color_code = '#FECD08' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cheapticket'
UPDATE S SET color_code = '#192033' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'chumbak'
UPDATE S SET color_code = '#353A36' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'circleone'
UPDATE S SET color_code = '#CA031E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'citibank'
UPDATE S SET color_code = '#4B4B4D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cityfurnish'
UPDATE S SET color_code = '#221E1F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'clarks'
UPDATE S SET color_code = '#FF4F17' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cleartrip'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'clovia'
UPDATE S SET color_code = '#F3B93B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cocomo'
UPDATE S SET color_code = '#B17F5D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cocosoul'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'coggles'
UPDATE S SET color_code = '#5A8495' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'colorbar'
UPDATE S SET color_code = '#747578' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'confirmtkt'
UPDATE S SET color_code = '#FCCA00' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'crazybulk'
UPDATE S SET color_code = '#101010' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cred'
UPDATE S SET color_code = '#94B46A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'creditmantri'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'crocs'
UPDATE S SET color_code = '#03E8BF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cromaretail'
UPDATE S SET color_code = '#010101' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'crossloop'
UPDATE S SET color_code = '#2B2B2B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cuemaths'
UPDATE S SET color_code = '#020202' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'cupshe'
UPDATE S SET color_code = '#010101' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dailyobjects'
UPDATE S SET color_code = '#F96025' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'damensch'
UPDATE S SET color_code = '#FCAF18' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dantaherbs'
UPDATE S SET color_code = '#03EF62' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'datacamp'
UPDATE S SET color_code = '#0079BA' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'decathlon'
UPDATE S SET color_code = '#0076CE' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dell'
UPDATE S SET color_code = '#5B6871' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dermalogica'
UPDATE S SET color_code = '#131927' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'disneyhotstar'
UPDATE S SET color_code = '#03A62C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'docsapp'
UPDATE S SET color_code = '#0173AA' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dominos'
UPDATE S SET color_code = '#DF0306' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dream11'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dresslily'
UPDATE S SET color_code = '#2699F0' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'droom'
UPDATE S SET color_code = '#08A94E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'drvaidya'
UPDATE S SET color_code = '#F26829' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'dunkindonuts'
UPDATE S SET color_code = '#005BAA' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'durex'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'durian'
UPDATE S SET color_code = '#E24D54' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'earthrhythm'
UPDATE S SET color_code = '#006BB1' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'easemytrip'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'eastessence'
UPDATE S SET color_code = '#B4241F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'edugorilla'
UPDATE S SET color_code = '#FFB750' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'eduonix'
UPDATE S SET color_code = '#0C5498' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'edureka'
UPDATE S SET color_code = '#002456' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ekeeda'
UPDATE S SET color_code = '#007FAC' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'element14'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'enchanteur'
UPDATE S SET color_code = '#235094' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'equitasbank'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ericdress'
UPDATE S SET color_code = '#BD8B13' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'etihadairways'
UPDATE S SET color_code = '#202843' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'expedia'
UPDATE S SET color_code = '#6E05EA' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'faasos'
UPDATE S SET color_code = '#040101' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'faballey'
UPDATE S SET color_code = '#903233' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fabindia'
UPDATE S SET color_code = '#060807' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'facescanada'
UPDATE S SET color_code = '#0C3F18' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fanfight'
UPDATE S SET color_code = '#6A73D4' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fastcomet'
UPDATE S SET color_code = '#222222' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fastrack'
UPDATE S SET color_code = '#D0AF21' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fernsnpetals'
UPDATE S SET color_code = '#111111' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'finhealcapital'
UPDATE S SET color_code = '#C02623' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'firangibake'
UPDATE S SET color_code = '#F39324' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'firstcry'
UPDATE S SET color_code = '#52AC28' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fitspire'
UPDATE S SET color_code = '#404145' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fiverrhybrid'
UPDATE S SET color_code = '#33347A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'flaberry'
UPDATE S SET color_code = '#2874F0' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'flipkart'
UPDATE S SET color_code = '#050505' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'floryday'
UPDATE S SET color_code = '#394A0C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'floweraura'
UPDATE S SET color_code = '#313F49' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'foreo'
UPDATE S SET color_code = '#E5CB8F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'forestessentialsindia'
UPDATE S SET color_code = '#111111' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'forever21'
UPDATE S SET color_code = '#242424' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fossil'
UPDATE S SET color_code = '#633688' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'freshtohome'
UPDATE S SET color_code = '#00A6FF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'fun88'
UPDATE S SET color_code = '#152A40' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'furlenco'
UPDATE S SET color_code = '#08B3E9' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'furosports'
UPDATE S SET color_code = '#F05F00' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'g2a'
UPDATE S SET color_code = '#868586' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gadgets360'
UPDATE S SET color_code = '#398AC9' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gamesdeal'
UPDATE S SET color_code = '#868686' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gap'
UPDATE S SET color_code = '#002196' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gasjeans'
UPDATE S SET color_code = '#030303' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gearbest'
UPDATE S SET color_code = '#F03F3B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'geekbuying'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gettransfer'
UPDATE S SET color_code = '#092143' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'giftsmate'
UPDATE S SET color_code = '#020202' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'glasseslit'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'globaldesi'
UPDATE S SET color_code = '#DC7F01' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'globalshiksha'
UPDATE S SET color_code = '#272727' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'goair'
UPDATE S SET color_code = '#111111' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'godaddy'
UPDATE S SET color_code = '#F1662C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'goibibo'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gonoise'
UPDATE S SET color_code = '#BB945C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'grandbazarist'
UPDATE S SET color_code = '#34AEB5' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'greycampus'
UPDATE S SET color_code = '#7B6422' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'grofers'
UPDATE S SET color_code = '#444444' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'groww'
UPDATE S SET color_code = '#CD131E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gullyrummy'
UPDATE S SET color_code = '#040707' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'gyftr'
UPDATE S SET color_code = '#CF102D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hamleys'
UPDATE S SET color_code = '#00D9CC' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'happilyunmarried'
UPDATE S SET color_code = '#0E7BB2' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'harmanaudio'
UPDATE S SET color_code = '#E31E24' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'havells'
UPDATE S SET color_code = '#F37920' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'healthandglow'
UPDATE S SET color_code = '#00BFBF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'healthkart'
UPDATE S SET color_code = '#05B493' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'healthmug'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'healthxp'
UPDATE S SET color_code = '#FE6B00' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'himalaya'
UPDATE S SET color_code = '#00B1CD' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hindustantimes'
UPDATE S SET color_code = '#E50010' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hm'
UPDATE S SET color_code = '#F68B51' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hostgator'
UPDATE S SET color_code = '#673DE6' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hostinger'
UPDATE S SET color_code = '#D12D2C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hotelscom'
UPDATE S SET color_code = '#2C4162' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hotelscombined'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'hp'
UPDATE S SET color_code = '#034A7C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'icici'
UPDATE S SET color_code = '#458500' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'iherb'
UPDATE S SET color_code = '#207CFB' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'imyfone'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'indianterrain'
UPDATE S SET color_code = '#8F191F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'indusind'
UPDATE S SET color_code = '#DB3E19' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'industrybuying'
UPDATE S SET color_code = '#034083' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'interserver'
UPDATE S SET color_code = '#FF7803' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'iqoption'
UPDATE S SET color_code = '#252994' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'irctc'
UPDATE S SET color_code = '#2D3867' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'itcestore'
UPDATE S SET color_code = '#FF4E01' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ixigo'
UPDATE S SET color_code = '#012689' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'jackjones'
UPDATE S SET color_code = '#FF3300' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'jbl'
UPDATE S SET color_code = '#1CAAE0' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'jetradarcom'
UPDATE S SET color_code = '#9D206B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'jewelmaze'
UPDATE S SET color_code = '#008ECC' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'jiomart'
UPDATE S SET color_code = '#C74D1D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'jivaayurveda'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'jockey'
UPDATE S SET color_code = '#040404' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'johnjacobs'
UPDATE S SET color_code = '#A76B5B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'justherbs'
UPDATE S SET color_code = '#BB8950' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kalkifashion'
UPDATE S SET color_code = '#A86728' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kamaayurveda'
UPDATE S SET color_code = '#1A1A1A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kapiva'
UPDATE S SET color_code = '#838385' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kayayouth'
UPDATE S SET color_code = '#110F0D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ketto'
UPDATE S SET color_code = '#E4002B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kfc'
UPDATE S SET color_code = '#AA9185' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'khadiessentials'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kiehls'
UPDATE S SET color_code = '#434345' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kinohimitsu'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kirobeauty'
UPDATE S SET color_code = '#383D43' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kiwicom'
UPDATE S SET color_code = '#26BEC9' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kkday'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'koovs'
UPDATE S SET color_code = '#7C9EAE' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'kotak811'
UPDATE S SET color_code = '#404041' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'labelritukumar'
UPDATE S SET color_code = '#1A1A1A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lakme'
UPDATE S SET color_code = '#020020' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'leadpages'
UPDATE S SET color_code = '#E2221A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lenovo'
UPDATE S SET color_code = '#010045' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lenskart'
UPDATE S SET color_code = '#1976D2' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'letyshops'
UPDATE S SET color_code = '#C51230' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'levis'
UPDATE S SET color_code = '#6E6F71' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lg'
UPDATE S SET color_code = '#72046B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'libas'
UPDATE S SET color_code = '#ED1C24' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'libertyshoes'
UPDATE S SET color_code = '#4B4F54' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'licious'
UPDATE S SET color_code = '#1A1918' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lifestylestores'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lightinthebox'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lilicloth'
UPDATE S SET color_code = '#58595B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'liquidweb'
UPDATE S SET color_code = '#BA2027' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'livehindustan'
UPDATE S SET color_code = '#07516B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lottokings'
UPDATE S SET color_code = '#69A507' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lottoland'
UPDATE S SET color_code = '#54585A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'luckyvitamin'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'luxuryescapes'
UPDATE S SET color_code = '#58243A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'lybrate'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'macys'
UPDATE S SET color_code = '#98C93C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'magzter'
UPDATE S SET color_code = '#EB2226' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'makemytrip'
UPDATE S SET color_code = '#0A468C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'malaysiaairlines'
UPDATE S SET color_code = '#028CC2' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mamaearth'
UPDATE S SET color_code = '#24568D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'manmatters'
UPDATE S SET color_code = '#F28A1E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'manyavar'
UPDATE S SET color_code = '#1B1F23' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'markryden'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'marksandspencer'
UPDATE S SET color_code = '#1C1C1C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'marriott'
UPDATE S SET color_code = '#1A3F75' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'maxlife'
UPDATE S SET color_code = '#C01818' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mcafee'
UPDATE S SET color_code = '#8D9895' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mcaffeine'
UPDATE S SET color_code = '#FCBC0C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mcdonalds'
UPDATE S SET color_code = '#1979F2' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'medibuddy'
UPDATE S SET color_code = '#10847E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'medlife'
UPDATE S SET color_code = '#F43397' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'meesho'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mensxp'
UPDATE S SET color_code = '#55B0CC' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'merricart'
UPDATE S SET color_code = '#E30024' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'metroshoes'
UPDATE S SET color_code = '#2297BE' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mfine'
UPDATE S SET color_code = '#EB637A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'miabytanishq'
UPDATE S SET color_code = '#686868' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'microsoftstore'
UPDATE S SET color_code = '#211F1F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'milanoo'
UPDATE S SET color_code = '#024A90' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'millennium'
UPDATE S SET color_code = '#434142' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'miniinthebox'
UPDATE S SET color_code = '#771722' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mirraw'
UPDATE S SET color_code = '#D82733' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'moglix'
UPDATE S SET color_code = '#1D1E23' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'moneytap'
UPDATE S SET color_code = '#2C4587' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mothercare'
UPDATE S SET color_code = '#007337' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mothersparsh'
UPDATE S SET color_code = '#FF1E46' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mpl'
UPDATE S SET color_code = '#FFD800' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'muscleblaze'
UPDATE S SET color_code = '#DA191F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'muthoot'
UPDATE S SET color_code = '#2A333E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mybillbook'
UPDATE S SET color_code = '#C69E58' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mydreamstore'
UPDATE S SET color_code = '#5562EB' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'mymoneykarma'
UPDATE S SET color_code = '#4D4F53' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'myproteinindia'
UPDATE S SET color_code = '#061DBF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'naaptol'
UPDATE S SET color_code = '#EA5753' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nearbuy'
UPDATE S SET color_code = '#84BE52' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'netmeds'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'newchic'
UPDATE S SET color_code = '#2F343E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nicobar'
UPDATE S SET color_code = '#111111' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nike'
UPDATE S SET color_code = '#01AFEF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nilkamal'
UPDATE S SET color_code = '#3F3B3C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ninecolours'
UPDATE S SET color_code = '#0032A0' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nivea'
UPDATE S SET color_code = '#0280CC' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nnnow'
UPDATE S SET color_code = '#C69E58' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nobero'
UPDATE S SET color_code = '#ED4B47' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'noocube'
UPDATE S SET color_code = '#151922' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nordpass'
UPDATE S SET color_code = '#03275B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'northmist'
UPDATE S SET color_code = '#242424' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'norton'
UPDATE S SET color_code = '#FC2779' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'nykaa'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ola'
UPDATE S SET color_code = '#002F34' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'olx'
UPDATE S SET color_code = '#68664E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'onegreen'
UPDATE S SET color_code = '#F61D2A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'oneplus'
UPDATE S SET color_code = '#222221' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'only'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'oppoindia'
UPDATE S SET color_code = '#305B40' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'organicharvest'
UPDATE S SET color_code = '#E3072D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ovenstory'
UPDATE S SET color_code = '#6BBD58' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'oziva'
UPDATE S SET color_code = '#0066FF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'paisabazaar'
UPDATE S SET color_code = '#00969A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'pantaloons'
UPDATE S SET color_code = '#D92231' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'parallels'
UPDATE S SET color_code = '#982221' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'patanjali'
UPDATE S SET color_code = '#454545' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'patpat'
UPDATE S SET color_code = '#213368' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'paytmmall'
UPDATE S SET color_code = '#4B4B4B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'peesafe'
UPDATE S SET color_code = '#CB2346' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'pepperfry'
UPDATE S SET color_code = '#071E34' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'peterengland'
UPDATE S SET color_code = '#005BB7' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'pg'
UPDATE S SET color_code = '#10847E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'pharmeasy'
UPDATE S SET color_code = '#0B5ED7' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'philips'
UPDATE S SET color_code = '#5F259F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'phonepe'
UPDATE S SET color_code = '#C209C1' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'picsart'
UPDATE S SET color_code = '#242021' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'pizzahut'
UPDATE S SET color_code = '#0065FF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'policybazaar'
UPDATE S SET color_code = '#2D3F80' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'policyx'
UPDATE S SET color_code = '#E90A29' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'portronics'
UPDATE S SET color_code = '#181818' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'puma'
UPDATE S SET color_code = '#9ACE41' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'puresense'
UPDATE S SET color_code = '#F9D3E8' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'purplle'
UPDATE S SET color_code = '#3872E7' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'qeeq'
UPDATE S SET color_code = '#EC1C24' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'railyatri'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'rapido'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'raynatours'
UPDATE S SET color_code = '#FFC915' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'realme'
UPDATE S SET color_code = '#D84F57' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'redbus'
UPDATE S SET color_code = '#DD285D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'redcarpet'
UPDATE S SET color_code = '#E61D35' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'redchief'
UPDATE S SET color_code = '#D4161E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'redwolf'
UPDATE S SET color_code = '#E41D1B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'reebok'
UPDATE S SET color_code = '#E42529' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'reliance'
UPDATE S SET color_code = '#1E7240' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'religare'
UPDATE S SET color_code = '#1879CA' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'rentalcars'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'rentickle'
UPDATE S SET color_code = '#6D6D6D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'rentomojo'
UPDATE S SET color_code = '#00B4F6' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'resellerclub'
UPDATE S SET color_code = '#FF3870' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'rosegal'
UPDATE S SET color_code = '#760000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'rummycircle'
UPDATE S SET color_code = '#C51012' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'rummyculture'
UPDATE S SET color_code = '#601613' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'rummypassion'
UPDATE S SET color_code = '#E01F26' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'saffola'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'samsung'
UPDATE S SET color_code = '#3F295A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'sanfe'
UPDATE S SET color_code = '#F5F4F8' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'saregamacarvaan'
UPDATE S SET color_code = '#BA2027' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'sbuys'
UPDATE S SET color_code = '#383184' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'scocre'
UPDATE S SET color_code = '#24994F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'seniority'
UPDATE S SET color_code = '#FF7724' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'seobuddy'
UPDATE S SET color_code = '#F15931' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'sharekhan'
UPDATE S SET color_code = '#0099AA' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'shopclues'
UPDATE S SET color_code = '#EE4D2D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'shopee'
UPDATE S SET color_code = '#FF566A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'shyaway'
UPDATE S SET color_code = '#0B5EA0' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'simplivlearning'
UPDATE S SET color_code = '#01EC8D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'skillzcafe'
UPDATE S SET color_code = '#0770E3' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'skyscanner'
UPDATE S SET color_code = '#323232' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'smartmedicalbuyer'
UPDATE S SET color_code = '#E40046' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'snapdeal'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'soch'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'socksoho'
UPDATE S SET color_code = '#C7B488' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'soulflower'
UPDATE S SET color_code = '#CD7C4D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'soultree'
UPDATE S SET color_code = '#020202' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'soxytoes'
UPDATE S SET color_code = '#ED1B24' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'sparindia'
UPDATE S SET color_code = '#21153B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'spartanpoker'
UPDATE S SET color_code = '#C30B12' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'spicejet'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ssense'
UPDATE S SET color_code = '#525355' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'standardchartered'
UPDATE S SET color_code = '#283045' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'starquick'
UPDATE S SET color_code = '#B7171D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'starstell'
UPDATE S SET color_code = '#1B2C56' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'stepthehindu'
UPDATE S SET color_code = '#0F0F0F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'stockx'
UPDATE S SET color_code = '#374151' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'streetstylestore'
UPDATE S SET color_code = '#925470' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'styched'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'sugarcosmetics'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'superdry'
UPDATE S SET color_code = '#44CCFF' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'supersmelly'
UPDATE S SET color_code = '#222E3A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'surfshark'
UPDATE S SET color_code = '#FC8019' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'swiggy'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'swisse'
UPDATE S SET color_code = '#7A1315' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tactheayurvedaco'
UPDATE S SET color_code = '#141414' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tanntrim'
UPDATE S SET color_code = '#4BAF4F' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'taskbucks'
UPDATE S SET color_code = '#212121' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tatacliq'
UPDATE S SET color_code = '#1E70B8' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tatamutual'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tatasoulfull'
UPDATE S SET color_code = '#0EABAC' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'teatrunk'
UPDATE S SET color_code = '#2B2B58' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tenorshare'
UPDATE S SET color_code = '#0AD0F4' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'testbook'
UPDATE S SET color_code = '#052962' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'theguardian'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'theluxurycloset'
UPDATE S SET color_code = '#584543' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'themancompany'
UPDATE S SET color_code = '#2E71BB' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'themomsco'
UPDATE S SET color_code = '#FFE503' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'thephylife'
UPDATE S SET color_code = '#121212' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'timesprime'
UPDATE S SET color_code = '#003399' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'toluna'
UPDATE S SET color_code = '#FF371C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tomtop'
UPDATE S SET color_code = '#060606' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'toppersnote'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'toppr'
UPDATE S SET color_code = '#2767A8' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'toprankers'
UPDATE S SET color_code = '#162037' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tradesmart'
UPDATE S SET color_code = '#FF534A' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'trellshop'
UPDATE S SET color_code = '#1E49F1' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'trip'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'truebasics'
UPDATE S SET color_code = '#ED1B22' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ttbazaar'
UPDATE S SET color_code = '#231F20' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'tutorialspoint'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'uber'
UPDATE S SET color_code = '#0B0B0B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'udacity'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'udemy'
UPDATE S SET color_code = '#2E2A2B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'udyantea'
UPDATE S SET color_code = '#2D81F7' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'unacademy'
UPDATE S SET color_code = '#EE2C3C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'upgrad'
UPDATE S SET color_code = '#5A298B' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'upstox'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'urbanclap'
UPDATE S SET color_code = '#010202' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'urbanstar'
UPDATE S SET color_code = '#187DBB' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'ustraa'
UPDATE S SET color_code = '#095540' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vahdamteas'
UPDATE S SET color_code = '#110C0E' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'veromoda'
UPDATE S SET color_code = '#2E3192' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'viacom'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vidyakul'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vijaysales'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vistaprint'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vitabiotics'
UPDATE S SET color_code = '#F36F21' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vlcc'
UPDATE S SET color_code = '#ED1B23' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vmart'
UPDATE S SET color_code = '#E60000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vodafone'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vogo'
UPDATE S SET color_code = '#12699C' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'vooki'
UPDATE S SET color_code = '#020202' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'voonik'
UPDATE S SET color_code = '#0D0620' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'voot'
UPDATE S SET color_code = '#E48F76' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'voylla'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'wakefit'
UPDATE S SET color_code = '#BF1616' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'wforwoman'
UPDATE S SET color_code = '#444444' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'whatwears'
UPDATE S SET color_code = '#00B4CD' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'whitehatjr'
UPDATE S SET color_code = '#4D5257' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'wildcraft'
UPDATE S SET color_code = '#2C6431' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'woodland'
UPDATE S SET color_code = '#010101' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'wow'
UPDATE S SET color_code = '#050505' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'xyxxcrew'
UPDATE S SET color_code = '#EA2330' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'yatra'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'yoins'
UPDATE S SET color_code = '#333333' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'yoox'
UPDATE S SET color_code = '#252F41' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'yourspex'
UPDATE S SET color_code = '#2C2D2D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'zaful'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'zanducare'
UPDATE S SET color_code = '#010101' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'zebronics'
UPDATE S SET color_code = '#020303' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'zee5'
UPDATE S SET color_code = '#FE7A67' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'zivame'
UPDATE S SET color_code = '#292728' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'zodiaconline1'
UPDATE S SET color_code = '#000000' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'zoomcar'
UPDATE S SET color_code = '#0A181D' FROM tblstoremeta S WHERE ISNULL(color_code,'') = '' AND store_mdname = 'zostel'
GO


----IF NOT EXISTS ( SELECT 1 FROM dbo.tblcountry WHERE country_code = 'IND')
----BEGIN
----	INSERT INTO dbo.tblcountry (country_code, country_name, active_flag, createddatetime, createddatetimeutc)
----	SELECT 'IND','India',1,GETDATE(),GETDATE() UNION ALL
----	SELECT 'USA','United States',1,GETDATE(),GETDATE()
----END
----GO


IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'MOBRCH' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT 'EF730644-DDAF-408F-AF9F-1DEA9296A43D', 'MOBRCH','1207167326020086789','Dear Customer, You earned {#var#} Cashback on your mobile recharge, Thank you for using CazhOn',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

UPDATE LKP SET lkuplist_name = 'No Cashback' FROM dbo.tbllkuplist LKP WHERE LKP.lkuplist_name = 'No Cash Back'
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'MOBPND' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT '26768D7B-D87A-4BE5-B671-9ECB74E0B626', 'MOBPND','1207167644445505011','Dear Customer, Your mobile recharge request for the number {#var#}  is in progress, you will get a message once the recharge is successful. Thank you, CazhOn Team',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'PNDWDL' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT 'D39D6E13-C5BA-487E-805D-1A2BA6B424EB', 'PNDWDL','1207167644451576379','Dear Customer, Your cash withdrawal {#var#} is in progress, you will get a message once it is processed. Thank you, CazhOn Team',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'MOBSUC' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT '64F1D206-26E9-46B3-AA07-CB345576B98D', 'MOBSUC','1207167644439581346','Dear Customer, Your earned CazhOn Cashback {#var#} for the mobile recharge {#var#}. Thank you, CazhOn Team',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'APDREF' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT '08E07E4C-0395-4DBD-AB7B-655E43BE4AA9', 'APDREF','1207167644430793573','Dear Customer, Your earned CazhOn referral Cashback {#var#} for your referral {#var#}. Thank you, CazhOn Team',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'APDWDL' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT '4AAC031D-62FC-41BB-A99E-4D0A102F88E1', 'APDWDL','1207167644456116087','Dear Customer, Your cash withdrawal {#var#} has been processed, Thank you, CazhOn Team',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'WELCOM' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT 'E43B5F2C-79CA-4BFC-9D4E-3879335F8477', 'WELCOM','1207167644388538190','Dear Customer, Welcome to CazhOn! Everyone loves to shop and save. We make it fun, easier & better. Shop, Save & Earn with CazhOn. Thank you, CazhOn Team',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'SUBSCR' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT 'D16317BE-497E-4A73-B201-AE033A231E65', 'SUBSCR','1207167644392746986','Dear Customer, Thank you for subscribing to CazhOn Newsletter. We keep you posted on great shopping deals and offers with extra savings for you. Thank you, CazhOn Team',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'APDCAS' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT 'B3C99D5E-2EEC-4863-AF44-95FC5A7886E1', 'APDCAS','1207167644412213274','Dear Customer, Your CazhOn Cashback {#var#} has been approved for your shopping at {#var#} on {#var#}, Thank you for using CazhOn',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'APDRWD' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT '9367C0AC-1BED-4F6E-A791-51C74C4B2B09', 'APDRWD','1207167644417381719','Dear Customer, Your CazhOn Rewards {#var#} has been approved for your shopping at {#var#} on {#var#}, Thank you for using CazhOn',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'PNDREF' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT 'B0F905CE-FA24-499F-A6F3-FF335D220F70', 'PNDREF','1207167644426054444','Dear Customer, Your referral {#var#} has joined CazhOn! You will get CazhOn cashback after your referral''s first purchase. Thank you for using CazhOn',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'RCGREM' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT '1E0279DE-C6EB-4922-9DE1-2C04EE784B8E', 'RCGREM','1207167644467329061','Dear Customer, This is a friendly reminder that for your next upcoming mobile recharge {#var#}, use CazhOn to recharge and get extra cashback. Thank you, CazhOn Team',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'PNDCAS' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT '1E0279DE-C6EB-4922-9DE1-2C04EE784B8E', 'PNDCAS','1207167644400411504','Dear Customer, You earned {#var#} CazhOn Cashback for your shopping at {#var#} on {#var#}, Thank you for using CazhOn',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblsmstemplate WHERE smstoken = 'PNDRWD' )
BEGIN
	INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
	SELECT '0DC71341-F5E5-4010-8C11-7075A8A51230', 'PNDRWD','1207167644407175373','Dear Customer, You earned {#var#} CazhOn Rewards for your shopping at {#var#} on {#var#}, Thank you for using CazhOn',1,'ADMIN',GETDATE(),GETUTCDATE()
END
GO

---

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@rewardtypes_couponcode' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'ebe01838-506d-487a-a9ee-0f46c5d5db55','c9e6a3ad-ee11-4a0a-bb87-7fdd245c2a31','Coupon Code','@rewardtypes_couponcode',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblbonusrewards WHERE bonusrewards_guid = '24869FAC-BE61-4F17-AEF8-318EFADA50DF' and active_flag = 1)
BEGIN
	INSERT INTO dbo.tblbonusrewards
	(
		 bonusrewards_guid
		,rewardtype_lkupmdid
		,bonusrewards_name
		,bonusrewards_desc
		,bonus_amt
		,start_date
		,end_date
		,redeemtype_lkupmdid
		,active_flag
		,created_by
		,createddatetime
		,createddatetimeutc
	)
	SELECT 
		'24869FAC-BE61-4F17-AEF8-318EFADA50DF' as bonusrewards_guid
		,'ebe01838-506d-487a-a9ee-0f46c5d5db55' as rewardtype_lkupmdid
		,'Coupon Code - 50'
		,'Coupon Code Rs.50/-'
		,50 as bonus_amt
		,'20230417' as start_date
		,'99991231' as end_date
		,'a392cb2b-6c79-47fe-ae01-934fc51b7dfc' as redeemtype_lkupmdid
		,1 AS active_flag
		,'ADMIN' AS created_by
		,GETDATE() AS createddatetime
		,GETUTCDATE() AS createddatetimeutc
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@runfrequency_dailyonce' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '67c8a9fd-7e5e-4713-a06d-228b31fef6b2','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Once','@runfrequency_dailyonce',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.vw_tbljobprocesshdr WHERE process_name = 'Mobile Recharge - Friendly Reminder')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'Mobile Recharge - Friendly Reminder','67c8a9fd-7e5e-4713-a06d-228b31fef6b2','This process insert records into "dbo.tblsmssent" for mobile recharge friendly reminder for the users whose mobile recharge validity expires in next 7 days',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_mobile_recharge_reminder_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 8,'STORED PROC','dbo.sp_update_mobile_recharge_reminder_job',1,1,GETDATE(),GETUTCDATE()
END
GO

--EXEC dbo.sp_save_cashbackstatus 'Approved','Approved', 'AdmitAd'
--GO

--/* update terms_and_conditision in dbo.tblstoremeta */
--EXEC dbo.sp_save_store_reward_terms
--		@store_mdname = 'flipkart'
--		,@terms_and_conditions = '* Reward is applicable for every successful purchase made on CazhOn </br></br>
--			* Switching to other reward sites can interrupt the reward process </br></br>
--			* Earned reward will be credited to your account within 48 hrs </br></br>
--			* No Reward for cancelled or return orders</br></br>'
--GO

--EXEC dbo.sp_save_store_reward_terms
--		@store_mdname = 'amazonindia'
--		,@terms_and_conditions = '* Reward is applicable for every successful purchase made on CazhOn </br></br>
--				* Switching to other reward sites can interrupt the reward process </br></br>
--				* Earned reward will be credited to your account within 48 hrs </br></br>
--				* No Reward for cancelled or return orders</br></br>
--				* No Reward for Amazon Prime Users'
--GO

--EXEC dbo.sp_save_store_reward_terms
--		@store_mdname = 'dominos'
--		,@terms_and_conditions = '* Cashback is applicable for every successful purchase made on CazhOn </br></br>
--				* Switching to other cashback sites can interrupt the cashback process </br></br>
--				* Earned cashback will be credited to your account within 48 hrs </br></br>
--				* No cashback for cancelled or return orders</br></br>
--				* Cashback is not applicable on shopping through mobile app'
--GO

--EXEC dbo.sp_save_store_reward_terms
--		@store_mdname = 'pizzahut'
--		,@terms_and_conditions = '* Cashback is applicable for every successful purchase made on CazhOn </br></br>
--				* Switching to other cashback sites can interrupt the cashback process </br></br>
--				* Earned cashback will be credited to your account within 48 hrs </br></br>
--				* No cashback for cancelled or return orders</br></br>
--				* Cashback is not applicable on shopping through mobile app'
--GO

--EXEC dbo.sp_save_store_reward_terms
--		@store_mdname = 'swiggy'
--		,@terms_and_conditions = '* Cashback is applicable for every successful purchase made on CazhOn </br></br>
--				* Switching to other cashback sites can interrupt the cashback process </br></br>
--				* Earned cashback will be credited to your account within 48 hrs </br></br>
--				* No cashback for cancelled or return orders</br></br>
--				* Cashback is not applicable on shopping through mobile app'
--GO

--EXEC dbo.sp_save_store_reward_terms
--		@store_mdname = 'ajio'
--		,@terms_and_conditions = '* Cashback is applicable for every successful purchase made on CazhOn </br></br>
--				* Switching to other cashback sites can interrupt the cashback process </br></br>
--				* Earned cashback will be credited to your account within 48 hrs </br></br>
--				* No cashback for cancelled or return orders</br></br>
--				* Cashback is not applicable on shopping through mobile app'
--GO

--EXEC dbo.sp_save_store_reward_terms
--		@store_mdname = 'myntra'
--		,@terms_and_conditions = '* Cashback is applicable for every successful purchase made on CazhOn </br></br>
--				* Switching to other cashback sites can interrupt the cashback process </br></br>
--				* Earned cashback will be credited to your account within 48 hrs </br></br>
--				* No cashback for cancelled or return orders</br></br>
--				* Cashback is not applicable on shopping through mobile app'
--GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'Mobile Recharge - Plan Refresh')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'Mobile Recharge - Plan Refresh','67c8a9fd-7e5e-4713-a06d-228b31fef6b2','This process updates "dbo.tblrechargeplandetail" table based on data from API',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_recharge_plan_detail_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 9,'STORED PROC','dbo.sp_update_recharge_plan_detail_job',1,1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@rewardtypes_referralwelcomebonus' )
BEGIN
	INSERT INTO dbo.tbllkuplist	( lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, comments, active_flag, createddatetime, createddatetimeutc )
	SELECT 'd317899a-d41a-45bc-8be1-fc8d7cdf028b', 'c9e6a3ad-ee11-4a0a-bb87-7fdd245c2a31', 'Referral Welcome Bonus','@rewardtypes_referralwelcomebonus','This is awarded as Welcome Bonus for Referral User',1,GETDATE(), GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblbonusrewards WHERE bonusrewards_name = 'Referral Welcome Bonus' and active_flag = 1 ) 
BEGIN
	INSERT INTO dbo.tblbonusrewards  
	( bonusrewards_guid, rewardtype_lkupmdid, bonusrewards_name, bonusrewards_desc, bonus_amt, start_date, end_date, redeemtype_lkupmdid, active_flag, created_by, createddatetime, createddatetimeutc )
	SELECT 
		'83EBC8F0-9F7F-42B2-842B-98F86550A57D', 'd317899a-d41a-45bc-8be1-fc8d7cdf028b','Referral Welcome Bonus','Referral Welcome Bonus',25,'20230924','2100-12-31'
		,'a392cb2b-6c79-47fe-ae01-934fc51b7dfc',1,'ADMIN',GETDATE(), GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@missingcashbackstatus_cancelled' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'f5185f30-96fd-4c22-8d9e-cd6759b231a8','ee839d14-a6ad-4d57-a472-d3510edd28e2','Cancelled','@missingcashbackstatus_cancelled',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@shoppingtripstatus_cancelled' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '20ec3463-b105-4c32-9b77-d51aff500db9','6fae7d92-b787-4f70-982d-bdc9a43528c7','Cancelled','@shoppingtripstatus_cancelled',1,getdate(),getutcdate()
END
GO


--dth recharge operator
IF NOT EXISTS ( SELECT 1 FROM dbo.tbldthoperator WHERE operator_guid = '02C84839-525B-41B0-9409-10ACBDF2BC08')
BEGIN
	INSERT INTO dbo.tbldthoperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT '02C84839-525B-41B0-9409-10ACBDF2BC08','Big Tv DTH','BT',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/dth_operators/','bigtvdth.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbldthoperator WHERE operator_guid = '182DEE53-C6BE-4A02-8A06-2DF82D4249F9')
BEGIN
	INSERT INTO dbo.tbldthoperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT '182DEE53-C6BE-4A02-8A06-2DF82D4249F9','Tata Sky DTH','TS',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/dth_operators/','tataskydth.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbldthoperator WHERE operator_guid = '6907223E-7789-4A6F-A586-950032C5475C')
BEGIN
	INSERT INTO dbo.tbldthoperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT '6907223E-7789-4A6F-A586-950032C5475C','Dish Tv DTH','DT',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/dth_operators/','dishtvdth.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbldthoperator WHERE operator_guid = '6B2662C8-E246-4C39-B933-DC32EFBD565A')
BEGIN
	INSERT INTO dbo.tbldthoperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT '6B2662C8-E246-4C39-B933-DC32EFBD565A','Sun Tv DTH','ST',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/dth_operators/','suntvdth.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbldthoperator WHERE operator_guid = 'B5EC784C-ABB5-4509-A043-0523FE3EE709')
BEGIN
	INSERT INTO dbo.tbldthoperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT 'B5EC784C-ABB5-4509-A043-0523FE3EE709','Airtel DTH','AD',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/dth_operators/','airteldth.png'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbldthoperator WHERE operator_guid = 'D7240BFA-12F4-498E-9B11-0AC6CB300BD8')
BEGIN
	INSERT INTO dbo.tbldthoperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT 'D7240BFA-12F4-498E-9B11-0AC6CB300BD8','Videocon DTH','VD',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/dth_operators/','videocondth.png'
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'DTH Recharge - Cashback')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'DTH Recharge - Cashback','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tblusertransaction & dbo.tbluser" tables based on the success DTH recharge',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_dth_recharge_transaction_cashback_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 10,'STORED PROC','dbo.sp_update_dth_recharge_transaction_cashback_job',1,1,GETDATE(),GETUTCDATE()
END
GO

--11/27/2023
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@rechargetxnstatus_initiated' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT '19066956-277a-452f-9107-449f8bcc400d','a6a12073-521c-4324-953a-9e75a7c1d2e4','Initiated','@rechargetxnstatus_initiated',1,getdate(),getutcdate(),6
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_dthrecharge' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '60a2466c-a7f6-4b93-8907-41e62dec024a','44d0e318-7a50-43df-95f9-32932a63ddd1','DTH Recharge','@transactiontype_dthrecharge',1,getdate(),getutcdate()
END
GO

--12/01/2023
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_cazhonrefund' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'c43f6f97-4c39-4c26-99b5-5a716982ae4e','44d0e318-7a50-43df-95f9-32932a63ddd1','CazhOn Refund','@transactiontype_cazhonrefund',1,getdate(),getutcdate()
END
GO

--12/02/2023
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_upipayment' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '9cecb76f-1217-47a7-9b26-95cbaf3e810e','44d0e318-7a50-43df-95f9-32932a63ddd1','UPI Payment','@transactiontype_upipayment',1,getdate(),getutcdate()
END
GO

----------------

--12/05/2023

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@transactionstatus' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT 'f4e7fa70-1bf9-420c-a8e2-1d9c327b2e9a','@transactionstatus','Transaction Status','@transactionstatus',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactionstatus_initiated' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '26dd91c7-403d-41a2-ba7d-cea382f68fb7','f4e7fa70-1bf9-420c-a8e2-1d9c327b2e9a','Initiated','@transactionstatus_initiated',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactionstatus_success' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'a4791e59-c49a-4d0e-bdf1-2877089b55eb','f4e7fa70-1bf9-420c-a8e2-1d9c327b2e9a','Success','@transactionstatus_success',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactionstatus_failed' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'a0cdcaf8-72b7-4dc2-97de-09e3d17005dd','f4e7fa70-1bf9-420c-a8e2-1d9c327b2e9a','Failed','@transactionstatus_failed',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactionstatus_refunded' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'ecf7f8a2-d491-4453-911d-d6525ece5eba','f4e7fa70-1bf9-420c-a8e2-1d9c327b2e9a','Refunded','@transactionstatus_refunded',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactionstatus_inprocess' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '1de8bd37-ceef-4846-a979-3e29ea2ac940','f4e7fa70-1bf9-420c-a8e2-1d9c327b2e9a','In Process','@transactionstatus_inprocess',1,getdate(),getutcdate()
END
GO

--------------

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_addmoney' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '7dd02e41-a42a-4272-8836-750691ffb573','44d0e318-7a50-43df-95f9-32932a63ddd1','Add Money','@transactiontype_addmoney',1,getdate(),getutcdate()
END
GO

--------


IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@mobileoperatorvendor' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '33ed10c0-dc1c-467c-88dc-8a52560d11ed','@mobileoperatorvendor','Mobile Operator Vendor','@mobileoperatorvendor',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@mobileoperatorvendor_rechargedaddy' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '573f7bd0-2ca3-4d13-b09e-9307c582db26','33ed10c0-dc1c-467c-88dc-8a52560d11ed','Recharge Daddy','@mobileoperatorvendor_rechargedaddy',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@mobileoperatorvendor_cyrus' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '81290e47-0e5f-4a82-bdb8-fec6a35477a8','33ed10c0-dc1c-467c-88dc-8a52560d11ed','Cyrus','@mobileoperatorvendor_cyrus',1,getdate(),getutcdate()
END
GO

--------

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'Airtel' and operatorvendor_lkupmdid = '81290e47-0e5f-4a82-bdb8-fec6a35477a8')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name, operatorvendor_lkupmdid)
	SELECT '2E04D447-8240-4ED0-8070-0D6303E9CEF8','Airtel','AT',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','airtel.png', '81290e47-0e5f-4a82-bdb8-fec6a35477a8'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'VodafoneIdea' and operatorvendor_lkupmdid = '81290e47-0e5f-4a82-bdb8-fec6a35477a8')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name, operatorvendor_lkupmdid)
	SELECT '5B2E0673-2896-460C-9E48-03E56D9C5B8D','VodafoneIdea','VF',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','vodafone.png', '81290e47-0e5f-4a82-bdb8-fec6a35477a8'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'Airtel Express' and operatorvendor_lkupmdid = '81290e47-0e5f-4a82-bdb8-fec6a35477a8')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name, operatorvendor_lkupmdid)
	SELECT 'CB4B7795-07F4-4176-A71C-FD116A3644A8','Airtel Express','ATX',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','airtel.png', '81290e47-0e5f-4a82-bdb8-fec6a35477a8'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'Reliance Jio' and operatorvendor_lkupmdid = '81290e47-0e5f-4a82-bdb8-fec6a35477a8')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name, operatorvendor_lkupmdid)
	SELECT 'F9BC0505-4959-40AB-93BF-12AB49789942','Reliance Jio','JIO',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','jio.png', '81290e47-0e5f-4a82-bdb8-fec6a35477a8'
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbloperator WHERE operator_displayname = 'JIO Express' and operatorvendor_lkupmdid = '81290e47-0e5f-4a82-bdb8-fec6a35477a8')
BEGIN
	INSERT INTO dbo.tbloperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name, operatorvendor_lkupmdid)
	SELECT 'DA86F621-8B7B-490C-A9BA-62FFEA9894D8','JIO Express','JIOX',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/mobile_operators/','jio.png', '81290e47-0e5f-4a82-bdb8-fec6a35477a8'
END
GO

--SELECT * FROM tbllkuplist WHERE lkuplist_code LIKE '@mobileoperatorvendor%'

-----

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@rechargetxnstatus_failure' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT '5b0f1469-ad12-4f6c-89c5-d96d4eb782d1','a6a12073-521c-4324-953a-9e75a7c1d2e4','Failure','@rechargetxnstatus_failure',1,getdate(),getutcdate(),-1
END
GO

--IF NOT EXISTS  ( SELECT 1 FROM dbo.tbloperatormargin WHERE operatormargin_guid = 'F91FAD71-9C9F-4BB9-A9A5-DAF0011907DF' 
--			AND operator_guid = 'A812BFD3-5DE3-41A1-956A-169A5489949A' AND operatortype_guid = '6F84479C-59C5-4294-B98D-7E674F1B67F4')
--BEGIN
--	INSERT INTO dbo.tbloperatormargin ( operatormargin_guid, operator_guid, operatortype_guid, margin_commission_lkupmdid, value_from, value_to, margin_value, comments, activeflag, createddatetime, createddatetimeutc )
--	SELECT '2A8A9EE3-9CE8-4315-87EC-2233E468394C', 'F9BC0505-4959-40AB-93BF-12AB49789942', '6F84479C-59C5-4294-B98D-7E674F1B67F4', 'a36b1181-d423-4af3-9b17-5a361a510b61', 1, 100, 2.35, 'Below 101=2.35% Rest 3.1%', 1, GETDATE(), GETUTCDATE()
--END
--GO

---

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@dthoperatorvendor' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '8e761b83-36c4-497c-9624-a31ba5445c86','@dthoperatorvendor','DTH Operator Vendor','@dthoperatorvendor',1,dbo.udf_get_ist_date(), GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@dthoperatorvendor_rechargedaddy' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'a7bcdc67-7bdd-4dec-8e58-c0f514e662a9','8e761b83-36c4-497c-9624-a31ba5445c86','Recharge Daddy','@dthoperatorvendor_rechargedaddy',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@dthoperatorvendor_cyrus' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '498bafd7-868f-4761-9436-966277f4a636','8e761b83-36c4-497c-9624-a31ba5445c86','Cyrus','@dthoperatorvendor_cyrus',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

---

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'DTH Recharge - Plan Refresh')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'DTH Recharge - Plan Refresh','67c8a9fd-7e5e-4713-a06d-228b31fef6b2','This process updates "dbo.tbldthrechargeplandetail" table based on data from API',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_dth_recharge_plan_detail_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 11,'STORED PROC','dbo.sp_update_dth_recharge_plan_detail_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

UPDATE O SET O.operator_displayname = 'SUN DIRECT' FROM dbo.tbldthoperator O WHERE o.operator_displayname = 'Sun Direct'
UPDATE O SET O.operator_displayname = 'DISH TV' FROM dbo.tbldthoperator O WHERE o.operator_displayname = 'Dish Tv'
UPDATE O SET O.operator_displayname = 'AIRTEL DTH' FROM dbo.tbldthoperator O WHERE o.operator_displayname = 'Airtel Digital TV'
UPDATE O SET O.operator_displayname = 'TATA SKY' FROM dbo.tbldthoperator O WHERE o.operator_displayname = 'Tata Play'
UPDATE O SET O.operator_displayname = 'VIDEOCON D2H' FROM dbo.tbldthoperator O WHERE o.operator_displayname = 'Videocon DTH'
GO

--UPDATE dbo.tblcircle SET is_mobile_recharge_applicable = 1
--GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblcircle WHERE circle_displayname = 'Chhatisgarh')
BEGIN
	INSERT INTO dbo.tblcircle (circle_guid, circle_displayname, circle_value, activeflag, createddatetime, createddatetimeutc, is_mobile_recharge_applicable, is_dth_recharge_applicable)
	SELECT '6978DCCA-5EA8-477D-90C7-94D9E61A5B5E','Chhatisgarh','CH',1,dbo.udf_get_ist_date(),GETUTCDATE(),0,1 UNION ALL
	SELECT '07876EB7-1968-469C-838F-A1FCF4CB22DF','Goa','GA',1,dbo.udf_get_ist_date(),GETUTCDATE(),0,1 UNION ALL
	SELECT '05B91D81-04F5-4401-A09D-DC9F37844D87','Meghalaya','ML',1,dbo.udf_get_ist_date(),GETUTCDATE(),0,1 UNION ALL
	SELECT 'F1A5877B-B29D-4E96-AEBD-052B1072CA4B','Mizzoram','MZ',1,dbo.udf_get_ist_date(),GETUTCDATE(),0,1 UNION ALL
	SELECT '7ABFD3BD-3377-4356-A63C-DD5016DAE555','Sikkim','SK',1,dbo.udf_get_ist_date(),GETUTCDATE(),0,1 UNION ALL
	SELECT 'CAE5C21F-5739-45B9-B39C-B5DEAB515343','Jharkhand','JH',1,dbo.udf_get_ist_date(),GETUTCDATE(),0,1 UNION ALL
	SELECT '5E55A386-C7CA-4E0D-9C44-ECE9B4B8D3E6','Nesa','NS',1,dbo.udf_get_ist_date(),GETUTCDATE(),0,1 UNION ALL
	SELECT '212D5A66-11F9-4A2C-925A-A8D578C9B79F','Tripura','TR',1,dbo.udf_get_ist_date(),GETUTCDATE(),0,1
END
GO

--UPDATE dbo.tblcircle SET is_dth_recharge_applicable = 1
--GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@dthoperatorvendor_cazhon' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '77f5bf70-2bf3-4311-b022-3ce16811478a','8e761b83-36c4-497c-9624-a31ba5445c86','CazhOn','@dthoperatorvendor_cazhon',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

/*
UPDATe tbldthoperator SET operator_displayname = UPPER(operator_displayname) WHERE operator_displayname = 'Big Tv DTH'
GO

UPDATE tbldthoperator SET operator_value = 'BTD' WHERE operator_value = 'BT'
GO

UPDATE tbldthoperator SET operator_value = 'SDD' WHERE operator_value = 'SD'
GO

UPDATE tbldthoperator SET operator_displayname = 'DISH TV DTH' WHERE operator_displayname = 'DISH TV'
GO

UPDATE tbldthoperator SET operator_displayname = 'SUN DIRECT DTH' WHERE operator_displayname = 'SUN DIRECT'
GO

UPDATE tbldthoperator SET operator_displayname = 'TATA SKY DTH' WHERE operator_displayname = 'TATA SKY'
GO

UPDATE tbldthoperator SET operator_displayname = 'VIDEOCON DTH' WHERE operator_displayname = 'VIDEOCON D2H'
GO
*/

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkup WHERE lkup_column = 'DTH Operator' )
BEGIN
	INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value1, createddatetime, createddatetimeutc )

	SELECT 'DTH Operator', 'AIRTEL DTH','AIRTEL DTH', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'AIRTEL DTH','ATD', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'AIRTEL DTH','AD', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'DTH Operator', 'BIG TV DTH','BIG TV DTH', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'BIG TV DTH','BTD', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'BIG TV DTH','BT', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'DTH Operator', 'DISH TV DTH','DISH TV DTH', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'DISH TV DTH','DISH TV', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'DISH TV DTH','DTD', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'DISH TV DTH','DT', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'DTH Operator', 'SUN DIRECT DTH','SUN DIRECT DTH', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'SUN DIRECT DTH','SUN TV DTH', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'SUN DIRECT DTH','SUN DIRECT', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'SUN DIRECT DTH','SDD', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'SUN DIRECT DTH','SD', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'SUN DIRECT DTH','ST', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'DTH Operator', 'TATA SKY DTH','TATA SKY DTH', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'TATA SKY DTH','TATA SKY', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'TATA SKY DTH','TSD', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'TATA SKY DTH','TS', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'DTH Operator', 'VIDEOCON DTH','VIDEOCON DTH', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'VIDEOCON DTH','VIDEOCON D2H', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'VIDEOCON DTH','VDD', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'VIDEOCON DTH','VD', dbo.udf_get_ist_date(), GETUTCDATE()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@runfrequency_dailyevery5mins' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '2c789182-86d1-4236-9f2f-9a62e337abfe','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Every 5 Mins','@runfrequency_dailyevery5mins',1,getdate(),getutcdate() union all
	SELECT '377227a1-3dca-4b4e-9384-3c5108e783bd','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Every 10 Mins','@runfrequency_dailyevery10mins',1,getdate(),getutcdate() union all
	SELECT 'a751df41-2940-491c-a6e9-c36c74d886ca','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Every 15 Mins','@runfrequency_dailyevery15mins',1,getdate(),getutcdate() union all
	SELECT 'b40662a1-dc31-49b6-a864-764b6c5ec582','2c93ae4a-e766-4e3b-aa44-95cb2026676b','Daily Every 30 Mins','@runfrequency_dailyevery30mins',1,getdate(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@dthoperatorvendor_ezytm' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '64161ed9-de8e-404c-a08b-328f6bdb43c0','8e761b83-36c4-497c-9624-a31ba5445c86','EzyTM','@dthoperatorvendor_ezytm',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@rechargetxnstatus_cancelled' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT '5a116593-c27b-438b-ba6a-6f1e9101c7f7','a6a12073-521c-4324-953a-9e75a7c1d2e4','Cancelled','@rechargetxnstatus_cancelled',1,getdate(),getutcdate(),-1
END
GO

UPDATE l SET l.lkup_value1 = '7' FROM dbo.tbllkup l WHERE lkup_value2 = '@dthoperatorvendor_ezytm' AND lkup_name = 'AIRTEL DTH' AND lkup_value1 <> '7'
GO

UPDATE l SET l.lkup_value1 = '9' FROM dbo.tbllkup l WHERE lkup_value2 = '@dthoperatorvendor_ezytm' AND lkup_name = 'DISH TV DTH' AND lkup_value1 <> '9'
GO

UPDATE l SET l.lkup_value1 = '11' FROM dbo.tbllkup l WHERE lkup_value2 = '@dthoperatorvendor_ezytm' AND lkup_name = 'SUN DIRECT DTH' AND lkup_value1 <> '11'
GO

UPDATE l SET l.lkup_value1 = '12' FROM dbo.tbllkup l WHERE lkup_value2 = '@dthoperatorvendor_ezytm' AND lkup_name = 'TATA SKY DTH' AND lkup_value1 <> '12'
GO

UPDATE l SET l.lkup_value1 = '20' FROM dbo.tbllkup l WHERE lkup_value2 = '@dthoperatorvendor_ezytm' AND lkup_name = 'VIDEOCON DTH' AND lkup_value1 <> '20'
GO


IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkup WHERE lkup_column = 'DTH Operator' AND lkup_name = 'AIRTEL DTH' AND lkup_value1 = 'Airtel TV' )
BEGIN
	INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value1, createddatetime, createddatetimeutc )

	SELECT 'DTH Operator', 'AIRTEL DTH','Airtel TV', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DTH Operator', 'TATA SKY DTH','Tata Play DTH', dbo.udf_get_ist_date(), GETUTCDATE()
END
GO

--DTH Recharge - Initi to Cancelled
IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'DTH Recharge - Initiated Txn to Cancelled')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'DTH Recharge - Initiated Txn to Cancelled','67c8a9fd-7e5e-4713-a06d-228b31fef6b2','This process updates "dbo.tbldthrechargetransaction" table to update initiated txn to cancelled which are older than 48 hrs',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_initiated_to_cancelled_dth_recharge_transaction_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 12,'STORED PROC','dbo.sp_update_initiated_to_cancelled_dth_recharge_transaction_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

---------------------------------------------------------------------------------------------------------

--FASTag

/*
	SELECT * FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code LIKE '%operatorvendor%' ORDER BY createddatetime

	SELECT * FROM tbllkuplist WHERE lkupgroupcode_mdid = '5468e855-37de-4959-aa5d-f0c87b803d00' ORDER BY createddatetime

*/

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_fastagrecharge' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'd50bd2da-5681-4c76-8107-610bb58ca6a2','44d0e318-7a50-43df-95f9-32932a63ddd1','FASTag Recharge','@transactiontype_fastagrecharge',1,getdate(),getutcdate()
END
GO

-----

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@fastagoperatorvendor' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '5468e855-37de-4959-aa5d-f0c87b803d00','@fastagoperatorvendor','FASTag Operator Vendor','@fastagoperatorvendor',1,dbo.udf_get_ist_date(), GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@fastagoperatorvendor_cazhon' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'b3dacf5e-6a55-4c67-bb67-2d018127e26f','5468e855-37de-4959-aa5d-f0c87b803d00','CazhOn','@fastagoperatorvendor_cazhon',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

-----

IF NOT EXISTS ( SELECT 1 FROM dbo.tblfastagoperator WHERE operator_guid = 'B187BAA5-57F0-40CF-B82B-5A8CEFD1B04D')
BEGIN
	INSERT INTO dbo.tblfastagoperator(operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT 'B187BAA5-57F0-40CF-B82B-5A8CEFD1B04D','Dummy','BT',1,GETDATE(),GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','dummy.png'
END
GO

---------------------------------------------------------------------------------------------------------

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'FAStag Recharge - Cashback')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'FAStag Recharge - Cashback','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tblusertransaction & dbo.tbluser" tables based on the success FAStag recharge',1,dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_fastag_recharge_transaction_cashback_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 13,'STORED PROC','dbo.sp_update_fastag_recharge_transaction_cashback_job',1,1,dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

---------------------------------------------------------------------------------------------------------

IF NOT EXISTS (SELECT 1 FROM dbo.tblpushnotificationtemplate WHERE template_token = 'SHPPND' )
BEGIN
	INSERT INTO dbo.tblpushnotificationtemplate  ( template_token, template_desc, active_Flag, created_by, createddatetime, createddatetimeutc )
	SELECT 'SHPPND', 'You earned #amount# CazhOn rewards for your shopping at #storeinbold# on #date#', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'SHPAPD', 'Your CazhOn rewards #amount# has been approved for your shopping at #storeinbold# on #date#', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'SHPCNC', 'Your CazhOn rewards #amount# has been cancelled for your shopping at #storeinbold# on #date#', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'REFPND', 'Your referral mobile number #mobilenumber# has joined CazhOn! You will get CazhOn rewards after your referral''s first purchase', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'REFAPD', 'You earned CazhOn referral rewards of #amount# for referring the customer with the mobile number #mobilenumber#', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'MOBSUC', 'You earned CazhOn rewards #amount# for the mobile recharge #mobilenumber#', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'MOBPND', 'Your mobile recharge request for the mobile number #mobilenumber# is in progress, you will receive a message once the recharge is successful', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'MOBCSH', 'Your mobile recharge request for the mobile number #mobilenumber# has been successful. You have earned CazhOn rewards of #amount# on your recharge', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'WDLPND', 'Your cash withdrawal #amount# is in progress, you will get a message once it is processed', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'WDLAPD', 'Your cash withdrawal #amount# has been processed', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'MOBREM', 'This is a friendly reminder that for your next upcoming mobile recharge #mobilenumber#, use CazhOn to recharge and get rewards', 1, 'ADMIN', dbo.udf_get_ist_date(), GETUTCDATE()
END
GO

-------

--fastag vendor
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@fastagoperatorvendor_cyrus' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '8084ec0b-adc8-4cf3-9422-70e761604df0','5468e855-37de-4959-aa5d-f0c87b803d00','Cyrus','@fastagoperatorvendor_cyrus',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@fastagoperatorvendor_ezytm' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'e81a9b03-e8f8-4a1c-b2d5-c235eaa46258','5468e855-37de-4959-aa5d-f0c87b803d00','EzyTM','@fastagoperatorvendor_ezytm',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

--fastag operator
IF NOT EXISTS ( SELECT 1 FROM dbo.tblfastagoperator WHERE operator_displayname = 'AU Bank Fastag')
BEGIN
	INSERT INTO dbo.tblfastagoperator (operator_guid, operator_displayname, operator_value, activeflag, createddatetime, createddatetimeutc, image_url, image_name)
	SELECT 'BD817AED-17FF-46D9-85D8-07FF725C3812','AU Bank Fastag','AUBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','aubankfastag.png' UNION ALL
	SELECT '42676F36-9872-4C50-92FA-C98C6444DE58','Axis Bank Fastag','AXBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','axisbankfastag.png' UNION ALL
	SELECT 'E3815F97-5C84-4852-B032-F08E507FAB45','Bandhan Bank Fastag','BABF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','bandhanbankfastag.png' UNION ALL
	SELECT 'BCD3EDF2-1517-41D7-9D58-95A7BE40C642','Bank of Baroda Fastag','BOBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','bankofbarodafastag.png' UNION ALL
	SELECT 'C3A12C97-583D-4A07-A9F4-FB3E2E79E10E','Bank of Maharashtra Fastag','BOMF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','bankofmaharashtrafastag.png' UNION ALL
	SELECT '71BE11B8-A6A4-4CF0-8363-8495CA64F262','Canara Bank Fastag','CABF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','canarabankfastag.png' UNION ALL
	SELECT '0AFA96AF-E104-4DCB-8F49-09BEA3B6C032','Equitas Fastag','EQF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','equitasfastag.png' UNION ALL
	SELECT '9FBE5647-3393-4BCD-B537-E7DCB65B17DA','Federal Bank Fastag','FEDF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','federalbankfastag.png' UNION ALL
	SELECT 'F1AC5C9E-26AA-46A0-A89F-F672A9D01D02','HDFC Bank Fastag','HDFBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','hdfcbankfastag.png' UNION ALL
	SELECT '5A96714F-1F0C-44A6-8BDE-3D2D6B5D37EF','ICICI Bank Fastag','ICIBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','icicibankfastag.png' UNION ALL
	SELECT '9915D276-2801-4890-A702-FB92597709DF','IDBI Bank Fastag','IDBBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','idbibankfastag.png' UNION ALL
	SELECT '16B5161A-E4DF-41CD-991A-B35798F24C82','IDFC First Bank Fastag','IDFBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','idfcfirstbankfastag.png' UNION ALL
	SELECT 'F363832A-E6F0-44F2-AA66-5AF16FE5550B','Indian Bank Fastag','INBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','indianbankfastag.png' UNION ALL
	SELECT '9520B8C3-81B2-46C1-923F-3DA707599618','Indian Highways Management Company','IHMCF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','indianhighwaysmanagementcompany.png' UNION ALL
	SELECT 'CB0C3120-AC02-4A2C-A0A4-E087B1290FC2','IndusInd Bank Fastag','INDBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','indusindbankfastag.png' UNION ALL
	SELECT '7BE67DF4-2DB8-4D32-9DB3-38CEA1E63F44','IOB Fastag','IOBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','iobfastag.png' UNION ALL
	SELECT '69E5776D-7AAD-4839-9140-BBCE4DFB7B6A','Jammu and Kashmir Bank Fastag','JKBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','jammuandkashmirbankfastag.png' UNION ALL
	SELECT '680627AB-1DA6-455F-9AB1-A45B96E2EE94','Karnataka Bank Fastag','KABF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','karnatakabankfastag.png' UNION ALL
	SELECT 'BA4DCB9E-0953-4966-B694-652A1E9E2A0F','Kotak Mahindra Bank Fastag','KMBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','kotakmahindrabankfastag.png' UNION ALL
	SELECT '8321E0FF-6C5F-4F33-B5C9-9781A226B14F','LivQuik Technology India Private Limited','LTIPL',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','livquiktechnologyindiaprivatelimited.png' UNION ALL
	SELECT '98477E02-C62B-4DBD-8E8A-5CC06FCAC528','Paytm Payments Bank Fastag','PPBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','paytmpaymentsbankfastag.png' UNION ALL
	SELECT 'BF77507D-2742-461E-9334-0947B48D3186','Saraswat Bank Fastag','SABF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','saraswatbankfastag.png' UNION ALL
	SELECT '24DDB765-ED58-48BA-96D6-2899E9EE8FAD','SBI Fastag','SBIF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','sbifastag.png' UNION ALL
	SELECT 'B6B779DA-E40A-413D-9135-EE4EBF6EE515','South Indian Bank Fastag','SIBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','southindianbankfastag.png' UNION ALL
	SELECT '34E4ECB8-4E6D-4F87-A327-080C89FC39CF','UCO Bank Fastag','UCOBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','ucobankfastag.png' UNION ALL
	SELECT 'EADDAC16-90C4-402A-BDC7-098DDA9D0233','Union Bank of India Fastag','UBIF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','unionbankofindiafastag.png' UNION ALL
	SELECT '559FC4C6-7F5B-4CEF-A1C6-4C29643C0639','Airtel Payments Bank NETC FASTag','APBF',1,dbo.udf_get_ist_date(), GETUTCDATE(),'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/fastag_operators/','airtelpaymentsbanknetcfastag.png'
END
GO


/*
DELETE FROM dbo.tbllkup WHERE lkup_column = 'FASTag Operator'

DECLARE @lkup_id INT
SELECT @lkup_id = MAX(lkup_id) FROM dbo.tbllkup

DBCC CHECKIDENT('tbllkup','RESEED',@lkup_id)

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkup WHERE lkup_column = 'FASTag Operator')
BEGIN
	INSERT INTO dbo.tbllkup ( lkup_column, lkup_name, lkup_value1, lkup_value2, lkup_value3, createddatetime, createddatetimeutc )
	SELECT 'FASTag Operator','AU Bank Fastag','AU Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Axis Bank Fastag','Axis Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Bandhan Bank Fastag','Bandhan Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Bank of Baroda Fastag','Bank of Baroda Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Bank of Maharashtra Fastag','Bank of Maharashtra Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Canara Bank Fastag','Canara Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Equitas Fastag','Equitas Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Federal Bank Fastag','Federal Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','HDFC Bank Fastag','HDFC Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','ICICI Bank Fastag','ICICI Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IDBI Bank Fastag','IDBI Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IDFC First Bank Fastag','IDFC First Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Indian Bank Fastag','Indian Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Indian Highways Management Company','Indian Highways Management Company','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IndusInd Bank Fastag','IndusInd Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IOB Fastag','IOB Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Jammu and Kashmir Bank Fastag','Jammu and Kashmir Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Karnataka Bank Fastag','Karnataka Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Kotak Mahindra Bank Fastag','Kotak Mahindra Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','LivQuik Technology India Private Limited','LivQuik Technology India Private Limited','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Paytm Payments Bank Fastag','Paytm Payments Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Saraswat Bank Fastag','Saraswat Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','SBI Fastag','SBI Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','South Indian Bank Fastag','South Indian Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','UCO Bank Fastag','UCO Bank Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Union Bank of India Fastag','Union Bank of India Fastag','','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'FASTag Operator','Indian Highways Management Company','AFT','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Kotak Mahindra Bank Fastag','KMB-F','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IDFC First Bank Fastag','IFB-F','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Equitas Fastag','EFR','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','HDFC Bank Fastag','HB-F','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Jammu and Kashmir Bank Fastag','JaKBF','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Bank of Baroda Fastag','BOBFSTG','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Axis Bank Fastag','AXISFT','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IOB Fastag','IOBFT','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','UCO Bank Fastag','UCOBFT','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Karnataka Bank Fastag','IND10937','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Airtel Payments Bank Fastag','APBFT','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IDBI Bank Fastag','IND11002','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Paytm Payments Bank Fastag','PAYTMFT','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Axis Bank Fastag','IND11004','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Federal Bank Fastag','IND11007','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','ICICI Bank Fastag','IND11008','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','SBI Fastag','IND11011','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IndusInd Bank Fastag','INDUSFT','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Indian Bank Fastag','IND11194','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Bank of Maharashtra Fastag','IND11235','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','LivQuik Technology India Private Limited','IND11254','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Union Bank of India Fastag','IND11272','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Canara Bank Fastag','IND11400','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','AU Bank Fastag','IND11421','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Bandhan Bank Fastag','IND11595','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Airtel Payments Bank NETC FASTag','APBFT','@fastagoperatorvendor_cyrus','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL

	SELECT 'FASTag Operator','Axis Bank Fastag','113','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Bank of Baroda Fastag','114','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Equitas Fastag','115','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Federal Bank Fastag','116','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','HDFC Bank Fastag','117','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','ICICI Bank Fastag','118','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IDBI Bank Fastag','119','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IDFC First Bank Fastag','120','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Indian Highways Management Company','121','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IndusInd Bank Fastag','122','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','IOB Fastag','123','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Jammu and Kashmir Bank Fastag','124','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Kotak Mahindra Bank Fastag','125','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Paytm Payments Bank Fastag','127','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','UCO Bank Fastag','128','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Airtel Payments Bank Fastag','764','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Bank of Maharashtra Fastag','765','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Indian Bank Fastag','766','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Karnataka Bank Fastag','767','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','SBI Fastag','768','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Saraswat Bank Fastag','769','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','South Indian Bank Fastag','770','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Union Bank of India Fastag','771','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','AU Bank Fastag','806','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FASTag Operator','Airtel Payments Bank NETC FASTag','764','@fastagoperatorvendor_ezytm','', dbo.udf_get_ist_date(), GETUTCDATE()
END
GO
*/

--FASTag Operator Margin
IF (SELECT COUNT(1) FROM dbo.tblfastagoperatormargin ) = 0

BEGIN
	INSERT INTO dbo.tblfastagoperatormargin ( operatormargin_guid, operator_guid, value_from, value_to, margin_value, margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)
	SELECT '1A499A3A-8A9C-4DDB-AFA5-1CB9EBC452AB','BD817AED-17FF-46D9-85D8-07FF725C3812',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'D6C67925-81ED-467C-A9E2-5DC455062779','42676F36-9872-4C50-92FA-C98C6444DE58',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '81173DA6-1234-4DEC-80C2-9EA3FFF68B58','559FC4C6-7F5B-4CEF-A1C6-4C29643C0639',1, 999999,1,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'A4931549-6664-45A0-B5E2-C1C9FCCC724A','E3815F97-5C84-4852-B032-F08E507FAB45',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '2C22C390-5EB4-4B2B-8454-66E157C31AB6','BCD3EDF2-1517-41D7-9D58-95A7BE40C642',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'C1E48198-E900-46B7-A70C-75C995EA40B8','C3A12C97-583D-4A07-A9F4-FB3E2E79E10E',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '8B7C8F47-1E9A-4335-8365-EF8DDCAE7C46','71BE11B8-A6A4-4CF0-8363-8495CA64F262',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'DCE91E09-426F-4386-A984-79569C1BAE8A','0AFA96AF-E104-4DCB-8F49-09BEA3B6C032',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '766E3064-4EE8-486C-B588-3916663AD744','9FBE5647-3393-4BCD-B537-E7DCB65B17DA',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'FA8A9910-8705-45EE-8B38-5206E1C58E12','F1AC5C9E-26AA-46A0-A89F-F672A9D01D02',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'CE436923-AE26-401E-95E4-AABCFF06DAB0','5A96714F-1F0C-44A6-8BDE-3D2D6B5D37EF',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '19B0BE5F-0DFE-43D7-8DA8-2F1AE6A10EA1','9915D276-2801-4890-A702-FB92597709DF',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'F97CC5EF-9762-4E49-AC1F-2A16F2AE5815','16B5161A-E4DF-41CD-991A-B35798F24C82',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '2DABDDAC-627C-4FF1-9B8A-B06A5037DC8B','F363832A-E6F0-44F2-AA66-5AF16FE5550B',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '2807CFDC-500C-42A3-8747-A01D61BB2102','9520B8C3-81B2-46C1-923F-3DA707599618',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'F3A4A356-D51C-46C9-8B43-94E8A58E4F65','CB0C3120-AC02-4A2C-A0A4-E087B1290FC2',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '859863E0-4128-4EC0-9E30-E7B43155F8B1','7BE67DF4-2DB8-4D32-9DB3-38CEA1E63F44',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'D4856AA1-96F0-4F10-943D-783B87E71A18','69E5776D-7AAD-4839-9140-BBCE4DFB7B6A',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'D224AED4-836C-4EBB-A835-24DDCE58C399','680627AB-1DA6-455F-9AB1-A45B96E2EE94',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'BACD2ADD-3FE3-4CF0-8049-70AC41B5C3AB','BA4DCB9E-0953-4966-B694-652A1E9E2A0F',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'A0D88E48-8D99-43C8-9EDC-F5692A12542E','8321E0FF-6C5F-4F33-B5C9-9781A226B14F',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '554424DD-9148-4C13-A3EC-DBC1EDBE5E87','98477E02-C62B-4DBD-8E8A-5CC06FCAC528',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '6E2FFED2-9581-4FD9-833A-DDAACD4609B1','BF77507D-2742-461E-9334-0947B48D3186',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'C640A950-9E3E-42BF-91C5-117C57E52F3C','24DDB765-ED58-48BA-96D6-2899E9EE8FAD',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '3172A542-0824-4C3C-8C7F-36E43E16CBB9','B6B779DA-E40A-413D-9135-EE4EBF6EE515',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT '2FEBC534-99AE-4CB8-AF25-F7A063883974','34E4ECB8-4E6D-4F87-A327-080C89FC39CF',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
	SELECT 'CC5B6D51-7D2C-4526-9595-B08F0BCBF329','EADDAC16-90C4-402A-BDC7-098DDA9D0233',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE()
END
GO

----TRUNCATE TABLE dbo.tblfastagoperatorvendor
--INSERT INTO dbo.tblfastagoperatorvendor ( operator_guid, fastagoperatorvendor_lkupmdid, margin_value, margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)
--SELECT
--	OPR.operator_guid, VEN.lkuplist_mdid, 1, 'a36b1181-d423-4af3-9b17-5a361a510b61', dbo.udf_get_ist_date(), '99991231',0,dbo.udf_get_ist_date(), GETUTCDATE()
--FROM dbo.vw_tblfastagoperator OPR
--	INNER JOIN dbo.vw_tbllkuplist VEN
--		ON VEN.lkuplist_code like '@fastag%'
--	--LEFT JOIN dbo.tblfastagoperatorvendor 
--WHERE OPR.activeflag = 1
--ORDER BY OPR.operator_displayname, VEN.lkuplist_mdid
--GO

--activate one vendor margin
UPDATE FST SET FST.activeflag = 1 FROM dbo.tblfastagoperatorvendor FST WHERE fastagoperatorvendor_lkupmdid = 'e81a9b03-e8f8-4a1c-b2d5-c235eaa46258' AND activeflag <> 1
GO

----------------------

--FASTag Recharge - Initi to Cancelled
IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'FASTag Recharge - Initiated Txn to Cancelled')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'FASTag Recharge - Initiated Txn to Cancelled','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tblfastagrechargetransaction" table to update initiated txn to cancelled which are older than 48 hrs',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_initiated_to_cancelled_fastag_recharge_transaction_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 14,'STORED PROC','dbo.sp_update_initiated_to_cancelled_fastag_recharge_transaction_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'FASTag Recharge - Plan Refresh')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'FASTag Recharge - Plan Refresh','67c8a9fd-7e5e-4713-a06d-228b31fef6b2','This process updates "dbo.tblfastagrechargeplandetail" table based on data from API',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_fastag_recharge_plan_detail_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 15,'STORED PROC','dbo.sp_update_fastag_recharge_plan_detail_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

----------------------


IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@rechargetype' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '01fcd477-9785-42ea-8a5f-6b37b4b3a03a','@rechargetype','Recharge Type','@rechargetype',1,dbo.udf_get_ist_date(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@rechargetype_mobilerecharge' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '60144769-cc9d-43ff-90cc-a11def2510ba','01fcd477-9785-42ea-8a5f-6b37b4b3a03a','Mobile Recharge','@rechargetype_mobilerecharge',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT 'd06be33b-c9bc-44fa-a046-74982a45c3d0','01fcd477-9785-42ea-8a5f-6b37b4b3a03a','DTH Recharge','@rechargetype_dthrecharge',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT '1d5dc93c-33e2-46ef-9500-f110cecf60db','01fcd477-9785-42ea-8a5f-6b37b4b3a03a','FASTag Recharge','@rechargetype_fastagrecharge',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT '9cec1064-7774-48bd-b3b3-0389a0ee6a8f','01fcd477-9785-42ea-8a5f-6b37b4b3a03a','GiftCard Recharge','@rechargetype_giftcardrecharge',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_giftcardrecharge' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '220f8ec9-18e5-424b-aaa1-654a495785cd','44d0e318-7a50-43df-95f9-32932a63ddd1','GiftCard Recharge','@transactiontype_giftcardrecharge',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@giftcardoperatorvendor' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '3400f788-a6c5-4ae8-9924-a44e9eb1e83c','@giftcardoperatorvendor','Gift Card Operator Vendor','@giftcardoperatorvendor',1,dbo.udf_get_ist_date(), GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@giftcardoperatorvendor_cazhon' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '347b63a9-59c1-4767-959b-3fa12c8164f5','3400f788-a6c5-4ae8-9924-a44e9eb1e83c','CazhOn','@giftcardoperatorvendor_cazhon',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

/* common recharge operator table for all recharge type - */
IF NOT EXISTS ( SELECT 1 FROM dbo.tblrechargeoperator )
BEGIN

	--TRUNCATE TABLE dbo.tblrechargeoperator 

	--migrate dth operator to common recharge operator table
	INSERT INTO dbo.tblrechargeoperator  ( operator_guid, rechargetype_lkupmdid, operator_displayname, operator_value, image_url, image_name, activeflag, createddatetime, createddatetimeutc )
	SELECT operator_guid, dbo.udf_get_lkuplist_mdid('@rechargetype_dthrecharge'), operator_displayname, operator_value, image_url, image_name, activeflag, createddatetime, createddatetimeutc FROM dbo.tbldthoperator ORDER BY operator_displayname

	--migrate fastag operator to common recharge operator table
	INSERT INTO dbo.tblrechargeoperator  ( operator_guid, rechargetype_lkupmdid, operator_displayname, operator_value, image_url, image_name, activeflag, createddatetime, createddatetimeutc )
	SELECT operator_guid, dbo.udf_get_lkuplist_mdid('@rechargetype_fastagrecharge'), operator_displayname, operator_value, image_url, image_name, activeflag, createddatetime, createddatetimeutc FROM dbo.tblfastagoperator ORDER BY operator_displayname

	----have below dummy entry for GiftCard until original operators are populated
	--INSERT INTO dbo.tblrechargeoperator ( operator_guid, rechargetype_lkupmdid, operator_displayname, operator_value, image_url, image_name, activeflag, createddatetime, createddatetimeutc )
	--SELECT '35247856-2AFE-4D62-B902-EEA060EB30CA', dbo.udf_get_lkuplist_mdid('@rechargetype_giftcardrecharge'), 'Dummy', 'TEST01', 'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/giftcard_operators/', 'dummy.png'
	--	,1,GETDATE(),GETUTCDATE()

END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tblrechargeoperatorvendor ) -- this will have operator x vendor combinations 
BEGIN
	TRUNCATE TABLE dbo.tblrechargeoperatorvendor

	--migrate dth operat vendor margin to common table
	INSERT INTO dbo.tblrechargeoperatorvendor ( operator_guid, operatorvendor_lkupmdid, margin_value, margin_commission_lkupmdid, start_date, end_date, comment_desc, activeflag, createddatetime, createddatetimeutc )
	SELECT operator_guid, dthoperatorvendor_lkupmdid, margin_value, margin_commission_lkupmdid, start_date, end_date, comment_desc, activeflag, createddatetime, createddatetimeutc FROM dbo.tbldthoperatorvendor

	--migrate fastag operat vendor margin to common table
	INSERT INTO dbo.tblrechargeoperatorvendor ( operator_guid, operatorvendor_lkupmdid, margin_value, margin_commission_lkupmdid, start_date, end_date, comment_desc, activeflag, createddatetime, createddatetimeutc )
	SELECT operator_guid, fastagoperatorvendor_lkupmdid, margin_value, margin_commission_lkupmdid, start_date, end_date, comment_desc, activeflag, createddatetime, createddatetimeutc FROM dbo.tblfastagoperatorvendor

	INSERT INTO dbo.tblrechargeoperatorvendor ( operator_guid, operatorvendor_lkupmdid, margin_value, margin_commission_lkupmdid, start_date, end_date, comment_desc, activeflag, createddatetime, createddatetimeutc )
	SELECT '35247856-2AFE-4D62-B902-EEA060EB30CA', '347b63a9-59c1-4767-959b-3fa12c8164f5', 5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), GETDATE(), '99991231', NULL, 1, dbo.udf_get_ist_date(), GETDATE()

END
GO


IF NOT EXISTS ( SELECT 1 FROM dbo.tblrechargeoperatormargin ) -- this will have 1 entry per operator - this is the margin we give it to the customers
BEGIN

	TRUNCATE TABLE dbo.tblrechargeoperatormargin

	INSERT INTO dbo.tblrechargeoperatormargin ( operatormargin_guid, operator_guid, value_from, value_to, margin_value, margin_commission_lkupmdid, start_date, end_date, comments, activeflag, createddatetime, createddatetimeutc )
	SELECT operatormargin_guid, operator_guid, value_from, value_to, margin_value, margin_commission_lkupmdid, start_date, end_date, comments, activeflag, createddatetime, createddatetimeutc FROM dbo.tbldthoperatormargin
	UNION ALL
	SELECT operatormargin_guid, operator_guid, value_from, value_to, margin_value, margin_commission_lkupmdid, start_date, end_date, comments, activeflag, createddatetime, createddatetimeutc FROM dbo.tblfastagoperatormargin

	INSERT INTO dbo.tblrechargeoperatormargin ( operatormargin_guid, operator_guid, value_from, value_to, margin_value, margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)
	SELECT '74F592EA-10B5-49CC-BA32-A4C8EC35A808','35247856-2AFE-4D62-B902-EEA060EB30CA',1, 999999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',dbo.udf_get_ist_date(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE() 
END
GO


IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'User Recharge - Cashback')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'User Recharge - Cashback','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tblusertransaction & dbo.tbluser" tables based on the success user recharge',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_User_recharge_transaction_cashback_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 16,'STORED PROC','dbo.sp_update_user_recharge_transaction_cashback_job',1,1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'User Recharge - Gift Card Brand Refresh')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'User Recharge - Gift Card Brand Refresh','67c8a9fd-7e5e-4713-a06d-228b31fef6b2','This process updates "dbo.tblrechargeoperator" table with "Gift Card Brand" details based on data from API',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_giftcard_brand_detail_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 17,'STORED PROC','dbo.sp_update_giftcard_brand_detail_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'User Recharge - Initiated Txn to Cancelled')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'User Recharge - Initiated Txn to Cancelled','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tbluserrechargetransaction" table to update initiated txn to cancelled which are older than 48 hrs',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_initiated_to_cancelled_User_recharge_transaction_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 18,'STORED PROC','dbo.sp_update_initiated_to_cancelled_user_recharge_transaction_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

----------------------

--Gift Card
--Brand Type
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@giftcardbrandtype' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT 'a81a17c8-e13c-49fd-9773-c5e16347b324','@giftcardbrandtype','GiftCard Brand Type','@giftcardbrandtype',1,dbo.udf_get_ist_date(),getutcdate(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@giftcardbrandtype_voucher' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '67e3d7e7-4a4f-4bf5-9731-09d749eb9fc2','a81a17c8-e13c-49fd-9773-c5e16347b324','Voucher','@giftcardbrandtype_voucher',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT 'f2c775a8-f03b-4fe0-aca4-c504119ccc06','a81a17c8-e13c-49fd-9773-c5e16347b324','Promo Code','@giftcardbrandtype_promocode',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT '1eb9fd3c-7500-4168-9de4-80d77961b37f','a81a17c8-e13c-49fd-9773-c5e16347b324','OTT','@giftcardbrandtype_ott',1,dbo.udf_get_ist_date(),getutcdate() 
END
GO

--Redemptiom Type
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@giftcardredemptiontype' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '87a019e0-3ed7-41ca-abe5-2b1b8b849d28','@giftcardredemptiontype','GiftCard Redemption Type','@giftcardredemptiontype',1,dbo.udf_get_ist_date(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@giftcardredemptiontype_1' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT '1c188394-ace1-49e7-a996-2402d5b0f3a5','87a019e0-3ed7-41ca-abe5-2b1b8b849d28','1','@giftcardredemptiontype_1',1,dbo.udf_get_ist_date(),getutcdate(),'Online' union all
	SELECT '7ee90664-0ce3-452d-b2e9-abd3fe4c3b5f','87a019e0-3ed7-41ca-abe5-2b1b8b849d28','2','@giftcardredemptiontype_2',1,dbo.udf_get_ist_date(),getutcdate(),'Offline' union all
	SELECT 'ffed1f1d-7165-436e-b61f-b26a6350ef6b','87a019e0-3ed7-41ca-abe5-2b1b8b849d28','3','@giftcardredemptiontype_3',1,dbo.udf_get_ist_date(),getutcdate(),'Both'
END
GO

--Vendor
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@giftcardoperatorvendor_vouchagram' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'C476F4AF-5501-42EA-9988-3C63DB7E3EA0','3400f788-a6c5-4ae8-9924-a44e9eb1e83c','Vouchagram','@giftcardoperatorvendor_vouchagram',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

--------------------

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@investmenttype' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '2b1697fd-f736-44b5-8aa3-81b2ff6704b5','@investmenttype','Investment Type','@investmenttype',1,dbo.udf_get_ist_date(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@investmenttype_goldinvestment' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '4508cf69-8a8a-4ae9-89b9-10e9b1ea8d4a','2b1697fd-f736-44b5-8aa3-81b2ff6704b5','Gold Investment','@investmenttype_goldinvestment',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT '26379b1a-7244-4954-9716-a1a468332a88','2b1697fd-f736-44b5-8aa3-81b2ff6704b5','Silver Investment','@investmenttype_silverinvestment',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT '6f7aa233-7bf3-4e63-bc5d-d60415c3e086','2b1697fd-f736-44b5-8aa3-81b2ff6704b5','Mutual Fund Investment','@investmenttype_mutualfundinvestment',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT '16eb95e6-20f5-40ce-9bd0-71dc0c0c7614','2b1697fd-f736-44b5-8aa3-81b2ff6704b5','Fixed Deposit Investment','@investmenttype_fixeddepositinvestment',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

----Investment Txn Status	
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@investmenttxnstatus' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','@investmenttxnstatus','Investment Txn Status','@investmenttxnstatus',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@investmenttxnstatus_success' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT '9a13a88d-08de-4051-aa10-cdd354ed7aad','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Failed','@investmenttxnstatus_failed',1,getdate(),getutcdate(),-1 union all
	SELECT 'a56005af-3608-4255-850d-70334932af63','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Cancelled','@investmenttxnstatus_cancelled',1,getdate(),getutcdate(),-1 union all
	SELECT '0ac13278-8b35-47ff-a9cb-72228bacc275','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Failure','@investmenttxnstatus_failure',1,getdate(),getutcdate(),-1 union all
	SELECT 'c2378b7f-9c90-46cf-b3c9-6b562bbcb527','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Initiated'	,'@investmenttxnstatus_initiated',1,getdate(),getutcdate(),1 union all
	SELECT '8c0c459f-10b0-45fd-9b27-11f13fb1206e','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','In Process','@investmenttxnstatus_inprocess',1,getdate(),getutcdate(),2 union all
	SELECT '62e3c1a1-f646-45bd-8acd-be1013f0663c','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Pending/Request Accepted','@investmenttxnstatus_pendingrequestaccepted',1,getdate(),getutcdate(),3 union all
	SELECT '36b0bb18-1959-4435-bfaf-6b9c6afcfea2','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Success','@investmenttxnstatus_success',1,getdate(),getutcdate(),4 union all
	SELECT '9b568b30-e9a7-4512-b47b-34031fe24b4d','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Operator Failed','@investmenttxnstatus_operatorfailed',1,getdate(),getutcdate(),5 union all
	SELECT 'cc87b990-4878-4baf-9510-a5e1013c2be8','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','System Failed','@investmenttxnstatus_systemfailed',1,getdate(),getutcdate(),6 union all
	SELECT 'ec24ba6e-1aa7-48a9-9d95-4c43bf2f20e4','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','On Hold','@investmenttxnstatus_onhold',1,getdate(),getutcdate(),7 union all
	SELECT 'a2b80a0c-651e-4789-9436-9b03c168b913','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Retry','@investmenttxnstatus_retry',1,getdate(),getutcdate(),8 union all
	SELECT 'af69348d-ef99-46e8-a0e7-28fdd1ad08c4','94869cd6-3dd1-433a-b65e-cb7c8e8a1c92','Refunded','@investmenttxnstatus_refunded',1,getdate(),getutcdate(),9
END
GO

--------------------


IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@unitofmeasure' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '66bd6e10-fcf2-48e7-853e-d365a489f5d3','@unitofmeasure','Unit of Measure','@unitofmeasure',1,dbo.udf_get_ist_date(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@unitofmeasure_cash' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'bf800d19-9f85-467b-8b41-ca110f2312e0','66bd6e10-fcf2-48e7-853e-d365a489f5d3','Cash','@unitofmeasure_cash',1,dbo.udf_get_ist_date(),getutcdate() union all
	SELECT 'c330394c-6ad3-4074-ac19-0a35cef16787','66bd6e10-fcf2-48e7-853e-d365a489f5d3','Gram','@unitofmeasure_gram',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

--------------------

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'User Investment - Cashback')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'User Investment - Cashback','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tblusertransaction & dbo.tbluser" tables based on the success user investment',1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_user_investment_transaction_cashback_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 19,'STORED PROC','dbo.sp_update_user_investment_transaction_cashback_job',1,1,GETDATE(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'User Investment - Plan Refresh')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'User Investment - Plan Refresh','67c8a9fd-7e5e-4713-a06d-228b31fef6b2','This process updates "dbo.tbluserinvestmentplandetail" table based on data from API',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_user_investment_plan_detail_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 20,'STORED PROC','dbo.sp_update_user_investment_plan_detail_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'User Investment - Initiated Txn to Cancelled')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'User Investment - Initiated Txn to Cancelled','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tbluserinvestmenttransaction" table to update initiated txn to cancelled which are older than 48 hrs',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_initiated_to_cancelled_user_investment_transaction_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 21,'STORED PROC','dbo.sp_update_initiated_to_cancelled_user_investment_transaction_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocesshdr WHERE process_name = 'User Withdrawal - Initiated Txn to Cancelled')
BEGIN
	INSERT INTO dbo.tbljobprocesshdr (process_name, run_frequency_lkupmdid, comments, active_flag, createddatetime, createddatetimeutc)
	SELECT 'User Withdrawal - Initiated Txn to Cancelled','08d96d09-0f4f-4a45-9dca-b50e29ac403c','This process updates "dbo.tbluserwithdrawaltransaction" table to update initiated txn to cancelled which are older than 48 hrs',1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO

IF NOT EXISTS  ( SELECT 1 FROM dbo.tbljobprocessdtl WHERE job_nm = 'dbo.sp_update_initiated_to_cancelled_user_withdrawal_transaction_job')
BEGIN
	INSERT INTO dbo.tbljobprocessdtl (process_id, job_type, job_nm, job_exec_seq, active_flag, createddatetime, createddatetimeutc)
	SELECT 23,'STORED PROC','dbo.sp_update_initiated_to_cancelled_user_withdrawal_transaction_job',1,1, dbo.udf_get_ist_date(),GETUTCDATE()
END
GO


---------------


IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@goldinvestmentvendor' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT 'af51bd4c-6bc3-4583-8f63-d2832ddd62b5','@goldinvestmentvendor','Gold Investment Vendor','@goldinvestmentvendor',1,dbo.udf_get_ist_date(), GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@goldinvestmentvendor_augmont' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '7AFB2E61-59AD-4BE7-B6E4-F17D4B93E6EE','af51bd4c-6bc3-4583-8f63-d2832ddd62b5','Augmont','@goldinvestmentvendor_augmont',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@silverinvestmentvendor' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT 'f94769f6-e3b1-433c-9a0f-4e2b666ce1aa','@silverinvestmentvendor','Silver Investment Vendor','@silverinvestmentvendor',1,dbo.udf_get_ist_date(), GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@silverinvestmentvendor_augmont' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '78AC729C-3E9F-4979-93E8-8F6ABE2D2808','f94769f6-e3b1-433c-9a0f-4e2b666ce1aa','Augmont','@silverinvestmentvendor_augmont',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

---------------

UPDATE T SET T.lkup_column = 'Vendor & CazhOn Txn Status Mapping' FROM dbo.tbllkup T WHERE T.lkup_column = 'Vendor & CazhOn Recharge Txn Status Mapping'
GO

---------------

--SELECT * FROM vw_tbllkuplist WHERE lkupgroupcode_code = '@transactiontype' ORDER BY createddatetime

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_goldinvestment' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '1d3c98e8-d79c-465b-b3e1-4277e160e558','44d0e318-7a50-43df-95f9-32932a63ddd1','Gold Investment','@transactiontype_goldinvestment',1,dbo.udf_get_ist_date(),getutcdate() UNION ALL
	SELECT 'de9cea5c-2d0d-43ae-b6e3-b4393195245e','44d0e318-7a50-43df-95f9-32932a63ddd1','Silver Investment','@transactiontype_silverinvestment',1,dbo.udf_get_ist_date(),getutcdate() UNION ALL
	SELECT '1498f9ed-6302-41b4-8808-8ac76f0803ad','44d0e318-7a50-43df-95f9-32932a63ddd1','Fixed Deposit Investment','@transactiontype_fixeddepositinvestment',1,dbo.udf_get_ist_date(),getutcdate() UNION ALL
	SELECT 'ed8bec8b-b410-4d85-9e74-2345e9b75e22','44d0e318-7a50-43df-95f9-32932a63ddd1','Mutual Fund Investment','@transactiontype_mutualfundinvestment',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

---------------

----implement proper insertion flow
--INSERT INTO dbo.tblinvestmentvendor  ( investmenttype_lkupmdid, investmentvendor_lkupmdid, margin_value, margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)

--SELECT 
--	LKP.lkuplist_mdid, VEN.lkuplist_mdid, 0.2 AS margin_value, dbo.udf_get_lkuplist_mdid ('@commissioncalctype_Percent'), GETDATE(), '9999-12-31', 1, dbo.udf_get_ist_date(), GETUTCDATE()
--FROM dbo.vw_tbllkuplist LKP
--	INNER JOIN dbo.vw_tbllkuplist VEN
--		ON VEN.lkupgroupcode_code LIKE '%' + REPLACE(LKP.lkuplist_name, ' ','') + '%'
--		AND VEN.lkupgroupcode_code LIKE '@%investmentvendor'
--	LEFT JOIN dbo.tblinvestmentvendor BAS
--		ON BAS.investmenttype_lkupmdid = LKP.lkuplist_mdid
--		AND BAS.investmentvendor_lkupmdid = VEN.lkuplist_mdid
--WHERE LKP.lkupgroupcode_code = '@investmenttype'
--AND BAS.investmentvendor_id IS NULL
--GO

--INSERT INTO dbo.tblinvestmentmargin
--(investmentmargin_guid, investmenttype_lkupmdid, value_from, value_to, margin_value, margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)
--SELECT '8D251383-3CB2-4527-8605-632A2EB596C5', '16eb95e6-20f5-40ce-9bd0-71dc0c0c7614', 1, 999999, 0.5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), dbo.udf_get_ist_date(), '99991231', 1, dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
--SELECT '50B18334-6436-4A43-BCED-00FB9E51302E', '26379b1a-7244-4954-9716-a1a468332a88', 1, 999999, 0.5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), dbo.udf_get_ist_date(), '99991231', 1, dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
--SELECT '922FF117-2121-4BB0-8B5A-75DE50F72E4D', '4508cf69-8a8a-4ae9-89b9-10e9b1ea8d4a', 1, 999999, 0.5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), dbo.udf_get_ist_date(), '99991231', 1, dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
--SELECT '1064CB99-4E96-4A76-BBFA-31C8FB10BE6A', '6f7aa233-7bf3-4e63-bc5d-d60415c3e086', 1, 999999, 0.5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), dbo.udf_get_ist_date(), '99991231', 1, dbo.udf_get_ist_date(), GETUTCDATE()
--GO
-------------

--update tbllkuplist set lkuplist_name = 'Gold Investment' WHERE lkuplist_mdid = '4508cf69-8a8a-4ae9-89b9-10e9b1ea8d4a'
--update tbllkuplist set lkuplist_name = 'Silver Investment' WHERE lkuplist_mdid = '26379b1a-7244-4954-9716-a1a468332a88'

--UPDATE tblinvestmentvendor SET margin_value = 0.1

---------------

SELECT * FROM vw_tblinvestmentvendor
SELECT * FROM vw_tblinvestmentmargin

---------------

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_goldwithdrawal' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '0479a21f-7099-4f9d-9941-f0330a87d531','44d0e318-7a50-43df-95f9-32932a63ddd1','Gold Withdrawal','@transactiontype_goldwithdrawal',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_silverwithdrawal' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'ef7fa676-fad7-4d5c-aa99-93188138802c','44d0e318-7a50-43df-95f9-32932a63ddd1','Silver Withdrawal','@transactiontype_silverwithdrawal',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_fixeddepositwithdrawal' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT 'b20312d7-9c4a-481a-a114-5e15f59e3c73','44d0e318-7a50-43df-95f9-32932a63ddd1','Fixed Deposit Withdrawal','@transactiontype_fixeddepositwithdrawal',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@transactiontype_mutualfundwithdrawal' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc) 
	SELECT '32b28dfb-c561-48b1-b728-fc1b1d4d3b15','44d0e318-7a50-43df-95f9-32932a63ddd1','Mutual Fund Withdrawal','@transactiontype_mutualfundwithdrawal',1,dbo.udf_get_ist_date(),getutcdate()
END
GO

---------------

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@withdrawaltype' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT 'acc2bc98-d75f-4201-ac12-e8bd3f058f9d','@withdrawaltype','Withdrawal Type','@withdrawaltype',1,dbo.udf_get_ist_date(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@withdrawaltype_goldwithdrawal' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT 'ad0a0c4f-03cd-470a-9ed1-7978061fad0f','acc2bc98-d75f-4201-ac12-e8bd3f058f9d','Gold Withdrawal','@withdrawaltype_goldwithdrawal',1,dbo.udf_get_ist_date(),getutcdate(), 'Digital Gold' union all
	SELECT 'bef5e6c4-6d34-4e21-a1a5-ad4c61b9caa6','acc2bc98-d75f-4201-ac12-e8bd3f058f9d','Silver Withdrawal','@withdrawaltype_silverwithdrawal',1,dbo.udf_get_ist_date(),getutcdate(), 'Digital Silver' union all
	SELECT '11f03541-cb83-41df-9323-f9abc0ed179d','acc2bc98-d75f-4201-ac12-e8bd3f058f9d','Mutual Fund Withdrawal','@withdrawaltype_mutualfundwithdrawal',1,dbo.udf_get_ist_date(),getutcdate(), 'Mutual Fund' union all
	SELECT '9f35f209-e0c2-4f77-aef0-d1e9c68b53f2','acc2bc98-d75f-4201-ac12-e8bd3f058f9d','Fixed Deposit Withdrawal','@withdrawaltype_fixeddepositwithdrawal',1,dbo.udf_get_ist_date(),getutcdate(), 'Fixed Deposit'
END
GO

----withdrawal Txn Status	
IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code = '@withdrawaltxnstatus' )
BEGIN
	INSERT INTO dbo.tbllkupgroupcode (lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, active_flag, createddatetime, createddatetimeutc, is_editable)
	SELECT '75e57b66-dde9-4a72-a0f1-2a14575fcb1d','@withdrawaltxnstatus','Withdrawal Txn Status','@withdrawaltxnstatus',1,GETDATE(),GETUTCDATE(),0
END
GO

IF NOT EXISTS ( SELECT 1 FROM dbo.tbllkuplist WHERE lkuplist_code = '@withdrawaltxnstatus_success' )
BEGIN
	INSERT INTO dbo.tbllkuplist (lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc, lkuplist_display_name) 
	SELECT '3886e3f5-33b4-4d4c-ace2-f441ddec2cff','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Failed','@withdrawaltxnstatus_failed',1,getdate(),getutcdate(),-1 union all
	SELECT '31de681c-5179-461b-99cf-00c4daa566cd','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Cancelled','@withdrawaltxnstatus_cancelled',1,getdate(),getutcdate(),-1 union all
	SELECT 'ad614ad2-c02b-4213-b0db-0b41ae29a31c','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Failure','@withdrawaltxnstatus_failure',1,getdate(),getutcdate(),-1 union all
	SELECT 'f9b701e6-8e2a-4190-aed3-57a9ff655009','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Initiated'	,'@withdrawaltxnstatus_initiated',1,getdate(),getutcdate(),1 union all
	SELECT '7dad7e07-59d7-49e9-8810-1a70214189ef','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','In Process','@withdrawaltxnstatus_inprocess',1,getdate(),getutcdate(),2 union all
	SELECT '4933b303-e3bd-45a8-b250-63ac7bb6f41d','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Pending/Request Accepted','@withdrawaltxnstatus_pendingrequestaccepted',1,getdate(),getutcdate(),3 union all
	SELECT 'f7eb9cea-cd26-478a-b4c8-17df44e24fd9','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Success','@withdrawaltxnstatus_success',1,getdate(),getutcdate(),4 union all
	SELECT 'f0eb0015-2721-4838-a914-0fccdf90a063','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Operator Failed','@withdrawaltxnstatus_operatorfailed',1,getdate(),getutcdate(),5 union all
	SELECT '329f7594-00a3-4c82-bafe-340c26bcb476','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','System Failed','@withdrawaltxnstatus_systemfailed',1,getdate(),getutcdate(),6 union all
	SELECT 'd5450727-c0de-4543-b86d-2f012f6318ae','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','On Hold','@withdrawaltxnstatus_onhold',1,getdate(),getutcdate(),7 union all
	SELECT '1bbcf660-35a7-4618-8fbe-a33fd3485123','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Retry','@withdrawaltxnstatus_retry',1,getdate(),getutcdate(),8 union all
	SELECT '942beabf-391d-4d28-a960-a1b18f5ae21d','75e57b66-dde9-4a72-a0f1-2a14575fcb1d','Refunded','@withdrawaltxnstatus_refunded',1,getdate(),getutcdate(),9
END
GO



--SELECT NEWID(), LOWER(NEWID())