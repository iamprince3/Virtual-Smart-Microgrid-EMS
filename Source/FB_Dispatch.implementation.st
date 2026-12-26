rDemand := rCrit+rPriority+rFlex;
rRenew := rPVIn+rWindIn;
rGridCap := 0.0;
IF xGrid THEN rGridCap := 100.0; END_IF;
(* Read physically constrained discharge capacity before generator request. *)
bat(rE:=rE,rDt:=1.0/60.0,rRequestCharge:=0.0,rRequestDischarge:=0.0,xAvailable:=xBAT);
rCapD := bat.rCapDischarge;
rDieselTarget := MAX(0.0,rDemand-rRenew-rCapD-rGridCap);
diesel(xReset:=xReset,xAvailable:=xDiesel,rRequest:=rDieselTarget);
rDieselActual := diesel.rActual; iDieselState:=diesel.iState;
rDieselTarget := diesel.rTarget;
rImport:=0.0; rExport:=0.0; rCharge:=0.0; rDischarge:=0.0; rCurtail:=0.0; rDump:=0.0;
rTotal := rRenew+rDieselActual;
IF rTotal < rDemand THEN
    rDef := rDemand-rTotal;
    bat(rE:=rE,rDt:=1.0/60.0,rRequestCharge:=0.0,rRequestDischarge:=rDef,xAvailable:=xBAT);
    rDischarge:=bat.rDischarge;
    rImport:=MIN(rGridCap,MAX(0.0,rDef-rDischarge));
    rTotal:=rTotal+rDischarge+rImport;
ELSE
    rSurplus := rTotal-rDemand;
    bat(rE:=rE,rDt:=1.0/60.0,rRequestCharge:=rSurplus,rRequestDischarge:=0.0,xAvailable:=xBAT);
    rCharge:=bat.rCharge;
    rSurplus:=MAX(0.0,rSurplus-rCharge);
    IF xGrid THEN rExport:=MIN(50.0,rSurplus); END_IF;
    rSurplus:=MAX(0.0,rSurplus-rExport);
    rCurtail:=MIN(rRenew,rSurplus);
    rDump:=MAX(0.0,rSurplus-rCurtail);
END_IF;
rNextE:=bat.rNext; rLoss:=bat.rLoss;
(* Curtail wind first, then PV. Explicit renewable curtailment separate from diesel spill. *)
rCurWind:=MIN(rWindIn,rCurtail); rCurPV:=rCurtail-rCurWind;
rPVUsed:=rPVIn-rCurPV; rWindUsed:=rWindIn-rCurWind;
rRemaining:=MAX(0.0,rPVUsed+rWindUsed+rDieselActual+rImport+rDischarge-rCharge-rExport-rDump);
rServedCrit:=MIN(rCrit,rRemaining); rRemaining:=rRemaining-rServedCrit;
rServedPriority:=MIN(rPriority,rRemaining); rRemaining:=rRemaining-rServedPriority;
rServedFlex:=MIN(rFlex,rRemaining);
rServed:=rServedCrit+rServedPriority+rServedFlex;
rUnserved:=MAX(0.0,rDemand-rServed);
rUnservedCrit:=MAX(0.0,rCrit-rServedCrit);
rBalance:=rPVUsed+rWindUsed+rDieselActual+rImport+rDischarge-rServed-rCharge-rExport-rDump;
