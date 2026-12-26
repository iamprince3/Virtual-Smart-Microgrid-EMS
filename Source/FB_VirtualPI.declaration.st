FUNCTION_BLOCK FB_VirtualPI
VAR_INPUT
    xEnable,xReset : BOOL;
    rDist,rTau,rGain,rKP,rTN : LREAL;
END_VAR
VAR_OUTPUT
    rDelta,rCorrection,rIntegral : LREAL;
    xLimited,xInvalid : BOOL;
END_VAR
VAR
    rErr,rCandidate,rRaw : LREAL;
END_VAR
