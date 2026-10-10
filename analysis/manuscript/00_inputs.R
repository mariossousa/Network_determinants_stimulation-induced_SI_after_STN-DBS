# Run from the R project. Outputs are calculated, never substituted with published values.
library(dplyr)
library(tidyr)
library(ggplot2)
library(lmerTest)
library(broom.mixed)
library(here)
source(here("R","functions.R"))
source(here("R","analysis_labels.R"))
set.seed(1234)
out <- here("results","behavioral")
dir.create(out,recursive=TRUE,showWarnings=FALSE)
save_table <- function(x,name) write.csv(x,file.path(out,paste0(name,".csv")),row.names=FALSE)
save_plot <- function(p,name,w=9,h=5) {
  p <- label_plot(p,name,w)
  ggsave(file.path(out,paste0(name,".png")),p,width=w,height=h,dpi=300)
  ggsave(file.path(out,paste0(name,".pdf")),p,width=w,height=h)
}
d <- read.csv(here("data","re_speech_coded.csv"),check.names=FALSE) %>%
  mutate(time_since_surgery=days_since_surgery/365.25) %>% standardize_analysis_data()
stopifnot(!anyDuplicated(d[c("subject_id","side","condition")]))
e <- experimental_data(d)
fit <- function(f,data) fit_complete_case_lmer(f,data,reml=TRUE)
export_model <- function(m,name) {
  save_table(tidy(m,effects="fixed",conf.int=TRUE),name)
  save_table(model_sample(m),paste0(name,"_sample"))
}
