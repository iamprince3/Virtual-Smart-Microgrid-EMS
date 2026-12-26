PROGRAM PRG_EMS
VAR
    pv : FB_PV;
    wt : FB_Wind;
    disp : FB_Dispatch;
    piF,piV : FB_VirtualPI;
    oldStart,oldStep,oldReset,oldDynReset : BOOL;
    riseStart,riseStep,riseReset,riseDynReset,xTick : BOOL;
    iLastCode : INT;
    dwOldMask : DWORD;
    rG,rT,rWindInput,rCd,rPd,rFd,rLight,rCloud,rAvail : LREAL;
    k : INT;
    cDt : LREAL := 0.0166666666666666667;
    PI_CONST : LREAL := 3.14159265358979323846;
END_VAR
