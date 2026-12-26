from __future__ import print_function
import os,time,json,traceback,math
root=r"D:\Project\Virtual_Smart_Microgrid_EMS"
f=open(os.path.join(root,"Tests","Native_Functional_Tests.log"),"w")
rows=[];t0=time.time();p=None;a=None
prefix="GVL_EMS."
def w(s):f.write(str(s)+"\n");f.flush()
def v(tag):return str(a.read_value(prefix+tag)).strip()
def b(tag):return v(tag).upper().split("#")[-1]=="TRUE"
def numstr(z):
 z=str(z).strip().upper().replace("_","")
 if "#16#" in z:return float(int(z.split("#16#")[-1],16))
 if z.startswith("16#"):return float(int(z[3:],16))
 return float(z.split("#")[-1])
def num(tag):return numstr(v(tag))
def wr(**kw):
 for k,val in kw.items():a.set_prepared_value(prefix+k,("TRUE" if val else "FALSE") if type(val)==bool else str(val))
 a.write_prepared_values();time.sleep(.16)
def pulse(tag):
 wr(**{tag:False});wr(**{tag:True});wr(**{tag:False})
def waitfor(fn,seconds):
 end=time.time()+seconds
 while time.time()<end:
  if fn():return True
  time.sleep(.12)
 return bool(fn())
def rep(id,expect,actual,ok):
 rows.append({"id":id,"expect":expect,"actual":str(actual),"pass":bool(ok)})
 w(("PASS " if ok else "FAIL ")+id+" | "+expect+" | "+str(actual))
def close(x,y,tol=0.001):return abs(x-y)<tol
def reset():
 wr(xStop=True,xStart=False,xReset=False,xStep=False,xPause=False,xManualScenario=False,xIsland=False,xPVFault=False,xWindFault=False,xBESSFault=False,xDieselFault=False,xGridFault=False,xDynamicEnable=False,xDynamicReset=False,rDistF=0.0,rDistV=0.0,rIrradiance=800.0,rCellTemp=45.0,rWindSpeed=8.0,rCritDemand=30.0,rPriorityDemand=25.0,rFlexDemand=15.0)
 pulse("xReset");wr(xStop=False)
 if not waitfor(lambda:not b("xRunning") and num("iSampleCount")==0 and close(num("rSOC"),50.0),3):raise Exception("Reset unsuccessful")
def manual(**kw):
 defaults=dict(xManualScenario=True,rIrradiance=800.0,rCellTemp=45.0,rWindSpeed=8.0,rCritDemand=30.0,rPriorityDemand=25.0,rFlexDemand=15.0)
 defaults.update(kw);wr(**defaults)
def step():pulse("xStep")
def read_many(tags):
 return [numstr(x) for x in a.read_values(tuple(prefix+tag for tag in tags))]
def snapshot():return read_many(["iSampleCount","rEnergyPV","rEnergyWind","rEnergyDiesel","rEnergyImport","rEnergyExport","rEnergyCharge","rEnergyDischarge","rEnergyServed","rEnergyUnserved","rEnergyCurtail","rEnergyDump","rEnergyLoss","rEnergyDemand","rSOC","rEnergyBalance","rBatteryBalance","rMaxResidual"])
def day():
 reset();pulse("xStart")
 if not waitfor(lambda:b("xComplete"),300):raise Exception("Full-day replay timeout: samples "+str(num("iSampleCount")))
 return snapshot()
unit_names=[
 "PV dark","PV 800 W/m2 45 C","PV capped","PV fault zero","Wind below cut-in","Wind 8 m/s","Wind rated and 24m/s","Wind cut-out","Invalid sensor input","Battery charge energy/loss","Battery discharge energy/loss","Battery SOC upper limit","Battery reserve limit","Conflicting battery command rejected","Diesel startup delay","Diesel ramp","Diesel fault","Surplus charge/export/curtail","Island priority allocation","PI equilibrium","PI F disturbance recovery","PI V disturbance recovery","PI saturation anti-windup","PI disabled reset"]
try:
 p=projects.open(os.path.join(root,"Virtual_Smart_Microgrid_EMS.project"));app=p.active_application
 ds=[d for d in p.get_children(False) if hasattr(d,"get_simulation_mode")]
 if len(ds)!=1:raise Exception("One simulation target required")
 d=ds[0];d.set_simulation_mode(True)
 if not d.get_simulation_mode():raise Exception("No login without simulation")
 w("Actual built-in CODESYS simulation mode asserted on "+d.get_name())
 a=online.create_online_application(app);a.login(OnlineChangeOption.Never,False);a.start();time.sleep(.5)
 w("Application state "+str(a.application_state))
 reset()
 # Independent native PLC unit harness. Scripting only sets trigger and reads actual result variables.
 a.set_prepared_value("GVL_EMSTest.xRunUnitTests","FALSE");a.write_prepared_values();time.sleep(.2)
 a.set_prepared_value("GVL_EMSTest.xRunUnitTests","TRUE");a.write_prepared_values();time.sleep(.5)
 if str(a.read_value("GVL_EMSTest.xUnitDone")).upper().split("#")[-1]!="TRUE":raise Exception("Native harness did not complete")
 for i,n in enumerate(unit_names,1):
  ok=str(a.read_value("GVL_EMSTest.aPass["+str(i)+"]")).upper().split("#")[-1]=="TRUE"
  actual=a.read_value("GVL_EMSTest.aObserved["+str(i)+"]")
  rep("U%02d"%i,n,actual,ok)
 a.set_prepared_value("GVL_EMSTest.xRunUnitTests","FALSE");a.write_prepared_values()
 rep("T01","Reset stopped, SOC50%, samples zero",(b("xRunning"),num("rSOC"),num("iSampleCount")),not b("xRunning") and num("iSampleCount")==0 and close(num("rSOC"),50))
 wr(xStep=True);time.sleep(.49);one=num("iSampleCount");wr(xStep=False);wr(xStep=True);time.sleep(.25);two=num("iSampleCount");wr(xStep=False)
 rep("T02","Held STEP advances one, repeat edge adds one",(one,two),one==1 and two==2)
 pulse("xStart");time.sleep(.3);wr(xStop=True);s=snapshot();time.sleep(.4);s2=snapshot();wr(xStop=False);time.sleep(.25);s3=snapshot()
 rep("T03","STOP freezes ledger; releasing STOP does not restart",(s[0],s2[0],s3[0]),s==s2==s3 and not b("xRunning"))
 # PAUSE with separate explicit step; reset starts fresh dataset.
 pulse("xStart");wr(xPause=True);before=num("iSampleCount");time.sleep(.4);still=num("iSampleCount");step();after=num("iSampleCount");wr(xStop=True,xPause=False)
 rep("T04","Pause freezes; STEP while paused advances exactly 1",(before,still,after),before==still and after==before+1)
 reset();manual(rIrradiance=800.0,rCellTemp=45.0,rWindSpeed=8.0);step()
 rep("T05","Integrated PV 42.3936, wind14.2563, battery covers remaining [kW]",read_many(["rPV","rWind","rDischarge","rImport","rBalance"]),close(num("rPV"),42.3936) and close(num("rWind"),50*485.0/1701) and close(num("rDischarge"),70-42.3936-50*485.0/1701) and close(num("rImport"),0) and close(num("rBalance"),0))
 wr(xPVFault=True);step()
 rep("T06","PV fault output zero and event recorded",(num("rPV"),num("iEventCount"),num("iFaultMask")),close(num("rPV"),0) and num("iEventCount")>=1 and int(num("iFaultMask"))&1==1)
 reset();manual(rIrradiance=-0.1);step()
 rep("T07","Invalid synthetic data rejects sample, alarm10, no ledger change",(b("xInvalid"),num("iSampleCount"),num("iAlarmCode")),b("xInvalid") and num("iSampleCount")==0 and num("iAlarmCode")==10)
 reset();manual(rIrradiance=1000.0,rCellTemp=25.0,rWindSpeed=12.0,rCritDemand=0.0,rPriorityDemand=0.0,rFlexDemand=0.0);step()
 rep("T08","105kW surplus: charge40, export50, curtail15, balance zero",read_many(["rCharge","rExport","rCurtail","rBalance"]),close(num("rCharge"),40) and close(num("rExport"),50) and close(num("rCurtail"),15) and close(num("rBalance"),0))
 reset();manual();wr(xIsland=True,xBESSFault=True,xDieselFault=True);step()
 rep("T09","Island import/export zero, critical first, no unrecorded shortage",read_many(["rImport","rExport","rServedCrit","rServedPriority","rServedFlex","rUnserved","rBalance"]),close(num("rImport")+num("rExport"),0) and close(num("rServedCrit"),30) and num("rServedPriority")<=25 and close(num("rBalance"),0))
 reset();manual(rIrradiance=0.0,rWindSpeed=0.0,rCritDemand=50.0,rPriorityDemand=50.0,rFlexDemand=60.0);wr(xIsland=True,xBESSFault=True);step();d0=num("rDiesel");step();d1=num("rDiesel");step();d2=num("rDiesel")
 rep("T10","Diesel actual 0,10,20 kW under startup/ramp",(d0,d1,d2),close(d0,0) and close(d1,10) and close(d2,20))
 wr(xDieselFault=True);step()
 rep("T11","Diesel fault removes actual output, critical shortage recorded",(num("rDiesel"),num("rUnservedCrit"),num("iAlarmCode")),close(num("rDiesel"),0) and close(num("rUnservedCrit"),50) and num("iAlarmCode")==30)
 reset();wr(xDynamicEnable=True,rDistF=0.0,rDistV=0.0);time.sleep(.55)
 rep("T12","Separate PI clocks, no disturbance equilibrium",(num("rFreq"),num("rVolt"),num("iDynSamples"),num("iSampleCount")),close(num("rFreq"),50) and close(num("rVolt"),1) and num("iDynSamples")>=1 and num("iSampleCount")==0)
 wr(rDistF=0.2,rDistV=0.2);dyn_path=os.path.join(root,"Tests","Native_PI_Samples.csv")
 with open(dyn_path,"w") as dsamp:
  dsamp.write("elapsed_s,dynamic_sample,f_Hz,V_pu,uF,uV\n")
  start=time.time();maxf=0.;maxv=0.
  for i in range(24):
   vals=read_many(["iDynSamples","rFreq","rVolt","rCorrectionF","rCorrectionV"])
   dsamp.write(str(round(time.time()-start,3))+","+",".join(str(x) for x in vals)+"\n")
   maxf=max(maxf,abs(vals[1]-50));maxv=max(maxv,abs(vals[2]-1));time.sleep(.25)
  rep("T13","Live F and V respond to normalized step (bounded magnitude, nonzero correction)",(maxf,maxv,vals),0.001<maxf<0.3 and 0.0001<maxv<0.05 and vals[3]>0 and vals[4]>0 and num("iSampleCount")==0)
 wr(xDynamicEnable=False)
 rep("T14","Disabled PI resets modeled correction and values",(num("rFreq"),num("rVolt"),num("rCorrectionF"),num("rCorrectionV")),close(num("rFreq"),50) and close(num("rVolt"),1) and close(num("rCorrectionF")+num("rCorrectionV"),0))
 wr(xDynamicEnable=True,rDistF=4.0)
 locked=b("xDynamicInvalid") and not b("xDynamicEnable")
 wr(rDistF=0.0,xDynamicEnable=True);blocked=not b("xDynamicEnable")
 pulse("xDynamicReset");wr(xDynamicEnable=True)
 rep("T22","Invalid trial locks enable; valid input alone cannot restart; explicit reset releases",(locked,blocked,b("xDynamicInvalid"),b("xDynamicEnable")),locked and blocked and not b("xDynamicInvalid") and b("xDynamicEnable"))
 wr(xDynamicEnable=False)
 # Native 24-hour deterministic history. Every record is read from actual PLC memory in bounded groups.
 first=day();w("Full-day native ledger "+str(first))
 rep("T15","Exactly 1440 samples, full history, stopped; bus/battery ledgers close",first,first[0]==1440 and b("xComplete") and b("xHistoryFull") and not b("xRunning") and max(abs(first[-1]),abs(first[-2]),abs(first[-3]))<0.001)
 fields=["iMinute","rPV","rWind","rDiesel","rImport","rExport","rCharge","rDischarge","rSOC","rDemand","rServed","rUnserved","rCurtail","rDump","rBalance","iAlarm"]
 sums=[0.0]*len(fields);maxres=0.;maxdemand=0.;simultaneous=0;badSoc=0;sequence=True;minsoc=100.;maxsoc=0.;bess=50.;maxsocres=0.;loss=0.
 with open(os.path.join(root,"Tests","Native_24h_History.csv"),"w") as h:
  h.write(",".join(fields)+"\n")
  for batch_start in range(0,1440,12):
   ids=list(range(batch_start,min(batch_start+12,1440)))
   keys=["aHistory["+str(i)+"]."+field for i in ids for field in fields]
   values=read_many(keys)
   for j,i in enumerate(ids):
    x=values[j*len(fields):(j+1)*len(fields)]
    h.write(",".join(str(z) for z in x)+"\n")
    if int(x[0])!=i:sequence=False
    maxres=max(maxres,abs(x[1]+x[2]+x[3]+x[4]+x[7]-x[10]-x[6]-x[5]-x[13]),abs(x[14]))
    maxdemand=max(maxdemand,abs(x[9]-x[10]-x[11]))
    simultaneous+=int((x[4]>0.001 and x[5]>0.001) or (x[6]>0.001 and x[7]>0.001))
    badSoc+=int(x[8]<19.999 or x[8]>90.001); minsoc=min(minsoc,x[8]);maxsoc=max(maxsoc,x[8])
    bess+=(0.95*x[6]-x[7]/0.95)/60.0;maxsocres=max(maxsocres,abs(bess-x[8]))
    loss+=((1.0-0.95)*x[6]+(1.0/0.95-1.0)*x[7])/60.0
    for z in range(1,len(fields)):sums[z]+=x[z]/60.0
   if batch_start%120==0:w("Read actual history records through "+str(ids[-1]))
 observed={"sequence":sequence,"max_power_residual":maxres,"max_demand_residual":maxdemand,"simultaneous_flows":simultaneous,"soc_min":minsoc,"soc_max":maxsoc,"out_of_bounds_soc_count":badSoc,"independent_soc_residual_max_kwh":maxsocres,"independent_loss_kwh":loss}
 rep("T16","All 1440 native history rows in minute order and no opposing charge/import flows, SOC 20-90",observed,sequence and simultaneous==0 and badSoc==0 and maxres<0.001 and maxdemand<0.001 and maxsocres<0.001)
 # Cross-check native totals against independently calculated engineering reference.
 with open(os.path.join(root,"Tests","Independent_Reference.json"),"r") as ref_file:
  ref=json.loads(ref_file.read().decode("utf-8-sig"))
 refkeys=["PV","Wind","Diesel","Import","Export","Charge","Discharge","Served","Unserved","Curtail","Dump","Loss","Demand"]
 refvals=[ref["ledger_kWh"][k] for k in refkeys]
 referr=[abs(x-y) for x,y in zip(first[1:14],refvals)]
 rep("T21","Independent engineering reference and actual native totals agree",referr,max(referr)<0.005 and close(first[14],ref["final_soc_percent"]))
 # Reconstruct independent cumulative sums, compare returned PLC ledger.
 computed=[sums[1],sums[2],sums[3],sums[4],sums[5],sums[6],sums[7],sums[10],sums[11],sums[12],sums[13],loss,sums[9]]
 errors=[abs(x-y) for x,y in zip(first[1:14],computed)]
 rep("T17","Independent row-by-row energy sums match PLC ledger",errors,max(errors)<0.005)
 pre=num("iSampleCount");step();pulse("xStart");time.sleep(.4)
 rep("T18","History full rejects further samples without overwrite",(pre,num("iSampleCount"),num("aHistory[1439].iMinute")),pre==1440 and num("iSampleCount")==1440 and num("aHistory[1439].iMinute")==1439 and not b("xRunning"))
 second=day();maxerr=max(abs(x-y) for x,y in zip(first,second))
 rep("T19","Repeated native day deterministic ledger and SOC",(second,maxerr),maxerr<0.00001)
 # Bounded event overflow: exercise actual fault transitions without energy clock.
 reset()
 for i in range(130):
  wr(xPVFault=(i%2==0))
 rep("T20","Bounded 128-event capacity with explicit overflow and no hidden wrap",(num("iEventCount"),b("xEventOverflow")),num("iEventCount")==128 and b("xEventOverflow"))
 reset()
except Exception:w(traceback.format_exc())
finally:
 if a:
  try:
   a.stop();a.logout();w("Native simulator stopped and logged out")
  except Exception as e:w("STOP/LOGOUT "+str(e))
  try:a.Dispose()
  except:pass
 if p:
  try:p.close()
  except:pass
 with open(os.path.join(root,"Tests","Native_Functional_Tests.json"),"w") as g:
  json.dump({"execution":"CODESYS built-in simulation, real PLC variable readback","elapsed_s":time.time()-t0,"executed":len(rows),"passed":sum(1 for x in rows if x["pass"]),"planned":46,"results":rows},g,indent=2)
 w("Actual executed "+str(len(rows))+" /46; PASS "+str(sum(1 for x in rows if x["pass"])))
 f.close()



