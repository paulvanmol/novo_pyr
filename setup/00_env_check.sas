/*====================================================================
  00_env_check.sas  -  run at the start of each half-day (PGAI62 lab)
  Checks the Python and R runtimes and the packages used in the labs.
  Adjust WSROOT if you copied the workshop folder somewhere else.
====================================================================*/
%let wsroot=%sysget(HOME)/novo_pyr;
%put NOTE: Workshop root folder is &wsroot;

/* Python runtime and packages */
proc python;
submit;
import sys, importlib
print("Python:", sys.version)
for pkg in ["pandas", "numpy", "matplotlib", "requests", "sklearn", "pyarrow"]:
    try:
        m = importlib.import_module(pkg)
        print(f"{pkg:12s} OK       {getattr(m, '__version__', 'n/a')}")
    except ImportError:
        print(f"{pkg:12s} MISSING")
endsubmit;
run;

/* R runtime and packages (PROC R requires SAS Viya 2026.03 or later) */
proc r;
submit;
print(R.version.string)
pk <- c("dplyr", "ggplot2", "tidyverse", "haven", "arrow", "renv")
show(data.frame(package = pk, installed = pk %in% rownames(installed.packages())),
     title = "R packages used in Session B")
endsubmit;
run;

/* Workshop files present? */
%macro chk(f);
  %if %sysfunc(fileexist(&wsroot/&f)) %then %put NOTE: found &f;
  %else %put WARNING: missing &wsroot/&f;
%mend;
%chk(python/helpers.py)
%chk(r/heart_analysis.R)
%chk(data/openfda_sample_metformin.json)
%chk(r/r_env.R)
