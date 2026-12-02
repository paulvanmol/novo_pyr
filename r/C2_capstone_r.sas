/*====================================================================
  Capstone B - SAS/SQL pull -> tidyverse -> lm() -> ggplot2 -> back to SAS
  plus an independent cross-check of the model in PROC GLM
====================================================================*/
proc sql;
  create table work.heart_cc as
  select Sex, AgeAtStart, Weight, Height, Cholesterol, Systolic
  from sashelp.heart
  where Cholesterol is not missing and Weight is not missing and Height is not missing;
quit;

proc r;
submit;
library(dplyr)
library(ggplot2)
d   <- sd2df("work.heart_cc") %>% mutate(BMI = 703 * Weight / Height^2)
fit <- lm(Systolic ~ AgeAtStart + BMI + Cholesterol + Sex, data = d)

coefs <- as.data.frame(summary(fit)$coefficients)
names(coefs) <- c("Estimate", "StdErr", "tValue", "pValue")
coefs <- cbind(Term = rownames(coefs), coefs)
rownames(coefs) <- NULL

show(coefs, title = "R lm(): Systolic ~ AgeAtStart + BMI + Cholesterol + Sex")
df2sd(coefs, "work.r_coefs")
symput("r_squared", round(summary(fit)$r.squared, 4))

p <- ggplot(d, aes(BMI, Systolic, colour = Sex)) +
  geom_point(alpha = 0.25, size = 1) +
  geom_smooth(method = "lm") +
  theme_minimal() +
  labs(title = "Systolic BP vs BMI by sex")
rplot(p)
endsubmit;
run;

%put NOTE: R-squared from R = &r_squared;

/* Cross-check: the same model in SAS (reference level Female = R default) */
data work.heart_cc2;
  set work.heart_cc;
  BMI = 703 * Weight / Height**2;
run;
proc glm data=work.heart_cc2;
  class Sex (ref='Female');
  model Systolic = AgeAtStart BMI Cholesterol Sex / solution;
run;
quit;
