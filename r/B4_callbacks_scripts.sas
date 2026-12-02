/*====================================================================
  Practice B4 - Calling back into SAS and reusing external R scripts
====================================================================*/
%let wsroot=%sysget(HOME)/novo_pyr;

/* 1. Call SAS functions from R with sasfnc() */
proc r;
submit;
cls <- sd2df("sashelp.class")
cls$NameUp <- sapply(cls$Name, function(x) sasfnc("upcase", x))
show(head(cls[, c("Name", "NameUp")]), title = "SAS UPCASE() called from R")
endsubmit;
run;

/* 2. Run an external R program, passing parameters through macro variables */
%let sex=Female;
filename heartr "&wsroot/r/heart_analysis.R";
proc r infile=heartr;
run;

%put NOTE: Mean cholesterol for &sex = &mean_chol;
proc means data=work.heart_sex n mean maxdec=1; var Cholesterol; run;

/* YOUR TURN: run the same R program for Male without editing the .R file */
