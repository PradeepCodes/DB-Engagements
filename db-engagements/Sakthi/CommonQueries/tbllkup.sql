select lkup_value, lkup_name, comment_desc from tbllkup_20240401  WHERE lkup_column = 'Vendor & CazhOn Recharge Txn Status Mapping' order by 3,2,1
select * from vw_vendor_cazhon_recharge_txn_status_mapping order by 3,2,1

select distinct rechargetxnstatus_code, rechargetxnstatus_display from vw_vendor_cazhon_recharge_txn_status_mapping order by 2,1


UPDATE L SET L.comment_desc = 'Success' from tbllkup L WHERE lkup_column = 'Vendor & CazhOn Recharge Txn Status Mapping' and lkup_name IN ('@rechargetxnstatus_success')
UPDATE L SET L.comment_desc = 'Failed' from tbllkup L WHERE lkup_column = 'Vendor & CazhOn Recharge Txn Status Mapping' and lkup_name IN ('@rechargetxnstatus_failed', '@rechargetxnstatus_failure')
UPDATE L SET L.comment_desc = 'Pending' from tbllkup L WHERE lkup_column = 'Vendor & CazhOn Recharge Txn Status Mapping' and lkup_name IN ('@rechargetxnstatus_retry')