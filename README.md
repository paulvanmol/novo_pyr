# Extending SAS Viya with Python & R - Novo Nordisk workshop (2 x 3.5 h)

Environment: PGAI62 virtual lab (SAS Viya Stable 2026.09, includes VYOV61 course material).

## Setup
1. Copy this `novo_pyr` folder to your home directory on the SAS server
   (SAS Data and AI Studio > Explorer > Upload, or via the lab file share).
2. Open and run `setup/00_env_check.sas`. All packages should report OK/TRUE.
3. If the folder is not at `$HOME/novo_pyr`, change `%let wsroot=` in each program.

## Session A - PROC PYTHON
| File | Purpose |
|---|---|
| python/A1_first_steps.sas | Runtime, Python building blocks, state, RESTART |
| python/A2_data_exchange.sas | sd2df/df2sd, symget/symput, INFILE= helpers.py |
| python/A3_json_rest.sas | openFDA REST call, json_normalize, fallback file |
| python/A4_graphics.sas | matplotlib via SAS.pyplot vs PROC SGPLOT |
| python/C1_capstone_python.sas | Capstone A |
| python/D1_venv_demo.sas | Instructor demo - virtual environments (venv, requirements.txt) |
| python/D3_proc_gateway_demo.sas | Optional instructor demo - PROC GATEWAY (CAS) |
| python/helpers.py | Reusable functions |

## Session B - PROC R
| File | Purpose |
|---|---|
| r/B1_proc_r_basics.sas | sd2df/df2sd, symget/symput, show() |
| r/B2_tidyverse_eda.sas | dplyr summaries + SAS cross-check |
| r/B3_ggplot2.sas | ggplot2 / base R with rplot() vs SGPANEL |
| r/B4_callbacks_scripts.sas + r/heart_analysis.R | sasfnc(), external R via INFILE= |
| r/B5_flow_r_step.R | Code for the R Program step in a flow |
| r/C2_capstone_r.sas | Capstone B incl. PROC GLM cross-check |
| r/D2_renv_demo.sas + r/r_env.R | Instructor demo - reproducible R environment with renv |

`data/openfda_sample_metformin.json` is SYNTHETIC data that mimics the openFDA structure,
used when the lab has no outbound internet access.
