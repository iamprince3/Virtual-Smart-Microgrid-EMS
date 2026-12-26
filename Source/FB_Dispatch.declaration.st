FUNCTION_BLOCK FB_Dispatch
VAR_INPUT
    xReset,xBAT,xDiesel,xGrid : BOOL;
    rPVIn,rWindIn,rCrit,rPriority,rFlex,rE : LREAL;
END_VAR
VAR_OUTPUT
    rPVUsed,rWindUsed,rDieselActual,rDieselTarget,rImport,rExport,rCharge,rDischarge,rNextE,rLoss : LREAL;
    rServedCrit,rServedPriority,rServedFlex,rServed,rUnserved,rUnservedCrit,rCurtail,rDump,rBalance : LREAL;
    iDieselState : INT;
END_VAR
VAR
    bat : FB_Battery;
    diesel : FB_Diesel;
    rDemand,rRenew,rDef,rTotal,rSurplus,rRemaining,rCapD,rGridCap,rCurPV,rCurWind : LREAL;
END_VAR
