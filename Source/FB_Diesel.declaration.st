FUNCTION_BLOCK FB_Diesel
VAR_INPUT
    xReset, xAvailable : BOOL;
    rRequest : LREAL;
END_VAR
VAR_OUTPUT
    rActual,rTarget : LREAL;
    iState : INT; (* 0 OFF, 1 modeled start delay, 2 RUN/ramp *)
END_VAR
