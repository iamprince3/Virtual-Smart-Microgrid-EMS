rTarget := LIMIT(0.0,rRequest,80.0);
IF xReset OR NOT xAvailable THEN
    rActual := 0.0; iState := 0;
ELSE
    CASE iState OF
    0:
        rActual := 0.0;
        IF rTarget > 0.001 THEN iState := 1; END_IF;
    1:
        IF rTarget > 0.001 THEN
            iState := 2; rActual := MIN(10.0,rTarget);
        ELSE
            iState := 0; rActual := 0.0;
        END_IF;
    2:
        rActual := MAX(0.0,rActual + LIMIT(-10.0,rTarget-rActual,10.0));
        IF (rActual < 0.001) AND (rTarget < 0.001) THEN rActual:=0.0; iState:=0; END_IF;
    ELSE
        rActual := 0.0; iState := 0;
    END_CASE;
END_IF;
