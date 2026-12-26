xInvalid := NOT ((rSpeed >= 0.0) AND (rSpeed <= 60.0));
rPower := 0.0;
IF xAvailable AND NOT xInvalid THEN
    IF (rSpeed >= 12.0) AND (rSpeed < 25.0) THEN
        rPower := 50.0;
    ELSIF (rSpeed >= 3.0) AND (rSpeed < 12.0) THEN
        rPower := 50.0*(rSpeed*rSpeed*rSpeed-27.0)/1701.0;
    END_IF;
END_IF;

