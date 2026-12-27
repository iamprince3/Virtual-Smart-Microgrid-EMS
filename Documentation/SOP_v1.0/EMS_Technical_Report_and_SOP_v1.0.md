Deterministic renewable dispatch and separate numerical voltage/frequency trials

# Virtual Smart Microgrid | Energy Management System
## Technical Report and Standard Operating Procedure
Deterministic renewable dispatch and separate numerical voltage/frequency trials
| Project metadata | Detail |
| --- | --- |
| Author / role | Prince Kumar, B.Tech Electrical Engineering |
| Institution | Sandip University, Nashik |
| Document | v1.0 \| 27 December 2026 |
| Software | CODESYS V3.5 SP22 Patch 5 |
| Target | Control Win V3 x64 3.5.22.50 virtual descriptor |
| Task | 100 ms cyclic MainTask; one model minute per energy step |
| GitHub | https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS |
| LinkedIn | Profile: linkedin.com/in/prince-kumar782/; project entry link: [pending] |

<div style="background:#FEF2F2;border-left:4px solid #D32F2F;padding:10px">SCOPE: Software-only isolated simulation. No physical PLC, plant, certified safety or industrial deployment. Original native evidence is quoted; this document build does not rerun CODESYS.</div>

Source snapshot commit: b3d4f825e53f6419c35a06de5bd478ed52147cd9


## 2. Executive summary

### Problem statement

A hybrid virtual energy system needs repeatable dispatch, bounded battery energy and transparent priority allocation under changes in renewable supply and modeled demand.

### Engineering solution

Six native ST blocks model PV, wind, battery, virtual diesel, dispatch, and separate synthetic PI regulation. PRG_EMS records balanced energy/history outputs; PRG_EMSTests provides native assertions.

### Recorded outcomes

| Evidence | Recorded result |
| --- | --- |
| Compilation | Original repaired native build 0 errors, 0 warnings |
| Native test results | 46/46 PASS, 0 failed; 506.123 s elapsed |
| History | 1,440 native records; repeatability, balance and SOC checks |
| Native power model | 100 kWh BESS, 20–90 kWh operating bounds |
| Native GUI evidence | Three genuine screenshots; START interaction observed |
| 33-sec media | Accelerated replay of actual native rows, not live continuous footage |

<div style="background:#F0FDF4;border-left:4px solid #2E7D32;padding:10px">Verified historical evidence: acceptance records and genuine repository screenshots. No claim of independent new native runtime execution.</div>

Evidence and source: https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS


## 3. Software & PC environment prerequisites

| Requirement | Version / setting | Commissioning note |
| --- | --- | --- |
| CODESYS | V3.5 SP22 Patch 5 | Official IDE |
| Virtual device | Control Win V3 x64 3.5.22.50 | Descriptor 4097, 0000 000a |
| Installed components | Standard IEC, Visualization and Trace | Use native import and resolve installed dependencies |
| Physical protocols | None | No hardware, inverter, grid or IO modules |
| PG/PC interface | Not applicable | Built-in Simulation only; no GSD/EDS/PLC IP |

### Restore boundary

Public source/export edition. Exact native opaque .project and vendor .projectarchive are private. Fresh public-source import/compile/run not independently verified.

<div style="background:#EFF6FF;border-left:4px solid #1D4ED8;padding:10px">Keep the original native files, exported source and logs immutable. Work only in a disposable clone or separate project directory. Confirm source hash and IDE compatibility before simulation.</div>

### PC network / PG-PC interface

Native CODESYS Simulation is not a physical download target. Do not assign a plant IP, scan industrial gateways, connect a real controller or import GSD/EDS for this software-only project. Any later hardware implementation requires a new independently reviewed design.


## 4. System architecture & BOM

**Conceptual architecture:** Synthetic weather + demand → FB_PV / FB_Wind → FB_Dispatch: battery / diesel / grid → PRG_EMS ledger + bounded history → Native HMI / Trace configuration

| Component | Model | Specification | Qty |
| --- | --- | --- | --- |
| Development workstation | Windows compatible | Native CODESYS IDE | 1 |
| Virtual PLC | Control Win x64 descriptor | 100 ms task | 1 |
| PV / wind plant | Synthetic models | 60 kW PV DC/55 kW AC; wind rated 50 kW | 1 each |
| BESS | Synthetic 100 kWh | 20–90 kWh bounds, 40 kW caps | 1 |
| Diesel / grid | Virtual models | 80 kW diesel; import 100 kW/export 50 kW | 1 each |
| Visualization | Five VISU screens | Main, Energy, Quality, Scenario, Diagnostics | 5 |

### Communication topology

Local workstation → native CODESYS IDE → built-in virtual application → native HMI / telemetry. No external plant IP or physical bus; no external network dependency.


## 5. I/O allocation & tag table

All listed addresses are symbolic variables in GVL_EMS.st. Physical %I, %Q and %M addresses are N/A; there is no physical I/O mapping.

| Address | Actual tag(s) | IEC type | Function |
| --- | --- | --- | --- |
| Unmapped | xStart,xStop,xReset,xStep,xPause | BOOL | Native operator request flags |
| Unmapped | xManualScenario,xIsland | BOOL | Synthetic scenario selection |
| Unmapped | xPVFault,xWindFault,xBESSFault,xDieselFault,xGridFault | BOOL | Virtual source fault fixtures |
| Unmapped | rIrradiance,rCellTemp,rWindSpeed | LREAL | Synthetic weather inputs |
| Unmapped | rCritDemand,rPriorityDemand,rFlexDemand | LREAL | Synthetic load category kW |
| Unmapped | rPV,rWind,rDiesel,rImport,rExport | LREAL | Synthetic source/bus power kW |
| Unmapped | rCharge,rDischarge,rSOC,rBatteryE | LREAL | Battery kW, percent, kWh |
| Unmapped | iMinute,iAlarmCode,iSampleCount | INT | Logical time, alarm and history count |
| Unmapped | rBalance,rBatteryBalance,rEnergyBalance | LREAL | Balance residuals |
| Unmapped | aHistory,aEvents | ARRAY[0..1439] OF ST_EMSSample / ARRAY[0..127] OF ST_EMSEvent | Native memory ledger and events |

<div style="background:#FEF2F2;border-left:4px solid #D32F2F;padding:10px">The I/O table is not a wiring schedule. Do not map these virtual symbols to live outputs or protection circuits.</div>


## 6. Control philosophy & sequence of operations

| Mode / command | Actual semantics |
| --- | --- |
| Automatic scenario | START advances synthetic weather/demand and energy samples. |
| Manual scenario / step | xManualScenario chooses entered model inputs; STEP advances one logical model minute. |
| Diagnostics / maintenance | No separate maintenance selector. Dedicated PRG_EMSTests flag defaults off; separate disturbance/PI trials not real grid control. |
| STOP / RESET / PAUSE | STOP freezes ledger; reset initializes fresh dataset without automatic restart or clearing virtual faults; pause holds model progression. |

### Sequence

1. RESET to initialize ledger; verify source fault fixtures and default stopped state.

2. Choose scenario or manual synthetic inputs; use START or STEP.

3. Validate inputs; derive available PV/wind and source statuses.

4. Dispatch using limits and priorities, guard against conflicting battery charge/discharge.

5. Apply renewable usage, battery/diesel/grid power allowances, priority load service.

6. Integrate energy and SOC at one model minute; check independent bus/battery balances.

7. Record bounded history/events, update HMI; STOP on demand or invalid input.

### GitHub Mermaid flowchart (source code)

~~~mermaid
flowchart TD
 A[Reset synthetic scenario] --> B[Weather and demand]
 B --> C{Valid inputs?}
 C -->|No| F[Alarm 10 / stop]
 C -->|Yes| D[Renewable / battery / diesel / grid dispatch]
 D --> E[Priority load service]
 E --> G[Energy and SOC ledger]
 G --> H[Bounded native history / HMI]
 H --> B
~~~


## 7. PLC program structure & calculations

Native IEC 61131-3 object hierarchy. OB/FC/FB/DB and Siemens SCL addresses are not applicable to this CODESYS project. The primary language is actual Structured Text, not Ladder Diagram.

| Object | Type | Responsibility |
| --- | --- | --- |
| GVL_EMS / GVL_EMSTest | Global variables | Operator, telemetry and test data |
| ST_EMSSample / ST_EMSEvent | DUT | History and event structures |
| FB_PV, FB_Wind | FB / ST | Synthetic generation |
| FB_Battery, FB_Diesel | FB / ST | Energy/SOC caps and virtual ramp |
| FB_Dispatch | FB / ST | Priority load allocation and source limits |
| FB_VirtualPI | FB / ST | Separate frequency/voltage trial |
| PRG_EMS / PRG_EMSTests | PROGRAM / ST | Flow and ledger; explicit harness |
| MainTask | Cyclic 100 ms | Calls both programs; test defaults off |

### Engineering model

PV AC kW=min(55,max(0,0.96×60×G/1000×(1−0.004(Tcell−25)))); wind curve 0 for v<3 or v≥25; 50(v³−27)/1701 for 3≤v<12; 50 kW for 12≤v<25.

BESS charge cap=min(40,(90−E)/(0.95Δt)); discharge cap=min(40,(E−20)×0.95/Δt). E_next=E+(0.95Pcharge−Pdischarge/0.95)Δt, Δt=1/60 h.

Bus: used PV+wind+diesel+import+discharge=served+charge+export+dump. Demand=served+unserved. Battery ledger separately tracks losses.

Separate PI: e=−δ, I_candidate=I+(Kp/Tn)Δt×e; output clamped [−1,1]; conditional integration. δ_next=δ+Δt/τ(−δ+gain(u−d)). These are synthetic trials, not actual frequency/voltage dynamics.

### Timing and counters

100 ms cyclic MainTask; one model minute per energy step. Timing is software-cycle or logical-model based. Counters and HMI telemetry use actual named globals; no real sensor or motor timing claim.


## 8. Key logic excerpts & explanation

~~~st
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
~~~

Exact excerpt: Source/FB_Battery.implementation.st (lines 6–16). Energy caps are calculated before integration; simultaneous charge/discharge requests are rejected, and numerical limit is a tolerance guard. Native source does not implement calibrated converter physics or electrical protection.

![Actual native FB_Battery ST editor.](https://raw.githubusercontent.com/iamprince3/Virtual-Smart-Microgrid-EMS/main/Screenshots/01_Battery_FB_Native.png)


## 9. Safety interlocks & alarm troubleshooting

<div style="background:#FEF2F2;border-left:4px solid #D32F2F;padding:10px">Virtual STOP and alarm logic are software controls, not a safety PLC, physical E-Stop, SIL/PL function or electrical protection. Do not use on real equipment.</div>

| Code | Trigger / meaning | Cause / documented disposition | Operator action |
| --- | --- | --- | --- |
| 10 | Invalid virtual input | Out of modeled domain | Correct input, reset fresh scenario, START only after check |
| 20 | Unserved demand | Virtual supply inadequate | Review source availability/demand; resolve fixture and rerun |
| 30 | Unserved critical demand | Priority shortfall | Investigate available sources and load allocation; do not treat as physical protection |
| 40 | Curtailment | Available renewable exceeds used/allowed power | Review modeled demand, charge and export allowance |
| 90 | Balance inconsistency | Synthetic ledger invariant violated | STOP, review source and sample balance; reset after correction |

Final native Alarm Manager not claimed: initial candidate generated-enum conflict was removed. Native alarm tags and bounded event records remain; no verified persisted GUI alarm history.


## 10. New PC commissioning SOP

1. Clone public source and verify SHA256SUMS.txt; preserve original private native archive.

2. Create standard CODESYS ST project with Control Win x64 3.5.22.50 descriptor 4097 / 0000 000a.

3. Import Source/Native_EMS_Core.plcopen.xml or create 6 FBs, 2 programs, 2 DUTs and 2 GVLs from 20 exact ST files.

4. Set MainTask at 100 ms calling PRG_EMS and PRG_EMSTests only. Disable test flag by default.

5. Resolve official installed libraries; import actual HMI/Trace exports if compatible and set VISU_Main start screen. Validate variable bindings.

6. Build offline; original verified build 0/0, fresh source restore not proven. Inspect errors before running.

7. Confirm Online > Simulation. Login to isolated built-in simulator, never scan/select real grid, PLC or fieldbus.

8. Open VISU_Main; RESET then START or STEP. Check sample count, SOC, served energy, alarm code and ledger.

9. STOP and logout; save fresh verification separately. If using native CODESYS script, adapt only a disposable copy, because it rewrites evidence logs.

<div style="background:#F0FDF4;border-left:4px solid #2E7D32;padding:10px">Signoff only after new machine build and simulator results are actually obtained. Historical pass counts are not proof of a new PC restore.</div>

### Commissioning record (complete during execution)

| Check | New computer evidence |
| --- | --- |
| File / checksum | Pending new restore |
| IDE and device descriptor | Pending |
| Actual compile result | Pending |
| Simulation confirmed | Pending |
| STOP / logout confirmed | Pending |


## 11. Troubleshooting log & lessons learned

Historical issues are identified where documented. Other rows are operator troubleshooting guidance, not invented incident history.

| Issue | Cause or observed boundary | Corrective action |
| --- | --- | --- |
| Native Alarm Manager ambiguity | Observed compiler issue | Candidate removed in final build; use native flags and bounded custom event history. |
| Reset leaves fault fixture | Designed behavior | Clear intended fault inputs deliberately; reset and then START. |
| History full | Fixed array 1,440 samples | Save evidence; reset invalidates old index/count. Do not claim SQL persistence. |
| Balance residual / invalid input | Alarm codes 90/10 | Stop, inspect synthetic inputs and ledger; fix invalid range before restart. |
| WebVisu / Trace claims | Configuration only | Freshly test native GUI; WebVisu delivery and Trace acquisition not demonstrated. |
| Reconstruction issue | Exact opaque project not public | Use source/import instructions; obtain owner-only original native backup when authorized. |

### Lessons learned

Keep engineering calculations, virtual commands and measured-by-model telemetry separate. Capture native UI images with actual tags and maintain exact source hashes. Do not count compiled visualization configuration as observed UI/runtime performance. Preserve initial failed attempts separately from final acceptance.


## 12. HMI screenshots & final conclusion

![Actual running native HMI: minute 8, 44.39% SOC, 70 kW served, alarm 0.](https://raw.githubusercontent.com/iamprince3/Virtual-Smart-Microgrid-EMS/main/Screenshots/03_VISU_Main_Live_NATIVE.png)

Conclusion: Six native ST blocks model PV, wind, battery, virtual diesel, dispatch, and separate synthetic PI regulation. PRG_EMS records balanced energy/history outputs; PRG_EMSTests provides native assertions.

<div style="background:#F0FDF4;border-left:4px solid #2E7D32;padding:10px">Historical simulator results above are recorded evidence, not physical commissioning. Public source/export edition. Exact native opaque .project and vendor .projectarchive are private. Fresh public-source import/compile/run not independently verified.</div>

### Scalability / next stage

Validate clean source restoration, independent GUI interactions and Trace acquisition; investigate calibrated inverter/grid models in a separately scoped simulation before any connection or protection design.

![Offline native HMI editor; design evidence, not a live view.](https://raw.githubusercontent.com/iamprince3/Virtual-Smart-Microgrid-EMS/main/Screenshots/02_VISU_Main_Engineering_Design.png)

### Source and supporting evidence

Repository snapshot: b3d4f825e53f6419c35a06de5bd478ed52147cd9. The hyperlinks below point to the original source evidence.

[Source: README.md](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/b3d4f825e53f6419c35a06de5bd478ed52147cd9/README.md)

[Source: Tests/Native_Functional_Tests.json](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/b3d4f825e53f6419c35a06de5bd478ed52147cd9/Tests/Native_Functional_Tests.json)

[Source: Tests/Native_24h_History.csv](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/b3d4f825e53f6419c35a06de5bd478ed52147cd9/Tests/Native_24h_History.csv)

[Source: Native_Repair.log](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/b3d4f825e53f6419c35a06de5bd478ed52147cd9/Native_Repair.log)

[Source: Documentation/Expanded/EMS_Expanded_Technical_Report.pdf](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/b3d4f825e53f6419c35a06de5bd478ed52147cd9/Documentation/Expanded/EMS_Expanded_Technical_Report.pdf)

[Source: Documentation/Expanded/EMS_Engineering_Presentation.pptx](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/b3d4f825e53f6419c35a06de5bd478ed52147cd9/Documentation/Expanded/EMS_Engineering_Presentation.pptx)

[Source: Documentation/Expanded/EMS_Actual_PLC_Telemetry_Replay_33s.mp4](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/b3d4f825e53f6419c35a06de5bd478ed52147cd9/Documentation/Expanded/EMS_Actual_PLC_Telemetry_Replay_33s.mp4)

## Appendix A. Native acceptance records

Rows transcribed from Tests/Native_Functional_Tests.json. Long fields excerpted and marked; consult the original JSON for complete observations. These historical results were not repeated in this document generation.

| ID | Expected / test | Observed (excerpt) | Status |
| --- | --- | --- | --- |
| U01 | PV dark | LREAL#0 | PASS |
| U02 | PV 800 W/m2 45 C | LREAL#42.393599999999992 | PASS |
| U03 | PV capped | LREAL#55 | PASS |
| U04 | PV fault zero | LREAL#0 | PASS |
| U05 | Wind below cut-in | LREAL#0 | PASS |
| U06 | Wind 8 m/s | LREAL#14.256319811875368 | PASS |
| U07 | Wind rated and 24m/s | LREAL#50 | PASS |
| U08 | Wind cut-out | LREAL#0 | PASS |
| U09 | Invalid sensor input | LREAL#0 | PASS |
| U10 | Battery charge energy/loss | LREAL#59.5 | PASS |
| U11 | Battery discharge energy/loss | LREAL#39.473684210526315 | PASS |
| U12 | Battery SOC upper limit | LREAL#6.3157894736838527 | PASS |
| U13 | Battery reserve limit | LREAL#5.700000000000081 | PASS |
| U14 | Conflicting battery command rejected | LREAL#50 | PASS |
| U15 | Diesel startup delay | LREAL#0 | PASS |
| U16 | Diesel ramp | LREAL#20 | PASS |
| U17 | Diesel fault | LREAL#0 | PASS |
| U18 | Surplus charge/export/curtail | LREAL#15 | PASS |
| U19 | Island priority allocation | LREAL#30 | PASS |
| U20 | PI equilibrium | LREAL#0 | PASS |
| U21 | PI F disturbance recovery | LREAL#-1.7872055015123303E-07 | PASS |
| U22 | PI V disturbance recovery | LREAL#-2.1049093104225429E-12 | PASS |
| U23 | PI saturation anti-windup | LREAL#1 | PASS |
| U24 | PI disabled reset | LREAL#0 | PASS |
| T01 | Reset stopped, SOC50%, samples zero | (False, 50.0, 0.0) | PASS |
| T02 | Held STEP advances one, repeat edge adds one | (1.0, 2.0) | PASS |
| T03 | STOP freezes ledger; releasing STOP does not restart | (9.0, 9.0, 9.0) | PASS |
| T04 | Pause freezes; STEP while paused advances exactly 1 | (12.0, 12.0, 13.0) | PASS |
| T05 | Integrated PV 42.3936, wind14.2563, battery covers remaining [kW] | [42.393599999999992, 14.256319811875368, 13.350080188124636, 0.0, 0.0] | PASS |
| T06 | PV fault output zero and event recorded | (0.0, 1.0, 1.0) | PASS |
| T07 | Invalid synthetic data rejects sample, alarm10, no ledger change | (True, 0.0, 10.0) | PASS |
| T08 | 105kW surplus: charge40, export50, curtail15, balance zero | [40.0, 50.0, 15.0, 0.0] | PASS |
| T09 | Island import/export zero, critical first, no unrecorded shortage | [0.0, 0.0, 30.0, 25.0, 1.649919811875364, 13.350080188124636, 0.0] | PASS |
| T10 | Diesel actual 0,10,20 kW under startup/ramp | (0.0, 10.0, 20.0) | PASS |
| T11 | Diesel fault removes actual output, critical shortage recorded | (0.0, 50.0, 30.0) | PASS |
| T12 | Separate PI clocks, no disturbance equilibrium | (50.0, 1.0, 11.0, 0.0) | PASS |
| T13 | Live F and V respond to normalized step (bounded magnitude, nonzero correction) | (0.10063236078772064, 0.010134014537024671, [87.0, 49.937663408340121, 0.99851798338121378, 0.16039672046533218, 0.19146373039893466]) | PASS |
| T14 | Disabled PI resets modeled correction and values | (50.0, 1.0, 0.0, 0.0) | PASS |
| T22 | Invalid trial locks enable; valid input alone cannot restart; explicit reset releases | (True, True, False, True) | PASS |
| T15 | Exactly 1440 samples, full history, stopped; bus/battery ledgers close | [1440.0, 362.89694190512387, 418.34215167548462, 63.377819547043018, 1339.7024433800977, 0.0, 0.0, 28.500000000000068, 2212.8193565077381, 0.0… [full JSON] | PASS |
| T16 | All 1440 native history rows in minute order and no opposing charge/import flows, SOC 20-90 | {'max_demand_residual': 0.0, 'soc_max': 49.298245614035089, 'simultaneous_flows': 0, 'out_of_bounds_soc_count': 0, 'independent_loss_kwh': 1.5… [full JSON] | PASS |
| T21 | Independent engineering reference and actual native totals agree | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.1315414711065017e-15, 0.0, 0.0, 0.0, 0.0] | PASS |
| T17 | Independent row-by-row energy sums match PLC ledger | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0] | PASS |
| T18 | History full rejects further samples without overwrite | (1440.0, 1440.0, 1439.0) | PASS |
| T19 | Repeated native day deterministic ledger and SOC | ([1440.0, 362.89694190512387, 418.34215167548462, 63.377819547043018, 1339.7024433800977, 0.0, 0.0, 28.500000000000068, 2212.8193565077381, 0.… [full JSON] | PASS |
| T20 | Bounded 128-event capacity with explicit overflow and no hidden wrap | (128.0, True) | PASS |
