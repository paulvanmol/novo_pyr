/*====================================================================
  DEMO D3 (instructor only, optional) - PROC GATEWAY positioning
  PROC GATEWAY submits Python or R code to the CAS Gateway action set:
  the code runs in a session inside the CAS pod (not on the compute server).
  Prerequisites (SAS Help Center, "Concepts PROC GATEWAY"):
    - access granted through the External Languages Access Control
      configuration (not through PROC_PYPATH / environment variables)
    - Python: pandas + pyarrow (>= 8);  R: arrow (>= 8), jsonlite, logger
  Syntax: PROC GATEWAY <options>; ARGS <options>; OPTS <options>; SUBMIT; ENDSUBMIT;
  Verify the exact options on PGAI62 - run only if CAS Gateway is enabled.
====================================================================*/
cas mysess;

proc gateway lang=python;
  args key="drug" strval="metformin";
  submit;
import sys
print("Running inside CAS - Python", sys.version)
print("Argument received:", args["drug"])
  endsubmit;
run;

/* Key differences to discuss:
   - Output: print() goes to the SAS log; tables come back only via return_table()
   - Large CAS tables: read/write in batches (new_table_reader) - the session
     shares the CAS pod's memory
   - Environments are governed centrally by the administrator */
cas mysess terminate;
