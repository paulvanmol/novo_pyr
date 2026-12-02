/*====================================================================
  Practice A3 - JSON and REST APIs with PROC PYTHON
  Calls the public openFDA adverse event API. If the lab has no
  outbound internet access, set USE_API=0 to use the local sample
  (synthetic data that mimics the openFDA JSON structure).
====================================================================*/
%let wsroot=%sysget(HOME)/novo_pyr;
filename helpers "&wsroot/python/helpers.py";
%let drug=metformin;
%let use_api=1;

proc python infile=helpers;
submit;
drug    = SAS.symget("drug")
use_api = SAS.symget("use_api") == "1"
sample  = SAS.symget("wsroot") + "/data/openfda_sample_metformin.json"

payload = load_openfda(drug, sample, use_api=use_api, limit=100)
print("Top-level keys:", list(payload.keys()))
print("Reports received:", len(payload["results"]))

reactions = reactions_frame(payload)     # nested JSON -> one row per reaction
print(reactions.head())
SAS.df2sd(reactions, "work.fda_reactions")
endsubmit;
run;

proc freq data=work.fda_reactions order=freq;
  tables PT / maxlevels=15 nocum;
  title "Most frequently reported preferred terms - &drug";
run;
title;

/* YOUR TURN: change DRUG to another product (e.g. insulin) and rerun.
   Extra: open helpers.py and add the patient sex (patient.patientsex)
   to the META list in reactions_frame(). */
