# VIRTUAL SMART MICROGRID — ENERGY MANAGEMENT SYSTEM
**Prince Kumar • Electrical Engineering • Sandip University, Nashik**

Independent IEC 61131-3 Structured Text software-only engineering simulation. Native CODESYS application with deterministic renewable energy models, battery energy/SOC limits, virtual diesel start/ramp, virtual grid import/export limits, priority allocation and separate model frequency/voltage PI trials.

## Actual screenshot evidence

Original native CODESYS online HMI screenshot during the isolated running model. At minute 8 it shows 44.39% SOC and 70 kW served. All inputs and ratings are synthetic; no physical plant or grid connection.

[![Actual running native EMS control room — genuine screenshot](Screenshots/03_VISU_Main_Live_NATIVE.png)](Screenshots/03_VISU_Main_Live_NATIVE.png)

*Historical native simulation capture.*

## Current evidence status
- Native CODESYS final compilation **0 errors, 0 warnings** (Native_Repair.log). Actual built-in simulation **46/46 PASS**, 0 failed, 506.123 s (Tests/Native_Functional_Tests.json). Native 1440-record full-day replay, exact repeatability, row-wise balance/SOC checks and independent reference cross-check all passed.
- No physical plant, grid connection, electrical protection or hardware I/O. No calibrated inverter, dynamic phasor, protection coordination, real data, vendor certification or economic optimality claim. All rates, ratings and weather inputs are synthetic and explicitly labeled.
- Native CODESYS simulation only. 100 ms cyclic task; logical energy sample = one model minute. Numerical PI trial is separate 0.1-s model step, and is not claimed as real-grid dynamics. Historical array capacity fixed at 1,440 samples and 128 source/alarm change events; overflow explicit, reset invalidates previous data via index/count.

## Public restoration (source/export edition)
This repository is the clean public source and evidence edition, not a complete vendor application bundle. The exact tested opaque native .project and vendor-inclusive .projectarchive are retained in Prince's private local recovery archive; they are not published because their embedded template/vendor/settings content cannot be fully cleared for public redistribution. Native PLCopen XML plus the authored HMI and Trace native XML exports are included.

1. Use the official installed CODESYS Development System V3.5 SP22 Patch 5; create a new standard project with CODESYS Control Win V3 x64 device 3.5.22.50 (device descriptor 4097, 0000 000a). Do not install or redistribute vendor libraries from this repository.
2. Import Source/Native_EMS_Core.plcopen.xml via CODESYS PLCopen XML import into the Application, or create the six FBs, two programs, two DUTs and two GVLs from the 20 matching .st declarations and implementations. If template PLC_PRG exists, remove its task call or use the new EMS programs only.
3. Create a cyclic MainTask with 100 ms interval. Add program calls PRG_EMS and PRG_EMSTests; the test execution flag defaults off. Resolve the installed device/standard libraries; add native Visualization and Trace support via normal IDE components. See Native_Build.log for the observed library names; do not import unlicensed vendor binaries. Import Source/Native_HMI_Actual.export and Source/Native_Trace_Actual.export via native Import if compatible. Resolve object names/variable bindings and verify import in your installed IDE. Native export objects include VISU_Main, VISU_Energy, VISU_Quality, VISU_Scenario and VISU_Diagnostics; configure default Start Visualization VISU_Main in Visualization Manager.
4. Build and verify compiler output. Public source re-import/restore into a new native IDE has NOT been independently tested; the recorded build and tests relate to the original native project. If import or dependency resolution fails, repair the new project only, not a live controller.
5. Select **Online > Simulation**; verify the simulator indicator, never scan for or connect to physical equipment. Login only to the built-in simulator and start. Open VISU_Main. The default model is stopped; RESET then START or STEP. STOP freezes ledger, RESET initializes a fresh dataset; RESET does not automatically start or clear virtual fault flags.
6. Optional: native Trace configuration contains 12 actual variables; Trace GUI acquisition and WebVisu browser delivery remain unverified. PLC alarm flags and 128-event history are tested. Native Alarm Manager candidate was removed after generated-enum ambiguity; no certification or real protection is claimed.
7. The original native test orchestration source is included as evidence in Test_Native_Simulator.py. It is intended for CODESYS built-in scripting (not ordinary Python), explicitly asserts simulation mode before login, and contains the original author workstation path. Only run on a separate scratch copy of a restored native project, adapting the root path and preserving the original evidence files (the script rewrites logs/results). Never run against physical hardware.
8. Stop and logout before switching projects.

## Source layout
- Source/*.st: original native application declarations and implementations, six FBs, two programs, two DUTs and two qualified GVLs.
- Source/Native_EMS_Core.plcopen.xml: actual native export of final verified build.
- Test_Native_Simulator.py: original built-in CODESYS IronPython orchestration used for actual variable read/write evidence; not PLC application logic.
- Tests/Independent_Reference.json: independent PowerShell engineering arithmetic, not PLC execution.
- Tests/Native_Functional_Tests.json: actual 46 native tests; each expected, observed and pass flag.
- Tests/Native_24h_History.csv: 1,440 actual native PLC memory records, independently validated.
- Tests/Native_PI_Samples.csv: 24 actual variable samples read from native simulator.
- Research/Contents/03_Virtual_Smart_Microgrid_EMS.md: source references, research scope, model assumptions and architecture.

## Engineering architecture
```
Synthetic weather + demand
  -> FB_PV / FB_Wind
  -> FB_Dispatch
       -> FB_Battery (energy caps before integration)
       -> FB_Diesel (virtual startup/ramp)
       -> virtual grid allowance; critical > priority > flexible
  -> PRG_EMS: explicit flow/energy accounting + bounded history
  -> native VISU_Main, Energy, Scenario, Quality, Diagnostics
Separate synthetic frequency / voltage disturbance
  -> FB_VirtualPI (independent conditional-integration loops)
  -> model value, correction, saturation and diagnostics
Explicit harness trigger -> PRG_EMSTests -> actual native assertions
```

## Equations (synthetic teaching models)
PV AC kW: min(55, max(0, 0.96*60*G/1000*(1-0.004*(Tcell-25)))). Wind power: 0 outside [3,25); 50*(v^3-27)/1701 for 3<=v<12; 50 for 12<=v<25.

BESS 100 kWh nameplate, 20-90 kWh modeled bounds, initial 50 kWh. For step duration dt=1/60 h, available charge <= min(40,(90-E)/(0.95*dt)), available discharge <= min(40,(E-20)*0.95/dt). Battery E_next=E+(0.95*Pcharge-Pdischarge/0.95)*dt. Loss energy=((1-0.95)*Pcharge+(1/0.95-1)*Pdischarge)*dt. Separate nonnegative charge and discharge values; conflict input is rejected. The SOC percentage is numerically equal to energy in kWh because rated energy is 100 kWh.

Bus invariant: used PV + used wind + diesel actual + grid import + BESS discharge = served demand + BESS charge + grid export + modeled dump. Demand=served+unserved. Available renewable=used+curtailment. Battery balance independent of bus ledger: 50+charge energy-discharge energy-loss energy-E_now=0. Grid import capped at 100 kW and export 50 kW, both zero in virtual island mode. A synthetic diesel starting request has modeled one-minute delay, subsequent 10 kW/min ramp, rated 80 kW. No claim of physical switching or synchronization.

PI numerical trial: delta_next=delta+dt/tau*(-delta+gain*(u-disturbance)); e=-delta, I_candidate=I+(Kp/Tn)*dt*e, u_raw=Kp e+I_candidate, output clamp [-1,1]. Conditional integration prevents accumulation in a saturated direction. Frequency base 50 Hz, tau=2s, gain=1 Hz, Kp=.5, Tn=2s. Voltage base1 p.u., tau=1s, gain=.1, Kp=5, Tn=1s. Disturbances are dimensionless. Synthetic controller exercise, not actual power-grid physics.

## Alarm and event semantics
10 = invalid virtual input (rejects sample and stops logical run); 20 = unserved demand; 30 = unserved critical demand; 40 = curtailment; 90 = balance inconsistency. Source fault mask bits 0-4 = PV, wind, BESS, diesel, grid; bit 5 = virtual island flag; bit 6 = invalid dynamic trial locked. Record changes only; bounded 128 native events, no silent overwrites. HMI and native event array observe actual PLC flags. Native Alarm Manager candidate was removed from the validated project due compiler incompatibility. No protection certification.

## Accuracy and quality boundaries
- Source is original authoring. WebVisu configured objects alone do not prove actual browser delivery; native Alarm Manager definitions alone do not prove UI history capture; native Trace configuration alone does not prove Trace data acquisition. State each separately in validation report.
- Native project/archive, actual logs and screenshots should be distributed only after checking no private account data, while respecting vendor library and archive redistribution restrictions. No publication authorized in this assignment.



## Native GUI verification
Three genuine screenshots demonstrate the native FB_Battery editor, VISU_Main design, and live VISU_Main with actual simulated running status, minute 8, 44.39% SOC, 70 kW served, wind15.31 kW, import14.69 kW, BESS discharge40 kW, alarm0. Default CODESYS style uses red shading for TRUE states, which is not a certified alarm-state color convention; exact text/value is authoritative. User was interacting with the isolated simulator at handoff; no physical targets were contacted. Native HMI START activation observed; all other HMI buttons were configured but not independently clicked in GUI.


## Public reports and evidence
- [Expanded technical PDF (19 pages)](Documentation/Expanded/EMS_Expanded_Technical_Report.pdf) and [editable Word](Documentation/Expanded/EMS_Expanded_Technical_Report.docx), with all 480 lines of actual ST exports, screenshots, calculations and observed test assertions.
- [Editable 12-slide presentation](Documentation/Expanded/EMS_Engineering_Presentation.pptx).
- [33-second native telemetry replay](Documentation/Expanded/EMS_Actual_PLC_Telemetry_Replay_33s.mp4) uses an actual native CODESYS screenshot and the 1,440 recorded native sample rows; explicitly accelerated replay, not continuous live footage.
- [Actual live native HMI screenshot](Screenshots/03_VISU_Main_Live_NATIVE.png), [actual native ST editor](Screenshots/01_Battery_FB_Native.png), and [offline native HMI editor](Screenshots/02_VISU_Main_Engineering_Design.png).
- Public edition preserves exact checksummed source and evidence; CODESYS, IEC, third-party vendor libraries and documentation are governed by their own licenses. No vendor binaries are included.


## Technical report and commissioning SOP (v1.0)

- [15-page technical SOP PDF](Documentation/SOP_v1.0/EMS_Technical_Report_and_SOP_v1.0.pdf)
- [GitHub Markdown SOP and Mermaid sequence](Documentation/SOP_v1.0/EMS_Technical_Report_and_SOP_v1.0.md)

This new report consolidates the existing source, actual screenshots, engineering calculations, restore sequence, alarm handling, and historical 46/46 native tests. It does not repeat native runtime execution or claim physical commissioning. The original technical report, editable document, presentations, native artifacts, screenshots, and test evidence are retained unchanged.

## Professional portfolio report and presentation

- **Virtual Smart Microgrid EMS**: [Professional report (9-page PDF)](Documentation/Professional/Virtual_Smart_Microgrid_EMS_Professional_Report.pdf) · [Professional presentation (10-slide PPTX)](Documentation/Professional/Virtual_Smart_Microgrid_EMS_Professional_Presentation.pptx)

The concise professional edition uses original native CODESYS captures, engineering calculations, selected verified logic, historical test results, and documented implementation refinements. The PowerPoint includes standard fade slide transitions. Isolated simulation evidence only; the existing detailed commissioning documentation, screenshots, native sources and tests remain unchanged.


## Reproduction reference index

Native archive/model; no grid connected, physical dispatch or certified control.

- Tracked visual or source artifact: [Documentation/Actual_Native_24h_Analytics.png](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/843704748cb40aeb140f68b571fdcc12c9ce8880/Documentation/Actual_Native_24h_Analytics.png)
- Tracked visual or source artifact: [Documentation/Actual_Native_PI_Analytics.png](https://github.com/iamprince3/Virtual-Smart-Microgrid-EMS/blob/843704748cb40aeb140f68b571fdcc12c9ce8880/Documentation/Actual_Native_PI_Analytics.png)
