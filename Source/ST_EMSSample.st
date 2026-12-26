TYPE ST_EMSSample :
STRUCT
    iMinute : INT;
    rPV,rWind,rDiesel,rImport,rExport,rCharge,rDischarge,rSOC,rDemand,rServed,rUnserved,rCurtail,rDump,rBalance : LREAL;
    iAlarm : INT;
END_STRUCT
END_TYPE
