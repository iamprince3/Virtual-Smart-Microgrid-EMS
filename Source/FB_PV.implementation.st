xInvalid := NOT ((rG >= 0.0) AND (rG <= 1200.0) AND (rT >= -40.0) AND (rT <= 100.0));
rPower := 0.0;
IF xAvailable AND NOT xInvalid THEN
    rPower := MIN(55.0,MAX(0.0,0.96*60.0*rG/1000.0*(1.0-0.004*(rT-25.0))));
END_IF;

