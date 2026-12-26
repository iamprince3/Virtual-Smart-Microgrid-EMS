# Independent engineering arithmetic check, NOT native PLC execution.
$ErrorActionPreference='Stop'
$r="D:\Project\Virtual_Smart_Microgrid_EMS"
$sum=[ordered]@{PV=0.0;Wind=0.0;Diesel=0.0;Import=0.0;Export=0.0;Charge=0.0;Discharge=0.0;Served=0.0;Unserved=0.0;Curtail=0.0;Dump=0.0;Loss=0.0;Demand=0.0}
$diesel=0.0;$dieselState=0;$e=50.0;$minE=50.0;$maxE=50.0;$maxResidual=0.0;$num=0
# Independent virtual diesel state machine with one modeled-minute start delay and 10 kW/min ramp.
for($i=0;$i -lt 1440;$i++){
 $hour=$i/60.0;$light=[Math]::Max(0.0,[Math]::Sin([Math]::PI*($hour-6.0)/12.0))
 $irr=1000.0*$light*(.88+.12*[Math]::Sin([Math]::PI*$hour/4))
 $pv=[Math]::Min(55.0,.96*60.0*$irr/1000.0*(1-.004*(20.0*$light)))
 $speed=8.0+3.0*[Math]::Sin([Math]::PI*$hour/6.0)
 $wind=50.0*([Math]::Pow($speed,3.0)-27.0)/1701.0
 $crit=30.0;$priority=25.0+10.0*$light;$flex=15.0+35.0*$light
 if($hour -ge 17 -and $hour -lt 20){$priority=40.0;$flex=65.0}
 $demand=$crit+$priority+$flex
 $capD=[Math]::Min(40.0,[Math]::Max(0.0,($e-20.0)*.95*60.0))
 $dieselTarget=[Math]::Min(80.0,[Math]::Max(0.0,$demand-$pv-$wind-$capD-100.0))
 if($dieselState -eq 0){$diesel=0.0;if($dieselTarget -gt .001){$dieselState=1}}
 elseif($dieselState -eq 1){if($dieselTarget -gt .001){$dieselState=2;$diesel=[Math]::Min(10.0,$dieselTarget)}else{$dieselState=0;$diesel=0.0}}
 else{$diesel+=[Math]::Max(-10.0,[Math]::Min(10.0,$dieselTarget-$diesel));if($diesel -lt .001 -and $dieselTarget -lt .001){$diesel=0.0;$dieselState=0}}
 $net=$pv+$wind+$diesel-$demand
 $charge=0.0;$discharge=0.0;$import=0.0;$export=0.0;$curtail=0.0;$dump=0.0
 if($net -ge 0){$charge=[Math]::Min(40.0,[Math]::Min($net,(90.0-$e)*60.0/.95));$export=[Math]::Min(50.0,$net-$charge);$curtail=[Math]::Min($pv+$wind,$net-$charge-$export);$dump=[Math]::Max(0.0,$net-$charge-$export-$curtail)}
 else{$discharge=[Math]::Min(40.0,[Math]::Min(-$net,($e-20.0)*.95*60));$import=[Math]::Min(100.0,-$net-$discharge)}
 $pvUsed=$pv-[Math]::Max(0.0,$curtail-$wind);$windUsed=$wind-[Math]::Min($curtail,$wind)
 $serve=[Math]::Min($demand,$pvUsed+$windUsed+$diesel+$import+$discharge-$charge-$export-$dump)
 $unserved=$demand-$serve
 $e+=($charge*.95-$discharge/.95)/60.0;$minE=[Math]::Min($minE,$e);$maxE=[Math]::Max($maxE,$e)
 $loss=(.05*$charge+(1/.95-1)*$discharge)/60.0
 $res=[Math]::Abs($pvUsed+$windUsed+$diesel+$import+$discharge-$charge-$export-$dump-$serve)
 $maxResidual=[Math]::Max($maxResidual,$res)
 if($e -lt 19.999999 -or $e -gt 90.000001 -or $res -gt .00001 -or ($charge -gt .00001 -and $discharge -gt .00001)){throw "Invariant failure at $i e=$e res=$res charge=$charge discharge=$discharge"}
 $sum.Diesel+=$diesel/60.0;$sum.Dump+=$dump/60.0;$sum.PV+=$pvUsed/60.0;$sum.Wind+=$windUsed/60.0;$sum.Import+=$import/60.0;$sum.Export+=$export/60.0
 $sum.Charge+=$charge/60.0;$sum.Discharge+=$discharge/60.0;$sum.Served+=$serve/60.0;$sum.Unserved+=$unserved/60.0
 $sum.Curtail+=$curtail/60.0;$sum.Loss+=$loss;$sum.Demand+=$demand/60.0;$num++
}
$balance=$sum.PV+$sum.Wind+$sum.Diesel+$sum.Import+$sum.Discharge-$sum.Served-$sum.Charge-$sum.Export-$sum.Dump
$batteryResidual=50.0+$sum.Charge-$sum.Discharge-$sum.Loss-$e
$result=[ordered]@{evidence="INDEPENDENT POWERSHELL REFERENCE CALCULATIONS ONLY; PLC validation pending";samples=$num;ledger_kWh=$sum;soc_min_percent=$minE;soc_max_percent=$maxE;final_soc_percent=$e;max_bus_residual_kW=$maxResidual;ledger_residual_kWh=$balance;battery_residual_kWh=$batteryResidual}
$result | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath "$r\Tests\Independent_Reference.json" -Encoding UTF8
$result | ConvertTo-Json -Depth 5



