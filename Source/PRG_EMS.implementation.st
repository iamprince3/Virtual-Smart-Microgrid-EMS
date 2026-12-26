riseStart:=GVL_EMS.xStart AND NOT oldStart;
riseStep:=GVL_EMS.xStep AND NOT oldStep;
riseReset:=GVL_EMS.xReset AND NOT oldReset;
riseDynReset:=GVL_EMS.xDynamicReset AND NOT oldDynReset;
oldStart:=GVL_EMS.xStart; oldStep:=GVL_EMS.xStep; oldReset:=GVL_EMS.xReset; oldDynReset:=GVL_EMS.xDynamicReset;
xTick:=FALSE;
IF riseReset THEN
    GVL_EMS.xRunning:=FALSE; GVL_EMS.xPaused:=FALSE; GVL_EMS.xComplete:=FALSE; GVL_EMS.xHistoryFull:=FALSE;
    GVL_EMS.xDynamicEnable:=FALSE; GVL_EMS.xDynamicInvalid:=FALSE;
    GVL_EMS.iMinute:=0; GVL_EMS.iSampleCount:=0; GVL_EMS.iEventCount:=0; GVL_EMS.iAlarmEvents:=0; GVL_EMS.iAlarmCode:=0; GVL_EMS.iLastAlarm:=0;
    iLastCode:=0; dwOldMask:=0; GVL_EMS.iFaultMask:=0; GVL_EMS.xEventOverflow:=FALSE;
    GVL_EMS.rSOC:=50.0; GVL_EMS.rBatteryE:=50.0; GVL_EMS.rHour:=0.0;
    GVL_EMS.rPV:=0.0; GVL_EMS.rWind:=0.0; GVL_EMS.rDiesel:=0.0; GVL_EMS.rDieselTarget:=0.0;
    GVL_EMS.rImport:=0.0; GVL_EMS.rExport:=0.0; GVL_EMS.rCharge:=0.0; GVL_EMS.rDischarge:=0.0;
    GVL_EMS.rDemand:=0.0; GVL_EMS.rServed:=0.0; GVL_EMS.rUnserved:=0.0; GVL_EMS.rServedCrit:=0.0; GVL_EMS.rServedPriority:=0.0; GVL_EMS.rServedFlex:=0.0; GVL_EMS.rUnservedCrit:=0.0;
    GVL_EMS.rCurtail:=0.0; GVL_EMS.rDump:=0.0; GVL_EMS.rBalance:=0.0; GVL_EMS.rMaxResidual:=0.0;
    GVL_EMS.rEnergyPV:=0.0; GVL_EMS.rEnergyWind:=0.0; GVL_EMS.rEnergyDiesel:=0.0; GVL_EMS.rEnergyImport:=0.0; GVL_EMS.rEnergyExport:=0.0;
    GVL_EMS.rEnergyCharge:=0.0; GVL_EMS.rEnergyDischarge:=0.0; GVL_EMS.rEnergyServed:=0.0; GVL_EMS.rEnergyUnserved:=0.0; GVL_EMS.rEnergyUnservedCrit:=0.0;
    GVL_EMS.rEnergyCurtail:=0.0; GVL_EMS.rEnergyDump:=0.0; GVL_EMS.rEnergyLoss:=0.0; GVL_EMS.rEnergyDemand:=0.0;
    GVL_EMS.rEnergyBalance:=0.0; GVL_EMS.rBatteryBalance:=0.0; GVL_EMS.rServicePct:=0.0; GVL_EMS.rRenewUtil:=0.0;
    GVL_EMS.xInvalid:=FALSE; GVL_EMS.xUnderServed:=FALSE; GVL_EMS.xCriticalShort:=FALSE; GVL_EMS.xCurtail:=FALSE; GVL_EMS.xBalanceAlarm:=FALSE;
    GVL_EMS.iDynSamples:=0;
    disp(xReset:=TRUE,xBAT:=FALSE,xDiesel:=FALSE,xGrid:=FALSE,rPVIn:=0.0,rWindIn:=0.0,rCrit:=0.0,rPriority:=0.0,rFlex:=0.0,rE:=50.0);
ELSIF GVL_EMS.xStop THEN
    GVL_EMS.xRunning:=FALSE; GVL_EMS.xDynamicEnable:=FALSE;
ELSIF riseStart AND NOT GVL_EMS.xComplete THEN
    GVL_EMS.xRunning:=TRUE;
END_IF;
GVL_EMS.xPaused:=GVL_EMS.xPause AND GVL_EMS.xRunning;
IF NOT GVL_EMS.xStop AND NOT riseReset AND NOT GVL_EMS.xComplete THEN
    xTick:=(GVL_EMS.xRunning AND NOT GVL_EMS.xPause) OR (riseStep AND (NOT GVL_EMS.xRunning OR GVL_EMS.xPause));
END_IF;
GVL_EMS.xPVAvailable:=NOT GVL_EMS.xPVFault;
GVL_EMS.xWindAvailable:=NOT GVL_EMS.xWindFault;
GVL_EMS.xBESSAvailable:=NOT GVL_EMS.xBESSFault;
GVL_EMS.xDieselAvailable:=NOT GVL_EMS.xDieselFault;
GVL_EMS.xGridAvailable:=NOT GVL_EMS.xGridFault AND NOT GVL_EMS.xIsland;
IF xTick THEN
    IF GVL_EMS.iSampleCount>=1440 THEN
        GVL_EMS.xComplete:=TRUE; GVL_EMS.xHistoryFull:=TRUE; GVL_EMS.xRunning:=FALSE;
    ELSE
        GVL_EMS.rHour:=INT_TO_LREAL(GVL_EMS.iMinute)/60.0;
        IF GVL_EMS.xManualScenario THEN
            rG:=GVL_EMS.rIrradiance; rT:=GVL_EMS.rCellTemp; rWindInput:=GVL_EMS.rWindSpeed;
            rCd:=GVL_EMS.rCritDemand; rPd:=GVL_EMS.rPriorityDemand; rFd:=GVL_EMS.rFlexDemand;
        ELSE
            rLight:=MAX(0.0,SIN(PI_CONST*(GVL_EMS.rHour-6.0)/12.0));
            rCloud:=0.88+0.12*SIN(PI_CONST*GVL_EMS.rHour/4.0);
            rG:=1000.0*rLight*rCloud; rT:=25.0+20.0*rLight;
            rWindInput:=8.0+3.0*SIN(PI_CONST*GVL_EMS.rHour/6.0);
            rCd:=30.0; rPd:=25.0+10.0*rLight;
            rFd:=15.0+35.0*rLight;
            IF (GVL_EMS.rHour>=17.0) AND (GVL_EMS.rHour<20.0) THEN rFd:=65.0; rPd:=40.0; END_IF;
        END_IF;
        pv(rG:=rG,rT:=rT,xAvailable:=GVL_EMS.xPVAvailable);
        wt(rSpeed:=rWindInput,xAvailable:=GVL_EMS.xWindAvailable);
        GVL_EMS.xInvalid:=pv.xInvalid OR wt.xInvalid OR NOT ((rCd>=0.0) AND (rCd<=100.0) AND (rPd>=0.0) AND (rPd<=100.0) AND (rFd>=0.0) AND (rFd<=100.0) AND (rCd+rPd+rFd<=160.0));
        (* Invalid scene halts energy clock and preserves previous valid ledger, not bogus zero-demand energy. *)
        IF GVL_EMS.xInvalid THEN
            GVL_EMS.xRunning:=FALSE; GVL_EMS.iAlarmCode:=10;
        ELSE
            disp(xReset:=FALSE,xBAT:=GVL_EMS.xBESSAvailable,xDiesel:=GVL_EMS.xDieselAvailable,xGrid:=GVL_EMS.xGridAvailable,rPVIn:=pv.rPower,rWindIn:=wt.rPower,rCrit:=rCd,rPriority:=rPd,rFlex:=rFd,rE:=GVL_EMS.rBatteryE);
            GVL_EMS.rPV:=disp.rPVUsed; GVL_EMS.rWind:=disp.rWindUsed; GVL_EMS.rDiesel:=disp.rDieselActual; GVL_EMS.rDieselTarget:=disp.rDieselTarget;
            GVL_EMS.rImport:=disp.rImport; GVL_EMS.rExport:=disp.rExport; GVL_EMS.rCharge:=disp.rCharge; GVL_EMS.rDischarge:=disp.rDischarge;
            GVL_EMS.rBatteryE:=disp.rNextE; GVL_EMS.rSOC:=GVL_EMS.rBatteryE;
            GVL_EMS.rDemand:=rCd+rPd+rFd; GVL_EMS.rServed:=disp.rServed; GVL_EMS.rUnserved:=disp.rUnserved;
            GVL_EMS.rServedCrit:=disp.rServedCrit; GVL_EMS.rServedPriority:=disp.rServedPriority; GVL_EMS.rServedFlex:=disp.rServedFlex; GVL_EMS.rUnservedCrit:=disp.rUnservedCrit;
            GVL_EMS.rCurtail:=disp.rCurtail; GVL_EMS.rDump:=disp.rDump; GVL_EMS.rBalance:=disp.rBalance; GVL_EMS.rMaxResidual:=MAX(GVL_EMS.rMaxResidual,ABS(GVL_EMS.rBalance));
            GVL_EMS.rEnergyPV:=GVL_EMS.rEnergyPV+GVL_EMS.rPV*cDt; GVL_EMS.rEnergyWind:=GVL_EMS.rEnergyWind+GVL_EMS.rWind*cDt; GVL_EMS.rEnergyDiesel:=GVL_EMS.rEnergyDiesel+GVL_EMS.rDiesel*cDt;
            GVL_EMS.rEnergyImport:=GVL_EMS.rEnergyImport+GVL_EMS.rImport*cDt; GVL_EMS.rEnergyExport:=GVL_EMS.rEnergyExport+GVL_EMS.rExport*cDt; GVL_EMS.rEnergyCharge:=GVL_EMS.rEnergyCharge+GVL_EMS.rCharge*cDt;
            GVL_EMS.rEnergyDischarge:=GVL_EMS.rEnergyDischarge+GVL_EMS.rDischarge*cDt; GVL_EMS.rEnergyServed:=GVL_EMS.rEnergyServed+GVL_EMS.rServed*cDt;
            GVL_EMS.rEnergyUnserved:=GVL_EMS.rEnergyUnserved+GVL_EMS.rUnserved*cDt; GVL_EMS.rEnergyUnservedCrit:=GVL_EMS.rEnergyUnservedCrit+GVL_EMS.rUnservedCrit*cDt;
            GVL_EMS.rEnergyCurtail:=GVL_EMS.rEnergyCurtail+GVL_EMS.rCurtail*cDt; GVL_EMS.rEnergyDump:=GVL_EMS.rEnergyDump+GVL_EMS.rDump*cDt; GVL_EMS.rEnergyLoss:=GVL_EMS.rEnergyLoss+disp.rLoss;
            GVL_EMS.rEnergyDemand:=GVL_EMS.rEnergyDemand+GVL_EMS.rDemand*cDt;
            GVL_EMS.rEnergyBalance:=GVL_EMS.rEnergyPV+GVL_EMS.rEnergyWind+GVL_EMS.rEnergyDiesel+GVL_EMS.rEnergyImport+GVL_EMS.rEnergyDischarge-GVL_EMS.rEnergyServed-GVL_EMS.rEnergyCharge-GVL_EMS.rEnergyExport-GVL_EMS.rEnergyDump;
            GVL_EMS.rBatteryBalance:=50.0+GVL_EMS.rEnergyCharge-GVL_EMS.rEnergyDischarge-GVL_EMS.rEnergyLoss-GVL_EMS.rBatteryE;
            IF GVL_EMS.rEnergyDemand>0.001 THEN GVL_EMS.rServicePct:=100.0*GVL_EMS.rEnergyServed/GVL_EMS.rEnergyDemand; END_IF;
            rAvail:=GVL_EMS.rEnergyPV+GVL_EMS.rEnergyWind+GVL_EMS.rEnergyCurtail;
            IF rAvail>0.001 THEN GVL_EMS.rRenewUtil:=100.0*(GVL_EMS.rEnergyPV+GVL_EMS.rEnergyWind)/rAvail; ELSE GVL_EMS.rRenewUtil:=0.0; END_IF;
            GVL_EMS.xUnderServed:=GVL_EMS.rUnserved>0.001; GVL_EMS.xCriticalShort:=GVL_EMS.rUnservedCrit>0.001; GVL_EMS.xCurtail:=GVL_EMS.rCurtail>0.001;
            GVL_EMS.xBalanceAlarm:=(ABS(GVL_EMS.rBalance)>0.001) OR (ABS(GVL_EMS.rEnergyBalance)>0.001) OR (ABS(GVL_EMS.rBatteryBalance)>0.001);
            GVL_EMS.iAlarmCode:=0;
            IF GVL_EMS.xBalanceAlarm THEN GVL_EMS.iAlarmCode:=90;
            ELSIF GVL_EMS.xCriticalShort THEN GVL_EMS.iAlarmCode:=30;
            ELSIF GVL_EMS.xUnderServed THEN GVL_EMS.iAlarmCode:=20;
            ELSIF GVL_EMS.xCurtail THEN GVL_EMS.iAlarmCode:=40;
            END_IF;
            k:=GVL_EMS.iSampleCount;
            GVL_EMS.aHistory[k].iMinute:=GVL_EMS.iMinute;
            GVL_EMS.aHistory[k].rPV:=GVL_EMS.rPV; GVL_EMS.aHistory[k].rWind:=GVL_EMS.rWind; GVL_EMS.aHistory[k].rDiesel:=GVL_EMS.rDiesel;
            GVL_EMS.aHistory[k].rImport:=GVL_EMS.rImport; GVL_EMS.aHistory[k].rExport:=GVL_EMS.rExport; GVL_EMS.aHistory[k].rCharge:=GVL_EMS.rCharge; GVL_EMS.aHistory[k].rDischarge:=GVL_EMS.rDischarge;
            GVL_EMS.aHistory[k].rSOC:=GVL_EMS.rSOC; GVL_EMS.aHistory[k].rDemand:=GVL_EMS.rDemand; GVL_EMS.aHistory[k].rServed:=GVL_EMS.rServed; GVL_EMS.aHistory[k].rUnserved:=GVL_EMS.rUnserved;
            GVL_EMS.aHistory[k].rCurtail:=GVL_EMS.rCurtail; GVL_EMS.aHistory[k].rDump:=GVL_EMS.rDump; GVL_EMS.aHistory[k].rBalance:=GVL_EMS.rBalance;
            GVL_EMS.aHistory[k].iAlarm:=GVL_EMS.iAlarmCode;
            GVL_EMS.iSampleCount:=GVL_EMS.iSampleCount+1; GVL_EMS.iMinute:=GVL_EMS.iMinute+1;
            IF GVL_EMS.iSampleCount=1440 THEN GVL_EMS.xComplete:=TRUE; GVL_EMS.xHistoryFull:=TRUE; GVL_EMS.xRunning:=FALSE; END_IF;
        END_IF;
    END_IF;
END_IF;
(* Bounded source event history records both state changes and active fault combinations. *)
GVL_EMS.iFaultMask:=0;
IF GVL_EMS.xPVFault THEN GVL_EMS.iFaultMask:=GVL_EMS.iFaultMask OR DWORD#1; END_IF;
IF GVL_EMS.xWindFault THEN GVL_EMS.iFaultMask:=GVL_EMS.iFaultMask OR DWORD#2; END_IF;
IF GVL_EMS.xBESSFault THEN GVL_EMS.iFaultMask:=GVL_EMS.iFaultMask OR DWORD#4; END_IF;
IF GVL_EMS.xDieselFault THEN GVL_EMS.iFaultMask:=GVL_EMS.iFaultMask OR DWORD#8; END_IF;
IF GVL_EMS.xGridFault THEN GVL_EMS.iFaultMask:=GVL_EMS.iFaultMask OR DWORD#16; END_IF;
IF GVL_EMS.xIsland THEN GVL_EMS.iFaultMask:=GVL_EMS.iFaultMask OR DWORD#32; END_IF;
IF GVL_EMS.xDynamicInvalid THEN GVL_EMS.iFaultMask:=GVL_EMS.iFaultMask OR DWORD#64; END_IF;
IF NOT riseReset AND ((GVL_EMS.iAlarmCode<>iLastCode) OR (GVL_EMS.iFaultMask<>dwOldMask)) THEN
    IF GVL_EMS.iEventCount<128 THEN
        GVL_EMS.aEvents[GVL_EMS.iEventCount].iMinute:=GVL_EMS.iMinute;
        GVL_EMS.aEvents[GVL_EMS.iEventCount].iCode:=GVL_EMS.iAlarmCode;
        GVL_EMS.aEvents[GVL_EMS.iEventCount].dwFaultMask:=GVL_EMS.iFaultMask;
        GVL_EMS.iEventCount:=GVL_EMS.iEventCount+1;
    ELSE GVL_EMS.xEventOverflow:=TRUE;
    END_IF;
    IF GVL_EMS.iAlarmCode<>0 THEN GVL_EMS.iAlarmEvents:=GVL_EMS.iAlarmEvents+1; GVL_EMS.iLastAlarm:=GVL_EMS.iAlarmCode; END_IF;
    iLastCode:=GVL_EMS.iAlarmCode; dwOldMask:=GVL_EMS.iFaultMask;
END_IF;
(* Separate fixed-step numerical trial, not physical frequency/voltage or real grid synchronization. *)
IF riseReset OR riseDynReset THEN
    GVL_EMS.xDynamicInvalid:=FALSE; GVL_EMS.xDynamicEnable:=FALSE;
ELSIF GVL_EMS.xDynamicEnable AND NOT ((ABS(GVL_EMS.rDistF)<=3.0) AND (ABS(GVL_EMS.rDistV)<=3.0)) THEN
    GVL_EMS.xDynamicInvalid:=TRUE; GVL_EMS.xDynamicEnable:=FALSE;
ELSIF GVL_EMS.xDynamicInvalid THEN
    GVL_EMS.xDynamicEnable:=FALSE;
END_IF;
piF(xEnable:=GVL_EMS.xDynamicEnable AND NOT GVL_EMS.xStop,xReset:=riseReset OR riseDynReset,rDist:=GVL_EMS.rDistF,rTau:=2.0,rGain:=1.0,rKP:=0.5,rTN:=2.0);
piV(xEnable:=GVL_EMS.xDynamicEnable AND NOT GVL_EMS.xStop,xReset:=riseReset OR riseDynReset,rDist:=GVL_EMS.rDistV,rTau:=1.0,rGain:=0.1,rKP:=5.0,rTN:=1.0);
GVL_EMS.rFreq:=50.0+piF.rDelta; GVL_EMS.rVolt:=1.0+piV.rDelta; GVL_EMS.rCorrectionF:=piF.rCorrection; GVL_EMS.rCorrectionV:=piV.rCorrection;
GVL_EMS.rIntF:=piF.rIntegral; GVL_EMS.rIntV:=piV.rIntegral; GVL_EMS.xLimitF:=piF.xLimited; GVL_EMS.xLimitV:=piV.xLimited;
IF riseReset OR riseDynReset OR NOT GVL_EMS.xDynamicEnable THEN GVL_EMS.iDynSamples:=0;
ELSIF NOT GVL_EMS.xStop THEN GVL_EMS.iDynSamples:=GVL_EMS.iDynSamples+1; END_IF;



(* Consume HMI one-shot requests; no automatic restart on STOP release. *)
GVL_EMS.xStart:=FALSE; GVL_EMS.xStop:=FALSE; GVL_EMS.xReset:=FALSE; GVL_EMS.xStep:=FALSE; GVL_EMS.xDynamicReset:=FALSE;
