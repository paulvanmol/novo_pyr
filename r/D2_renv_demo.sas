/*====================================================================
  DEMO D2 (instructor only) - reproducible R environment with renv,
  independent of the packages in the administrator's shared R library.
  Pattern inspired by Notilyze "R in SAS Viya: PROC R, Standalone R and SWAT".
  Requires: renv available, and access to Posit Package Manager or an
  internal mirror (set R_PPM_URL). Dry-run on PGAI62 before class.
====================================================================*/
%let wsroot     = %sysget(HOME)/novo_pyr;
%let r_scripts  = &wsroot/r/r_env.R;              /* helper functions   */
%let r_env_path = %sysget(HOME)/r_workspace/NOVO;  /* project environment*/
%let r_packages = haven arrow dplyr ggplot2;       /* project packages   */

/* 1. One time: create the environment and lock the package versions */
proc r restart;
submit;
source(symget("r_scripts"))
p <- symget("r_env_path")
create_r_env(p)
install_and_lock(p, strsplit(symget("r_packages"), " +")[[1]])
r_env_status()
endsubmit;
run;

/* 2. Every later PROC R block: source + load_env first, then your code */
proc r restart;
submit;
source(symget("r_scripts"))
load_env(symget("r_env_path"))
r_env_status()
library(dplyr)
cls   <- sd2df("sashelp.class")
means <- cls %>% group_by(Sex) %>% summarise(Height = mean(Height), Weight = mean(Weight))
show(as.data.frame(means), title = "Means per sex - from the project environment")
endsubmit;
run;

/* renv.lock in &r_env_path is the blueprint: copy it to rebuild the same
   environment for test/production, or archive it as validation evidence. */
