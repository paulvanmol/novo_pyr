/*====================================================================
  Practice B1 - PROC R basics (SAS Viya 2026.03+)
  sd2df / df2sd, symget / symput, show()
====================================================================*/
proc r;
submit;
print(R.version.string)
cls <- sd2df("sashelp.class")
str(cls)                                           # goes to the log
show(cls, title = "SASHELP.CLASS as an R data frame", count = 5)   # goes to the results
endsubmit;
run;

%let sex=F;
proc r;
submit;
s   <- symget("sex")
cls <- sd2df("sashelp.class")
sub <- cls[cls$Sex == s, ]
symput("mean_height", round(mean(sub$Height), 1))
df2sd(sub, "work.class_sub")
endsubmit;
run;

%put NOTE: Mean height for sex=&sex is &mean_height;
proc print data=work.class_sub; run;

/* YOUR TURN: set SEX=M, and also return the mean weight in a macro variable */
