rCharge := 0.0; rDischarge := 0.0; rLoss := 0.0;
rCapCharge := 0.0; rCapDischarge := 0.0;
rNext := rE;
xConflict := (rRequestCharge > 0.0) AND (rRequestDischarge > 0.0);
xInvalid := (rE < 20.0) OR (rE > 90.0) OR (rDt <= 0.0) OR (rDt > 1.0) OR (rRequestCharge < 0.0) OR (rRequestDischarge < 0.0);
IF xAvailable AND NOT xInvalid THEN
    rCapCharge := MIN(40.0,MAX(0.0,(90.0-rE)/(0.95*rDt)));
    rCapDischarge := MIN(40.0,MAX(0.0,(rE-20.0)*0.95/rDt));
    IF NOT xConflict THEN
        rCharge := MIN(rCapCharge,rRequestCharge);
        rDischarge := MIN(rCapDischarge,rRequestDischarge);
        rNext := rE + (rCharge*0.95-rDischarge/0.95)*rDt;
        (* Numerical tolerance only, cap was enforced before energy integration. *)
        rNext := LIMIT(20.0,rNext,90.0);
        rLoss := ((1.0-0.95)*rCharge+(1.0/0.95-1.0)*rDischarge)*rDt;
    END_IF;
END_IF;
