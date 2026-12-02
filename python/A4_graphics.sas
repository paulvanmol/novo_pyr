/*====================================================================
  Practice A4 - Python graphics in the SAS results (SAS.pyplot)
  Requires WORK.HEART_PY from Practice A2.
====================================================================*/
proc python;
submit;
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

heart = SAS.sd2df("work.heart_py")
fig, ax = plt.subplots(figsize=(8, 5))
for status, grp in heart.groupby("Status"):
    ax.scatter(grp["Cholesterol"], grp["Systolic"], s=8, alpha=0.4, label=status)
ax.set_xlabel("Cholesterol")
ax.set_ylabel("Systolic BP")
ax.set_title("SASHELP.HEART - Systolic BP vs Cholesterol")
ax.legend(title="Status")
SAS.pyplot(plt)
endsubmit;
run;

/* The native SAS equivalent - compare effort, look and governance */
proc sgplot data=work.heart_py;
  scatter x=Cholesterol y=Systolic / group=Status transparency=0.6 markerattrs=(size=4);
  title "PROC SGPLOT - Systolic BP vs Cholesterol";
run;
title;
