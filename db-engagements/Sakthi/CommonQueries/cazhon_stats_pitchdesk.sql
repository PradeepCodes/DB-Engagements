/*
Initial Traction:

	Mobile App Downloads: 5,000
	Utility Payments (Mobile + DTH Recharges): XXX (Recharge Amount + Number of Recharges)
	Online Shopping Clicks: XXXX 
	Total Savings (Mobile + DTH + Shopping): XXX
	B2B Customers: XXXXX. --- @Shanawas Salem  @Sakthi  @CazhOn Divya  - I need these details for the Pitch deck


	Mobile App Downloads: 9,221
	Utility Payments (Mobile + DTH Recharges): Recharge Amt - Mobile - 6,759,430.00, DTH - 170,624.00 / No: of Recharge - Mobile - 36,391, DTH - 710
	Online Shopping Clicks: 34,009 
	Total Savings (Mobile + DTH + Shopping): Mobile - 185,132.10, DTH - 5,696.63, Shopping - 350,441.97
	B2B Customers: 364

*/


SELECT COUNT(1) as rec_cnt FROM dbo.vw_tbluser

SELECT
	ext_api_call_status_message, ext_transaction_desc_code, COUNT(1) AS rec_cnt, SUM(recharge_amt) as  recharge_amt
FROM dbo.vw_tblrechargetransaction
WHERE ext_api_call_status_message = 'Success'
GROUP BY ext_api_call_status_message, ext_transaction_desc_code
ORDER BY ext_api_call_status_message, ext_transaction_desc_code

SELECT
	ext_status_message, rechargetxnstatus_code, COUNT(1) AS rec_cnt, SUM(recharge_amt) as  recharge_amt
FROM dbo.vw_tbldthrechargetransaction
WHERE ext_status_message = 'Success'
GROUP BY ext_status_message, rechargetxnstatus_code
ORDER BY ext_status_message, rechargetxnstatus_code

SELECT COUNT(1) as rec_cnt FROM dbo.vw_tblshoppingtrip

SELECT
	transactiontype_code, comment_desc, COUNT(1) AS REC_CNT, SUM(transaction_amt) as  transaction_amt
FROM dbo.vw_tblusertransaction
GROUP BY transactiontype_code, comment_desc
ORDER BY transactiontype_code, comment_desc

SELECT COUNT(1) as rec_cnt  FROM dbo.vw_tblb2bcustomer