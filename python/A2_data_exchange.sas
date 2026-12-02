/*====================================================================
  Practice A2 - Exchanging data and values between SAS and Python
  sd2df / df2sd  - data sets <-> pandas DataFrames
  symget / symput - macro variables <-> Python values
  INFILE=         - reuse functions from an external .py file
====================================================================*/
%let wsroot=%sysget(HOME)/novo_pyr;
filename helpers "&wsroot/python/helpers.py";
%let bmi_cut=30;

proc python infile=helpers;
submit;
heart = SAS.sd2df("sashelp.heart")
print(heart.shape)
print(heart.dtypes.head(10))

cut = float(SAS.symget("bmi_cut"))
heart["BMI"] = 703 * heart["Weight"] / heart["Height"] ** 2   # imperial units in SASHELP.HEART
heart = make_indicator(heart, columns=["BMI"], thresholds=[cut])

SAS.df2sd(heart, "work.heart_py")
SAS.symput("n_high_bmi", str(int(heart["BMI_indicator"].sum())))
endsubmit;
run;

%put NOTE: Subjects with BMI above &bmi_cut: &n_high_bmi;

/* Back in SAS: validate the Python result with a SAS procedure */
proc means data=work.heart_py n nmiss mean min max maxdec=1;
  class BMI_indicator / missing;
  var BMI Cholesterol Systolic;
run;

/* YOUR TURN: change bmi_cut to 25, rerun, and compare the counts.
   Discussion: what happens to subjects with a missing Height or Weight? */
