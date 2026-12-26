xInvalid := (rTau < 0.1) OR (rTN <= 0.0) OR (rKP < 0.0) OR (ABS(rDist)>3.0);
IF xReset OR NOT xEnable OR xInvalid THEN
    rDelta := 0.0; rCorrection := 0.0; rIntegral := 0.0; xLimited := FALSE;
ELSE
    rErr := -rDelta;
    rCandidate := rIntegral + (rKP/rTN)*0.1*rErr;
    rRaw := rKP*rErr+rCandidate;
    IF ((rRaw<=1.0) AND (rRaw>=-1.0)) OR ((rRaw>1.0) AND (rErr<0.0)) OR ((rRaw < -1.0) AND (rErr>0.0)) THEN
        rIntegral := rCandidate;
    END_IF;
    rRaw := rKP*rErr+rIntegral;
    rCorrection := LIMIT(-1.0,rRaw,1.0);
    xLimited := ABS(rRaw)>=1.0;
    rDelta := rDelta + (0.1/rTau)*(-rDelta+rGain*(rCorrection-rDist));
END_IF;
