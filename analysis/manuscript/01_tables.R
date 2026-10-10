# Table 1: continuous and categorical data; one record per participant.
# Visit-specific time since last dose is reported separately to avoid arbitrary selection.
p <- d %>% filter(condition=="ZERO") %>% arrange(subject_id,visit) %>%
  distinct(subject_id,.keep_all=TRUE) %>% mutate(months_since_surgery=days_since_surgery/30)
vars <- c("age","onset_age","disease_duration","months_since_surgery","moca","ledd","ledd_ago","mdsupdrsIII")
t1 <- bind_rows(lapply(vars,function(v) tibble(variable=v,n=sum(!is.na(p[[v]])),
  mean=mean(p[[v]],na.rm=TRUE),sd=sd(p[[v]],na.rm=TRUE))))
save_table(t1,"Table_1_continuous")
save_table(bind_rows(lapply(c("gender","language"),function(v)
  p %>% count(category=as.character(.data[[v]])) %>% mutate(variable=v,percent=100*n/sum(n)))),"Table_1_categories")
save_table(d %>% distinct(subject_id,side,chr_amp,chr_wid,chr_freq) %>% group_by(side) %>%
  summarise(across(c(chr_amp,chr_wid,chr_freq),list(mean=~mean(.x,na.rm=TRUE),sd=~sd(.x,na.rm=TRUE))),.groups="drop"),"Table_1_stimulation")
# Table 2 uses unadjusted CDI: matches the supplied numerical table.
e$condition_ordered <- ordered(e$condition,levels=condition_levels)
m2 <- fit(globalscore ~ condition_ordered + (1|subject_id),e)
export_model(m2,"Table_2")
expected <- c(-.113,7.584,3.454,.549,1.070,.29,-.29)
digits <- c(3,3,3,3,3,2,2)
check <- tibble(result="Table 2",term=names(lme4::fixef(m2)),reported=expected,
  calculated=unname(lme4::fixef(m2)),matches_rounding=mapply(function(a,b,n) round(a,n)==b,lme4::fixef(m2),expected,digits))
# S1/S2: manuscript predictors, experimental observations, surgery duration in days.
factors <- fit(globalscore ~ side+gender+age+language+disease_duration+days_since_surgery+
  ledd+visit+moca+time_since_last_dose+contralateral_chargeperpulse+chr_amp+
  most_affect_side+mdsupdrsIII+(1|subject_id),e)
export_model(factors,"Table_S1")
vif <- car::vif(lm(lme4::nobars(formula(factors)),data=model.frame(factors)))
save_table(data.frame(term=names(vif),VIF=as.numeric(vif)),"Table_S2")
# S3/S4: bilateral participants only, as specified in Supplementary Table 4.
bilateral <- e %>% distinct(subject_id,side) %>% count(subject_id) %>% filter(n==2) %>% pull(subject_id)
order_data <- e %>% filter(subject_id %in% bilateral) %>%
  mutate(testing_sequence=factor(testing_sequence,levels=c("LEFT_FIRST","RIGHT_FIRST")))
order_model <- fit(globalscore ~ condition+side*testing_sequence+contralateral_chargeperpulse+(1|subject_id),order_data)
export_model(order_model,"Table_S3")
save_table(d %>% filter(condition=="ZERO") %>% distinct(subject_id,testing_sequence) %>%
  mutate(bilateral=subject_id %in% bilateral),"Table_S4")
save_table(order_data %>% distinct(subject_id,testing_sequence) %>% count(testing_sequence),"Table_S4_sequence_counts")
# S5: pooled interaction and language-specific models.
language_model <- fit(globalscore ~ condition+side*language+contralateral_chargeperpulse+(1|subject_id),e)
export_model(language_model,"Table_S5_pooled")
for(lang in levels(e$language)) export_model(fit(globalscore ~ condition+side+contralateral_chargeperpulse+(1|subject_id),
  filter(e,language==lang)),paste0("Table_S5_",lang))
save_table(check,"reproduction_checks")
