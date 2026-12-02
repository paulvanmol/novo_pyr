/*====================================================================
  Practice A1 - First steps with PROC PYTHON
====================================================================*/

/* 1. Inspect the runtime */
proc python;
submit;
import sys
print(f"Python version: {sys.version}")

# Python building blocks for SAS programmers
visits  = ["SCREENING", "BASELINE", "WEEK 4"]          # list  : ordered, mutable
arms    = ("PLACEBO", "ACTIVE")                        # tuple : immutable
sites   = {"DK01", "DK02", "DK01"}                     # set   : unique values only
subject = {"USUBJID": "NN-001", "AGE": 54, "SEX": "F"} # dict  : key -> value

print(visits[0])        # Python is 0-based: this is the FIRST element
print(len(sites))       # duplicates removed -> 2
print(subject["AGE"])
endsubmit;
run;

/* 2. State persists between PROC PYTHON steps in the same SAS session */
proc python;
submit;
print("Still known:", subject["USUBJID"])
endsubmit;
run;

/* 3. RESTART clears the Python state */
proc python restart;
submit;
try:
    print(subject)
except NameError as e:
    print("After RESTART:", e)
endsubmit;
run;

/* 4. YOUR TURN: list the installed packages (pip freeze) and find pandas */
proc python;
submit;
import sys, subprocess
pkgs = subprocess.check_output([sys.executable, "-m", "pip", "freeze"]).decode("utf-8")
print("\n".join(p for p in pkgs.splitlines() if p.lower().startswith(("pandas", "numpy", "matplotlib"))))
endsubmit;
run;
