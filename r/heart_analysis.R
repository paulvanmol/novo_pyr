# heart_analysis.R - external R program called from SAS with PROC R INFILE=
# Reads the SAS macro variable SEX, returns MEAN_CHOL and WORK.HEART_SEX
library(dplyr)
library(ggplot2)

sx    <- symget("sex")
heart <- sd2df("sashelp.heart") %>% filter(Sex == sx, !is.na(Cholesterol))

symput("mean_chol", round(mean(heart$Cholesterol), 1))
df2sd(heart, "work.heart_sex")

p <- ggplot(heart, aes(Cholesterol)) +
  geom_histogram(binwidth = 10, fill = "#0766D1", colour = "white") +
  theme_minimal() +
  labs(title = paste("Cholesterol distribution -", sx))
rplot(p)
