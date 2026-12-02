/*====================================================================
  Practice B2 - Exploratory analysis with dplyr, validated in SAS
====================================================================*/
proc r;
submit;
library(dplyr)
heart <- sd2df("sashelp.heart")

summary_tbl <- heart %>%
  filter(!is.na(Cholesterol)) %>%
  mutate(AgeGroup = as.character(cut(AgeAtStart, breaks = c(0, 39, 49, 59, Inf),
                                     labels = c("<40", "40-49", "50-59", "60+")))) %>%
  group_by(Sex, AgeGroup) %>%
  summarise(N = n(),
            MeanChol = round(mean(Cholesterol), 2),
            MeanSys  = round(mean(Systolic), 2),
            .groups = "drop")

show(summary_tbl, title = "Cholesterol and systolic BP by sex and age group (R)")
df2sd(as.data.frame(summary_tbl), "work.heart_summary_r")
endsubmit;
run;

/* Independent check in SAS - a mini double-programming exercise */
proc format;
  value agegrp low-39='<40' 40-49='40-49' 50-59='50-59' 60-high='60+';
run;
proc means data=sashelp.heart(where=(Cholesterol is not missing)) noprint nway;
  class Sex AgeAtStart;
  format AgeAtStart agegrp.;
  var Cholesterol Systolic;
  output out=work.heart_summary_sas(drop=_type_ rename=(_freq_=N))
         mean(Cholesterol Systolic)=MeanChol MeanSys;
run;
proc print data=work.heart_summary_sas noobs; format MeanChol MeanSys 8.2; run;

/* YOUR TURN: add the median cholesterol in R and in SAS and compare */
