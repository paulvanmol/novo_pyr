/*====================================================================
  Practice B3 - ggplot2 and base R graphics with rplot()
====================================================================*/
proc r;
submit;
library(dplyr)
library(ggplot2)
heart <- sd2df("sashelp.heart") %>% filter(!is.na(Cholesterol))

# Plot 1: scatter + linear fit, one panel per sex
p1 <- ggplot(heart, aes(Cholesterol, Systolic, colour = Status)) +
  geom_point(alpha = 0.3, size = 1) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ Sex) +
  theme_minimal(base_size = 12) +
  labs(title = "Systolic BP vs cholesterol", subtitle = "SASHELP.HEART")
rplot(p1)

# Plot 2: distribution by group
p2 <- ggplot(heart %>% filter(Smoking_Status != ""),
             aes(Smoking_Status, Cholesterol, fill = Sex)) +
  geom_boxplot(outlier.alpha = 0.2) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 30, hjust = 1)) +
  labs(title = "Cholesterol by smoking status", x = NULL)
rplot(p2)

# Plot 3: base R diagnostics
rplot({
  plot(heart$Weight, heart$Systolic, pch = 20, col = "grey40",
       main = "Base R - Systolic vs Weight", xlab = "Weight", ylab = "Systolic")
  abline(lm(Systolic ~ Weight, data = heart), col = "red", lwd = 2)
})

# Save a plot as a file in the SAS work path as well
rplot(p1, filename = "chol_sys.png")
endsubmit;
run;

/* The native SAS equivalent of plot 1 */
proc sgpanel data=sashelp.heart;
  panelby Sex / novarname;
  scatter x=Cholesterol y=Systolic / group=Status transparency=0.7 markerattrs=(size=4);
  reg x=Cholesterol y=Systolic / group=Status nomarkers;
  title "PROC SGPANEL - Systolic BP vs cholesterol";
run;
title;

/*Save a plot as a file in SAS work path and render it with the RenderImage() method*/
proc r;
submit;

library(ggplot2)
data <- data.frame(
  x = seq(0, 10, 0.1),
  y = sin(seq(0, 10, 0.1))
)

p <- ggplot(data, aes(x = x, y = y)) +
  geom_line(color = "purple", size = 1.5) +
  geom_point(color = "orange", size = 2) +
  theme_classic() +
  labs(title = "Sine Wave Visualization",
       x = "X", y = "sin(X)")

plot_path <- file.path(sas$workpath, "sine_wave.png")
ggsave(plot_path, p, width = 8, height = 5, dpi = 150)

renderImage(plot_path)
endsubmit;
run;
