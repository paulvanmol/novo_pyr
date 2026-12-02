/*====================================================================
  DEMO D1 (instructor only) - project-specific Python environment
  Code pattern from Notilyze "Getting Started with Python in SAS Viya".
  The same tasks are available as low-code SAS Studio custom steps
  (sassoftware/sas-studio-custom-steps on GitHub):
    Python - Create a Virtual Environment
    Python - Switch Environments
    Python - Generate Requirements
  Works only if the compute context allows setting PROC_PYPATH and the
  server can reach PyPI or an internal mirror. Dry-run on PGAI62.
====================================================================*/
%let venv_root = %sysget(HOME)/venvs;
%let env_name  = projectx;
%let req       = &venv_root/&env_name-requirements.txt;
%macro save_pypath;
  %global orig_pypath;
  %if %sysfunc(sysexist(PROC_PYPATH)) %then %let orig_pypath=%sysget(PROC_PYPATH);
  %else %let orig_pypath=;
%mend save_pypath;
%save_pypath

/* 1. Create the venv once with the default (administrator) interpreter */
proc python;
submit;
import sys, subprocess, os
venv = os.path.join(SAS.symget("venv_root"), SAS.symget("env_name"))
subprocess.run([sys.executable, "-m", "venv", venv], check=True)
req = SAS.symget("req")
if not os.path.exists(req):
    open(req, "w").write("pandas\nrequests\n")
print("Created", venv)
endsubmit;
run;

/* 2. Switch PROC PYTHON to the venv. Depending on how Python was built you may
      also need LD_LIBRARY_PATH (see the Notilyze article for the full pattern). */
options set=PROC_PYPATH="&venv_root/&env_name/bin/python3";
proc python restart;
submit;
import sys, subprocess
print("Interpreter now:", sys.executable)
req = SAS.symget("req")
subprocess.check_call([sys.executable, "-m", "pip", "install", "--upgrade", "pip"])
subprocess.check_call([sys.executable, "-m", "pip", "install", "-r", req])
with open(req, "w") as f:                       # snapshot exact versions
    subprocess.call([sys.executable, "-m", "pip", "freeze"], stdout=f)
print(open(req).read())
endsubmit;
run;

/* 3. Switch back to the default interpreter: reset PROC_PYPATH to the value
      your administrator configured, then PROC PYTHON RESTART. */
%let default_pypath=/opt/sas/viya/home/sas-pyconfig/default_py/bin/python3;

%macro reset_pypath;
  %if %superq(orig_pypath) ne %then %do;
    options set=PROC_PYPATH="&orig_pypath";
  %end;
  %else %do;
    options set=PROC_PYPATH="&default_pypath";
  %end;
%mend reset_pypath;
%reset_pypath

proc python restart;
submit;
import sys
print("Back on the default interpreter:", sys.executable)
endsubmit;
run;
