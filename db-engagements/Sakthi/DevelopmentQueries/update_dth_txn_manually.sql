drop table if exists #t

select 
	--ext_status_message, rechargetxnstatus_code, reference_no, ext_transaction_id
	--* 
	recharge_id
	,row_number() over (order by recharge_id) as r_no
into #t
from vw_tbldthrechargetransaction  
--WHEre reference_no iN ( SELECT [Ref No] FROM [dbo].[RechargeRep_19032024_03042024] WHERE Status = 'Success' ) 

and rechargetxnstatus_code <> '@rechargetxnstatus_success'
and recharge_id > 13
--ORDER BY recharge_id desc

select * from #t

declare @run int = 1, @recharge_id int

while @run <= (SELECT COUNT(1) FROM #t)
BEGIN

	select @recharge_id = recharge_id from #t where r_no = @run



	--DECLARE @status INT 
	--EXEC dbo.sp_update_dth_recharge_transaction_status    
	--@recharge_id = @recharge_id, @ext_status_message = 'Success',@status = @status OUTPUT, @debug = 0
	--PRINT @status

	SELECT @run = @run  +1
END




drop table if exists #t