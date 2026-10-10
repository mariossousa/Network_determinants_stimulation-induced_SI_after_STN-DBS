# Short labels adapted from manuscript legends; details describe the actual code.
analysis_labels <- list(
  Figure_1a=c("Figure 1a. Speech outcomes under chronic stimulation", "Adjusted CDI by hemisphere; negative = improvement, positive = worsening"),
  Figure_1b=c("Figure 1b. Chronic stimulation", "Adjusted CDI and blinded self-assessed speech ratings"),
  Figure_1c=c("Figure 1c. Dose-dependent modulation of speech", "Adjusted CDI by hemisphere; means and 95% confidence intervals"),
  Figure_1d=c("Figure 1d. Experimental stimulation", "Adjusted CDI and blinded self-assessed speech ratings"),
  Figure_S9a=c("Figure S9a. OFF-reference distributions", "Absolute OFF values for seven speech features; dashed lines = 10th percentiles"),
  Figure_S9b=c("Figure S9b. CDI normalization robustness", "Original versus denominator-floor normalization; adjusted means and 95% CIs"),
  Figure_S11=c("Figure S11. Hemisphere assessment sequence", "Participant mean unadjusted CDI; lines connect paired hemispheres"),
  Figure_S12=c("Figure S12. Speech outcomes by language", "Adjusted CDI excluding language from adjustment; means and 95% CIs"),
  Table_1=c("Table 1. Demographic and clinical characteristics", "Participant summaries and hemisphere-specific chronic stimulation settings"),
  Table_2=c("Table 2. Stimulation condition and CDI", "Unadjusted CDI; ordered condition effects with a participant random intercept"),
  Table_S1=c("Table S1. Factors associated with speech outcomes", "Unadjusted CDI; clinical covariates and hemisphere, without condition"),
  Table_S2=c("Table S2. Predictor collinearity", "Variance inflation factors for the Table S1 fixed-effect predictors"),
  Table_S3=c("Table S3. Hemisphere and assessment sequence", "Unadjusted CDI; hemisphere-by-sequence interaction, condition and contralateral charge"),
  Table_S4=c("Table S4. Individual hemisphere testing sequence", "Participant sequence and bilateral eligibility; counts use bilateral participants only"),
  Table_S5=c("Table S5. Hemisphere and assessment language", "Unadjusted CDI; pooled interaction and separate language models")
)

label_for_output <- function(name) {
  keys <- names(analysis_labels)
  hits <- keys[vapply(keys,function(k) name==k || startsWith(name,paste0(k,"_")),logical(1))]
  if (!length(hits)) return(NULL)
  analysis_labels[[hits[which.max(nchar(hits))]]]
}

label_plot <- function(plot,name,width=9) {
  lab <- label_for_output(name)
  if (is.null(lab)) return(plot)
  previous <- plot$labels$subtitle
  wrap <- function(text,n) paste(strwrap(text,width=n),collapse="\n")
  subtitle <- paste(vapply(c(lab[2],previous),wrap,character(1),n=max(30,floor(width*10))),collapse="\n")
  plot + ggplot2::labs(title=wrap(lab[1],max(25,floor(width*7))),subtitle=subtitle) +
    ggplot2::theme(plot.title=ggplot2::element_text(size=13,face="bold"),
                   plot.subtitle=ggplot2::element_text(size=10))
}
