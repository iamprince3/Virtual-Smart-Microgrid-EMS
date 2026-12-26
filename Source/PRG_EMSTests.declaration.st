PROGRAM PRG_EMSTests
VAR
    pv : FB_PV;
    wt : FB_Wind;
    b : FB_Battery;
    d : FB_Diesel;
    dispatch : FB_Dispatch;
    pi : FB_VirtualPI;
    oldRun : BOOL;
    i : INT;
    rMax,rPrior,rOldIntegral : LREAL;
END_VAR
