/*====================================================================
  DEMO D3 (instructor only, optional) - PROC GATEWAY positioning
  PROC GATEWAY submits Python or R code to the CAS Gateway action set:
  the code runs in a session inside the CAS pod (not on the compute server).

  Prerequisites (SAS Help Center, "Concepts PROC GATEWAY"):
    - CAS external-language access enabled by the administrator through
      the External Languages Access Control file (extlang.xml), located via
      the CAS environment variable SAS_EXTLANG_SETTINGS
    - Python: pandas + pyarrow (>= 8);  R: arrow (>= 8), jsonlite, logger
  Typical error when extlang.xml is missing:
    WARNING: The XML document ... SAS_EXTLANG_SETTINGS ... does not exist on disk.
    ERROR: User '...' is not authorized to execute programs written in
           external languages because the administrator disabled this functionality.
  -> nothing to fix in this program; CAS must be configured first.
====================================================================*/
cas mysess;

proc gateway lang=python;
  args key="drug" strvalue="metformin";      /* STRVALUE=, not STRVAL= */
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
   - Access is governed centrally in extlang.xml (per user / group / language) */
cas mysess terminate;

