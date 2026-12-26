{attribute 'qualified_only'}
VAR_GLOBAL
    (* Operator commands: native isolated software simulation only. *)
    xStart, xStop, xReset, xStep, xPause : BOOL;
    xManualScenario : BOOL;
    xIsland, xPVFault, xWindFault, xBESSFault, xDieselFault, xGridFault : BOOL;
    xDynamicEnable, xDynamicReset, xDynamicInvalid : BOOL;
    rIrradiance : LREAL := 800.0;
    rCellTemp : LREAL := 45.0;
    rWindSpeed : LREAL := 8.0;
    rCritDemand : LREAL := 30.0;
    rPriorityDemand : LREAL := 25.0;
    rFlexDemand : LREAL := 15.0;
    rDistF, rDistV : LREAL;
    xRunning, xPaused, xComplete, xInvalid, xHistoryFull : BOOL;
    xPVAvailable, xWindAvailable, xBESSAvailable, xDieselAvailable, xGridAvailable : BOOL;
    xUnderServed, xCriticalShort, xCurtail, xBalanceAlarm, xLimitF, xLimitV : BOOL;
    iMinute : INT;
    iAlarmCode, iAlarmEvents, iLastAlarm, iEventCount : INT;
    iSampleCount : INT;
    iFaultMask : DWORD;
    rHour : LREAL;
    rPV, rWind, rDiesel, rDieselTarget, rImport, rExport, rCharge, rDischarge : LREAL;
    rSOC : LREAL := 50.0;
    rBatteryE : LREAL := 50.0;
    rDemand, rServed, rUnserved, rServedCrit, rServedPriority, rServedFlex, rUnservedCrit : LREAL;
    rCurtail, rDump, rBalance, rMaxResidual : LREAL;
    rEnergyPV, rEnergyWind, rEnergyDiesel, rEnergyImport, rEnergyExport, rEnergyCharge, rEnergyDischarge : LREAL;
    rEnergyServed, rEnergyUnserved, rEnergyUnservedCrit, rEnergyCurtail, rEnergyDump, rEnergyLoss, rEnergyDemand : LREAL;
    rEnergyBalance, rBatteryBalance, rServicePct, rRenewUtil : LREAL;
    rFreq : LREAL := 50.0;
    rVolt : LREAL := 1.0;
    rCorrectionF, rCorrectionV, rIntF, rIntV : LREAL;
    iDynSamples : DINT;
    aHistory : ARRAY[0..1439] OF ST_EMSSample;
    aEvents : ARRAY[0..127] OF ST_EMSEvent;
    xEventOverflow : BOOL;
END_VAR

