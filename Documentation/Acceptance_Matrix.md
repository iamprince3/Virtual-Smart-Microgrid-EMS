# Acceptance Matrix (planned prior to execution)
Native test harness and native integration tests are separate. This list states planned expectations only; actual outcomes populate Tests/Native_Functional_Tests.json and .log.

| ID | Native check | Expected |
|---|---|---|
| U01 | PV dark | zero kW |
| U02 | PV 800 W/m2, 45 C | 42.3936 kW |
| U03 | PV nominal STC | cap 55 kW |
| U04 | PV fault | zero kW |
| U05 | Wind <3 m/s | zero kW |
| U06 | Wind 8 m/s | 14.2563 kW |
| U07 | Wind rated/24 m/s | 50 kW |
| U08 | Wind 25 m/s | zero kW |
| U09 | Invalid sensors | invalid flags and zero model values |
| U10 | BESS 10 kW charge, 1h | E=59.5 kWh; loss=0.5 kWh |
| U11 | BESS 10 kW discharge, 1h | E=39.473684; loss=0.526316 |
| U12 | BESS upper energy cap | charge limited to 6.315789 kW; E=90 |
| U13 | BESS reserve cap | discharge limited to 5.7 kW; E=20 |
| U14 | Opposing battery requests | rejected; no flow or energy change |
| U15 | Diesel from off | one modeled-minute start delay |
| U16 | Diesel model ramp | actual 10 then 20 kW |
| U17 | Diesel unavailable | zero output |
| U18 | Surplus dispatch | 40 charge, 50 export, 15 curtailment, balance zero |
| U19 | Islanded limited power | critical served ahead of priority/flexible |
| U20 | PI equilibrium | delta=0, output=0 |
| U21 | Model frequency step | bounded response; returns toward nominal |
| U22 | Model voltage step | bounded response; returns toward nominal |
| U23 | Saturation anti-windup | output=1, integral remains bounded |
| U24 | PI disabled | delta, output, integral zero |
| T01 | Native reset | stopped, zero samples, SOC50 |
| T02 | Held STEP | exactly one sample each rising edge |
| T03 | STOP | freezes ledger; no restart on release |
| T04 | Pause + STEP | frozen until one explicit step |
| T05 | Integrated nominal scene | PV42.3936, wind14.2563, BESS covers remaining |
| T06 | Native PV fault injection | zero and event recorded |
| T07 | Native invalid weather | no sample or bogus energy; alarm10 |
| T08 | Integrated renewable surplus | charge/export/curtail and zero residual |
| T09 | Islanding | no grid import/export, priority honored |
| T10 | Model diesel request | native actual zero, then 10, then 20 |
| T11 | Model diesel failure | zero actual, critical shortfall alarm |
| T12 | Independent model clock | no disturbance equilibrium, no energy clock movement |
| T13 | Live PI step | sampled PLC values vary within model bounds |
| T14 | PI disable | delta and correction reset |
| T15 | Native full-day replay | exactly 1440 records, bounded counters and both ledgers close |
| T16 | Native PLC history | 1440 rows ordered; all balance/SOC/flow invariants |
| T17 | Independent CSV recomputation | all native source/sink energy totals match |
| T18 | History full | further operation rejected without overwrite |
| T19 | Repeat day | identical final totals and SOC |
| T20 | Bounded alarm history | explicit overflow at 128 events |
| T21 | Independent reference comparison | native totals match separate reference calculations |
| T22 | Invalid PI trial | latched enable inhibit, explicit reset required |

The 24 native FB unit assertions run only when GVL_EMSTest.xRunUnitTests is deliberately set. The 22 integrated assertions are checked by native IDE scripting that reads actual PLC variables, and never simulates the plant outside the PLC. JSON and CSV files are evidence of these reads, not native Trace UI acquisition.

