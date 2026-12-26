FUNCTION_BLOCK FB_Battery
VAR_INPUT
    rE,rDt,rRequestCharge,rRequestDischarge : LREAL;
    xAvailable : BOOL;
END_VAR
VAR_OUTPUT
    rCharge,rDischarge,rNext,rLoss,rCapCharge,rCapDischarge : LREAL;
    xConflict,xInvalid : BOOL;
END_VAR
