/*====================================================================
  Capstone A - parameter in, REST call, pandas transform,
  matplotlib chart, enriched table back to SAS
====================================================================*/
%let wsroot=%sysget(HOME)/novo_pyr;
filename helpers "&wsroot/python/helpers.py";
%let drug=metformin;
%let use_api=1;
%let topn=10;

proc python infile=helpers;
submit;
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

drug   = SAS.symget("drug")
topn   = int(SAS.symget("topn"))
sample = SAS.symget("wsroot") + "/data/openfda_sample_metformin.json"

reactions = reactions_frame(load_openfda(drug, sample, use_api=SAS.symget("use_api") == "1"))
n_reports = reactions["safetyreportid"].nunique()

top = (reactions.groupby("PT").size().sort_values(ascending=False)
                .head(topn).rename("N_REACTIONS").reset_index())
top["PCT_REPORTS"] = (100 * reactions.groupby("PT")["safetyreportid"].nunique()
                      .reindex(top["PT"]).values / n_reports).round(1)
top["DRUG"] = drug.upper()
SAS.df2sd(top, "work.top_pt")
SAS.symput("n_reports", str(n_reports))

fig, ax = plt.subplots(figsize=(8, 5))
ax.barh(top["PT"][::-1], top["PCT_REPORTS"][::-1], color="#0766D1")
ax.set_xlabel("% of reports")
ax.set_title(f"Top {topn} reported PTs - {drug.upper()} (n={n_reports} reports)")
plt.tight_layout()
SAS.pyplot(plt)

SAS.submit("proc print data=work.top_pt noobs label; run;")
endsubmit;
run;

%put NOTE: &n_reports reports analysed for &drug;
