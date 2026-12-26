# Virtual Smart Microgrid & Energy Management System (EMS)
**Prince Kumar | Sandip University | Research and implementation brief**  
**Scope:** isolated native CODESYS software simulation; deterministic academic models; no live electrical network, equipment I/O, hardware switching, certification, or power-system protection. Research only: code/build/runtime tests have not yet been executed. Parameters below are explicitly synthetic.

## 1. What makes this project meaningfully advanced
Unlike SYNCHRONEX's source/load allocation study, this project couples renewable production estimates, finite-energy battery constraints, generator ramp/delay, grid import/export accounting, model-frequency and voltage recovery, 24-hour replay, virtual islanding, and event/history evidence. It is a reduced-order digital plant, not a phasor solver, converter-switching model, or validated utility microgrid. Use pedagogical model thresholds only, never as settings for real apparatus.

## 2. Native CODESYS compatibility and feature gates
- Reuse the confirmed Windows environment (Development System V3.5 SP22 Patch 5, CODESYS Control Win V3 x64 device version 3.5.22.50 reported earlier). Confirm the currently installed device and **effective** library versions in Library Manager before building. Native ST and IEC Standard blocks (TON, R_TRIG, CTU) plus math operators suffice for the nonhardware plant. Use existing Visualization/Trace components if present.
- Explicitly select **Online → Simulation**; verify italic simulated device / simulation indicator before login. Official CODESYS docs explain that simulation does not evaluate fieldbus I/O and does not promise real-time scheduling or availability of all external POU calls. Do not scan devices, configure communications, bind hardware addresses, use Modbus, enable gateways, or run on an actual controller.
- If Util is installed and resolves, prefer two `PID_FIXCYCLE` FB instances for fixed 100 ms model-controller steps. Inputs include ACTUAL, SET_POINT, KP, TN (>0), TV, Y_MIN/MAX, Y_OFFSET, Y_MANUAL, MANUAL, RESET and CYCLE (seconds); outputs Y, LIMITS_ACTIVE and OVERFLOW. Start with PI (TV=0) and test before derivative; no arbitrary field-tuning claim. If missing, build transparent native ST discrete PI with conditional anti-windup (see §4). Do not acquire tools or add paid licenses.
- CODESYS Trace can capture actual PLC variable samples and save trace records including CSV where supported. Export and inspect the saved bytes before claiming CSV or chart success. If Trace acquisition unavailable, store a bounded IEC ring buffer with monotonically increasing sample numbers and use IDE readback/export; label this as sampled PLC evidence, not native Trace UI. SysFile can create/write/close files, but only use it if existing library resolves and small local file round-trip works in the simulated device; check result and byte count, write to a new local project subfolder, close regardless of error. Avoid synchronous file writes in control scan. CSV Utility SL is a licensed IIoT product in some targets; SQL4automation requires third-party Connector and license. Neither is necessary; do not install it or create credentials.
- A separate deployed Control Win SL soft runtime normally has a licensed/demo boundary (official store says 2h demo), distinct from IDE Simulation. Do not assume 2.5-hour unrestricted runtime or attempt to circumvent licensing. Keep tests short and within the legitimate local IDE simulator.

## 3. Reference architecture and synthetic parameter set
```
Scenario generator / replay -> PV + wind + demand model -> energy dispatcher
                                                      |-> diesel state/ramp
                                                      |-> BESS available power/SOC
                                                      |-> virtual grid allowance
                                                      V
                                    priority served loads / explicit unserved, spill
                                      |                               |
                             power + energy ledger       virtual f/V model (separate trial)
                                      |                               |
                               native HMI / alarms / Trace / test harness
```

| Parameter | Proposed synthetic value |
|---|---:|
| Nominal f, voltage | 50 Hz, 1.00 p.u. (conceptual 400 V line-line) |
| PV DC peak / inverter AC cap | 60 kW / 55 kW |
| PV temperature coefficient / fixed inverter efficiency | -0.004 / °C; 0.96 |
| Wind peak / cut-in / rated / cut-out | 50 kW; 3 / 12 / 25 m/s |
| Battery rated energy / SOC limits / initial SOC | 100 kWh; 20–90%; 50% |
| Charge/discharge cap, efficiencies | 40/40 kW; eta_c=eta_d=0.95 |
| Virtual diesel cap, ramp, modeled start delay | 80 kW; 10 kW/min in schedule study; 1 virtual minute |
| Grid import/export caps | 100/50 kW, forced zero while virtual islanded |
| Load classes (nominal; bounded disturbance) | critical 30 kW; priority 25; flexible 15 (70 kW total); synthetic process step up to 160 kW |
| Nominal run | 1 modeled minute/sample, 1440 samples = 24 h |
| Dynamic f/V trial | separate 0.1 s numerical step; fixed cyclic call; no accelerated energy accounting |

Instead of claiming real meteorological observations, use deterministic replay: normalized daylight factor max(0,sin(pi*(h-6)/12)); G=1000 × daylight × cloud multiplier (0–1); cell temp synthetic 25+20×daylight °C. Wind deterministic bounded waveform or explicit scenario table; no random seeds unless logged; demand base plus replay office/process loads. Validate all input bounds before use. Explicit faults override availability (PV/wind/BESS/diesel/grid); no unsafe physical controls. Historic data arrays remain local and bounded (1440 records).

## 4. Engineering equations and deterministic dispatch
**Sign convention:** generation/import/discharge nonnegative injection; charge/export/served consumption nonnegative sinks; SOC fractional 0..1; kW × hours = kWh. All arithmetic should preserve explicit units, ideally LREAL energy sums.

PV reduced model (PVWatts-inspired, not full thermal/inverter model):  
P_pv = min(55, max(0, 0.96 × 60 × G/1000 × [1-0.004(Tcell-25)])) kW; zero on fault.  
Wind simplified capped cubic curve (not turbine-specific calibrated fit):  
P_w=0 below 3 or at/above 25; 50×(v³−3³)/(12³−3³) for 3≤v<12; 50 for 12≤v<25; zero on fault.

Battery, for fixed Δt_h:
E_next = E_now + (eta_c × P_charge − P_discharge/eta_d)×Δt_h; SOC_next=E_next/100 kWh.
Charge cap=min(40, max(0,(90−E_now)/(eta_c Δt_h))); discharge cap=min(40,max(0,(E_now−20) eta_d/Δt_h)). If unavailable both zero. Enforce before applying actual powers; no simultaneous charge/discharge, no free energy from after-the-fact clipping. Battery loss energy is (1−eta_c)P_charge Δt_h + (1/eta_d−1)P_discharge Δt_h; track.

**One deterministic accounting pass (policy, not optimality claim):** compute renewable availability and demand; use renewable first. Charge surplus if permitted, then export if available, then curtail remainder. On deficit use available battery down to reserve; use grid up to cap if GRID_AVAILABLE, then request synthetic diesel if islanded or shortfall remains. Track rising generator actual, not target: P_diesel_next=min/limit(P_target, ramp step around previous actual) subject to virtual availability and startup state. Reconcile again so any generator surplus can charge/export/curtail; explicit no simultaneous import/export. If shortage remains, allocate available supply to critical, priority, then flexible load; compute served and unmet for each. If generator has already been started, account its actual nonnegative output even when dispatch preference changes. Any extra cannot be hidden; curtail renewable or mark synthetic dump/spill (not mislabeled export). Never credit unserved load as consumed energy. Do not use live tariff data; optional synthetic fixed cost rates labeled examples only.

Per-step balance:  
P_pv_used + P_w_used + P_diesel_actual + P_import + P_dis = P_served + P_charge + P_export + P_dump.  
P_requested = P_served + P_unserved; P_renewable_available = P_renewable_used + P_curtail.  
Ledger over k: energy = sum(P_k × Δt_h), independent cumulative source/sink and battery loss checks. Grid unavailable means import/export exactly zero. Report availability, unmet critical energy, renewable utilization, import/export, diesel energy, battery throughput, curtailment, and max residual. Avoid computing an ambiguous "renewable share" when energy in battery has mixed origins; if displayed, define clearly as direct renewable use / available renewable, and separately report source totals. Test bounds, unit consistency and conservation.

**Virtual dynamic control trial:** Keep independent from 24h minute-step dispatch. Use two small first-order mathematical stress models, not voltage/frequency protection or grid physics. Let d_f and d_v be dimensionless deviation-driving synthetic disturbances (d_f from normalized active-power residual; d_v independent normalized reactive-load proxy, not real MVAr estimation). With virtual correction u_f and u_v normalized −1..1:
Δf[k+1] = Δf[k] + (dt/τf)(−Δf[k] + Kf (u_f−d_f));
ΔV[k+1] = ΔV[k] + (dt/τv)(−ΔV[k] + Kv (u_v−d_v)).
f=50+Δf Hz, Vpu=1+ΔV. Choose pedagogical τf=2 s, τv=1 s, Kf=1 Hz, Kv=0.1 p.u.; dt=0.1 s. PI inputs actual delta/model setpoint zero, output bounded, saturation tested. Initial conservative trial KP=0.5 for f (output/Hz) and KP=5 for V (output/p.u.), TN=2 s and 1 s respectively; verify response and adjust only within model. PI fallback uses e=−Δ, candidate I=I_previous+Ki·dt·e, u_raw=Kp·e+I_candidate; integrate only if not saturating or e drives back toward allowed region; output clamp[-1,1]. Reset resets I; manual/fault disables output, no automatic resume. No shared output writes; each block owns its correction. Avoid stale integrator on modes by reset and explicit restart. PID_FIXCYCLE gains TN seconds; if installed API used, log effective version and parameter semantics. This trial demonstrates software control loops, not physical frequency/voltage or synchronism. Optional virtual grid-connected and islanded state flags may drive different perturbation cases; transition is a simulated scenario only, not real synchronization/switching.

## 5. Native implementation structure
- DUT typed records `ST_Scenario`, `ST_AssetState`, `ST_BusBalance`, `ST_Ledger`, `ST_TestResult`, state ENUM.
- `FB_PVModel`, `FB_WindModel`, `FB_BESS`, `FB_DieselPlant`, `FB_GridSimulator`, `FB_LoadAllocator`, `FB_Dispatch`, `FB_EnergyBalance`, `FB_VirtualControlPI`, `FB_EventLog`, `FB_TestHarness`.
- One 100 ms native MainTask calls steps in defined order, with explicit Run/Pause/Step/Reset command edges. Deterministic logical tick for energy scenario (1 scan → one modeled minute only when active). Separate dynamic trial 0.1 s. Avoid combining these clocks or interpreting elapsed wall time as simulated time.
- HMI native screens: one-line conceptual microgrid with color-coded **virtual** source/load status and numeric power flow, renewable & storage, 24h energy accounting/trends, virtual PV/f/delta-V control trend, alarm/event table, test status. Use actual PLC variables, no dummy graph. Expose scenario mode (day/surplus/deficit/islanded/fault), run/step/pause/reset and replay controls; source flags explicitly labeled SIMULATED. A reset is only dataset reset, not equipment restart.
- Trace variables: PV/wind actual, diesel actual, import/export, charge/discharge, served/unserved, SOC, residual, f, Vpu, correction outputs and fault code. Sample energy minute indices separately from 0.1 s dynamic trace. CSV optional only via verified native trace save or validated local file API, with sample count, units, timestamp/model time and test ID.
- Keep evidence: native .project, PLCopen export, source text/variable manifest, actual build output, recorded acceptance JSON/CSV and screenshots with current runtime values. Preserve failures. No full graphical network count invented; ST primarily with limited meaningful LD operator permissives if appropriate.

## 6. Acceptance matrix (planned; no tests yet run)
| ID | Scenario/input | Required expected result |
|---|---|---|
| T01 | Reset | SOC=50%, counters zero, output disabled, fresh START required |
| T02 | Held STEP, then release/repress | Exactly one logical advancement per rising edge |
| T03 | STOP | No scenario time or ledger change until fresh start |
| T04 | G=0, T=25 | Ppv=0 |
| T05 | G=800 W/m², T=45°C | Ppv=42.3936 kW ±0.001 (no cap active) |
| T06 | G=1000, T=25 | PV capped at 55 kW |
| T07 | PV fault under full sun | Ppv=0; fault event recorded |
| T08 | Wind below 3 m/s | 0 kW |
| T09 | Wind 8 m/s | 50×485/1701≈14.2563 kW ±0.001 |
| T10 | Wind at 12 and 24 m/s | 50 kW |
| T11 | Wind at 25 m/s | 0 kW |
| T12 | Invalid negative/out-of-range weather data | Diagnostic; use documented safe virtual fallback; no bogus energy |
| T13 | E=50 kWh, 10 kW charge for 1h unit case | E=59.5 kWh; charge loss 0.5 kWh |
| T14 | E=50 kWh, 10 kW discharge for 1h | E=39.473684 kWh; discharge loss 0.526316 kWh |
| T15 | E=89.9 and 1 min charge request | Pcharge limited to ≈6.315789 kW; SOC ≤90% |
| T16 | E=20.1 and 1 min discharge request | Pdis limited to 5.7 kW; SOC ≥20% |
| T17 | Forced simultaneous charge/discharge request | Reject/log conflicting request; no simultaneous actual flow |
| T18 | Source surplus while grid available | Charge within limits, then export ≤50 kW, then curtail |
| T19 | Grid failure flag | Import/export=0, dispatch explicitly recalculates |
| T20 | Unserved load with constrained supply | Critical load served first, unmet load documented per class |
| T21 | Diesel requested from OFF | No generation before modeled delay; actual ramp bound thereafter |
| T22 | Diesel fault | Actual output becomes unavailable; no target falsely counted |
| T23 | Full-day replay | 1440 samples; no out-of-limit SOC, no simultaneous flows; signed residual ≤0.001 kW per step and integrated energy residual consistent with numeric tolerance |
| T24 | Repeat same replay after reset | Identical scenario sample order and numerical results within declared deterministic tolerance; no duplicate records |
| T25 | Dynamic no-disturbance equilibrium | f=50 Hz, V=1 p.u.; output remains zero |
| T26 | Small active-proxy disturbance step (e.g. 0.2 normalized) | Response returns toward baseline, bounded; record max deviation and settling time; no stability claim absent actual trace |
| T27 | Small reactive-proxy disturbance step | V response returns toward 1 p.u., bounded; separate model only |
| T28 | Large disturbance | Correction saturation reported; anti-windup prevents continued accumulation in saturated direction |
| T29 | Manual/reset, sensor fault, recovery | Explicit simulated reset and valid scenario required; no hidden restart or invalid f/V |
| T30 | Trace/export attempt | Count and units of recorded samples verified; record unavailable feature honestly |
| T31 | Local history buffer overflow | Stops/rejects further records or controlled overwrite explicitly logged; no silent wrap |
| T32 | Conservation with unmet load and curtailment cases | Energy ledger conservation independently recomputed; unmet/curtailment not confused with served/export |
 
Record expected vs observed values, source of observation, pass/failure and timing for every test. No fake success, no claiming all tests until native run proves them. Build gate is zero errors; warnings explicitly documented. Numeric comparisons use tolerance; avoid exact float equality. Each model and input validation should be independently checked before integration.

## 7. 150-minute implementation window
| Minutes | Gate / output |
|---|---|
| 0–10 | Confirm IDE/device/Standard/Visualization/Util/Trace effective versions; verify isolated simulation; create independent project directory, template copy and checkpoint. No installs. |
| 10–35 | Native ST DUT/FB asset models, input validation, fixed logical clock; compile. |
| 35–70 | Dispatch, priority allocation, virtual diesel and SOC constraints, per-step energy ledger, deterministic replay; compile and basic numeric checks. |
| 70–95 | Separate model f/V PI loops (Util or native fallback), scenario flags, alarm/history; compile, run model tests; keep core usable if extended feature unavailable. |
| 95–122 | Native HMI and Trace configuration; native runtime checks; read PLC evidence; attempt CSV only if existing native tools support it. |
| 122–145 | Execute priority acceptance matrix; full-day replay (~144 s wall if 100 ms/scenario step), representative dynamic response, record actual results and screenshots. Fix material issues only, rerun affected tests. |
| 145–150 | Save final verified checkpoint/project/native source exports/build transcript/results; stop and logout simulated runtime. Mark incomplete gates explicitly, no claim of finished unsupported features. |

This is a best-effort timebox rather than guarantee. If environment is not available, retain researched design and do not claim compilation. Core deterministic models, energy integrity and scenario tests higher priority than visuals, proprietary library or SQL.

## 8. Primary technical references
- [CODESYS Simulation command and simulation/real device differences](https://content.helpme-codesys.com/en/CODESYS%20Development%20System/_cds_cmd_simulation.html)
- [CODESYS Testing in Simulation Mode](https://content.helpme-codesys.com/en/CODESYS%20Development%20System/_cds_testing_in_simulation_mode.html)
- [Util PID_FIXCYCLE documentation and actual interface](https://content.helpme-codesys.com/en/libs/Util/Current/Controller/PID_FIXCYCLE.html); [Util PID model and limitations](https://content.helpme-codesys.com/en/libs/Util/Current/Controller/PID.html)
- [CODESYS effective library resolution](https://content.helpme-codesys.com/en/CODESYS%20Development%20System/_cds_obj_library_manager.html)
- [CODESYS Trace data acquisition and CSV format](https://content.helpme-codesys.com/en/CODESYS%20Trace/_cds_f_data_acquiring_with_trace.html); [Native Visualization Trace element](https://content.helpme-codesys.com/en/CODESYS%20Visualization/_visu_elem_trace.html)
- [SysFile documentation](https://content.helpme-codesys.com/en/libs/SysFile/Current/index.html); [File utilities example](https://content.helpme-codesys.com/en/CODESYS%20Examples/_ex_cds_file_utilities.html)
- [CODESYS Control Win SL license/demo duration](https://store.codesys.com/en/codesys-control-win-sl-1.html); [IIoT library package and licensing including CSV Utility SL](https://store.codesys.com/en/codesys-iiot-libraries-sl.html)
- [SQL4automation CODESYS connector prerequisites](https://www.sql4automation.com/en/controller/codesys), optional and not required.
- NREL Dobos, [PVWatts Version 5 Manual, 2014](https://pvwatts.nlr.gov/downloads/pvwattsv5.pdf), DC power model (this project's fixed-efficiency/cell-temperature approximation is simpler).
- US DOE, [Small Wind Guidebook](https://www.energy.gov/cmei/systems/windexchange/small-wind-guidebook), and [wind turbine power curve](https://www.energy.gov/cmei/wind/articles/how-do-wind-turbines-survive-severe-weather-and-storms), physics and cut-in/rated/cut-out regions; model is independently chosen synthetic curve.
- NREL, [Microgrids for Energy Resilience](https://www.nrel.gov/docs/fy19osti/72586.pdf), background on storage, generator response, droop and island-mode resilience; [Optimal Operation for Resilient and Efficient Microgrids](https://www.nrel.gov/docs/fy20osti/75375.pdf), rule-based/economic dispatch and critical load support. These publications motivate architecture; this student model does not reproduce/validate their full systems or claim optimal dispatch.
