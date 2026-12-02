# Practice B5 - code for the "R Program" step in a SAS Data and AI Studio flow
# Upstream flow: SASHELP.HEART -> Query (Cholesterol, Height, Weight not missing)
#                -> Calculate Columns (BMI = 703*Weight/Height**2) -> Table WORK.HEART_FLOW
library(dplyr)
library(ggplot2)

heart <- sd2df("work.heart_flow")

heart <- heart %>%
  mutate(BMI_Category = case_when(
    BMI < 25 ~ "Normal",
    BMI < 30 ~ "Overweight",
    TRUE     ~ "Obese"))

bmi_summary <- heart %>%
  group_by(BMI_Category) %>%
  summarise(N = n(),
            Mean_Cholesterol = mean(Cholesterol),
            Mean_Systolic    = mean(Systolic),
            .groups = "drop")

p <- ggplot(heart, aes(BMI, Systolic, colour = BMI_Category)) +
  geom_point(alpha = 0.4, size = 1) +
  geom_smooth(method = "lm", se = FALSE) +
  theme_minimal() +
  labs(title = "Systolic BP by BMI category", colour = "BMI category")

df2sd(heart, "work.heart_bmi_cat")
show(bmi_summary, title = "Summary by BMI category")
rplot(p)
