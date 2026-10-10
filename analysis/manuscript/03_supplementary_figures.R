# S9: original and denominator-floor CDI, using the same explicit saved adjustment.
denom <- off_denominator_table(d)
save_table(denom,"Figure_S9_OFF_denominators")
floors <- vapply(cdi_features,function(f) unname(quantile(abs(d[d$condition=="ZERO",f]),.10,na.rm=TRUE)),numeric(1))
stopifnot(all(is.finite(floors)),all(floors>0))
floored <- make_cdi(d,denominator_floor=floors) %>% filter(condition %in% condition_levels)
baseline_model <- lmer(globalscore~age+gender+language+disease_duration+moca+
  contralateral_chargeperpulse+(1|subject_id),data=floored,na.action=na.exclude)
floored$cdi_adjusted <- as.numeric(residuals(baseline_model))
floor_model <- lmer(globalscore_recomputed ~ age+gender+language+disease_duration+moca+
  contralateral_chargeperpulse+(1|subject_id),data=floored,na.action=na.exclude)
floored$cdi_floor_adjusted <- as.numeric(residuals(floor_model))
norm_long <- tibble(condition=floored$condition,side=floored$side,Original=floored$cdi_adjusted,
                   Floor_p10=floored$cdi_floor_adjusted) %>% filter(condition %in% condition_levels) %>%
  mutate(condition=factor(condition,levels=condition_levels)) %>% pivot_longer(c(Original,Floor_p10),names_to="method",values_to="score")
ns <- mean_ci(norm_long,"score",c("condition","side","method"))
pn <- ggplot(ns,aes(condition,mean,group=method,colour=method,fill=method))+
  geom_ribbon(aes(ymin=lower,ymax=upper),alpha=.15,colour=NA)+geom_line()+geom_point()+
  facet_wrap(~side)+labs(y="Adjusted CDI (%)",x="Condition")
save_plot(pn,"Figure_S9b")
offlong <- d %>% filter(condition=="ZERO") %>% select(side,all_of(cdi_features)) %>%
  pivot_longer(all_of(cdi_features),names_to="feature",values_to="value") %>% mutate(value=abs(value))
po <- ggplot(offlong,aes(side,value,fill=side))+geom_violin(alpha=.3)+geom_jitter(width=.1,size=1)+
  geom_hline(data=tibble(feature=names(floors),floor=unname(floors)),aes(yintercept=floor),linetype=2)+
  facet_wrap(~feature,scales="free_y",ncol=3)+scale_fill_manual(values=cols)+labs(x=NULL,y="Absolute OFF value")+theme(legend.position="none")
save_plot(po,"Figure_S9a",10,7)
# S11: descriptive bilateral participant means.
os <- order_data %>% group_by(subject_id,testing_sequence,side) %>%
  summarise(score=mean(globalscore),.groups="drop")
pp <- ggplot(os,aes(side,score,group=subject_id))+geom_line(colour="grey60",alpha=.5)+
  geom_point(aes(colour=side))+facet_wrap(~testing_sequence)+scale_colour_manual(values=cols)+
  stat_summary(aes(group=side),fun.data=mean_cl_normal,geom="errorbar",width=.12)+
  stat_summary(aes(group=side),fun=mean,geom="point",shape=23,fill="white",size=3)+
  labs(x="Hemisphere",y="Mean unadjusted CDI (%)")+theme(legend.position="none")
save_plot(pp,"Figure_S11")
# S12: the caption explicitly includes age but excludes language from adjustment.
language_data <- experimental_data(d)
lm_lang <- lmer(globalscore~age+gender+disease_duration+contralateral_chargeperpulse+moca+(1|subject_id),data=language_data,na.action=na.exclude)
language_data$cdi_language_adjusted <- as.numeric(residuals(lm_lang))
ls <- mean_ci(language_data,
              "cdi_language_adjusted",c("condition","side","language"))
pl <- ggplot(ls,aes(condition,mean,group=side,colour=side,fill=side))+
  geom_ribbon(aes(ymin=lower,ymax=upper),alpha=.2,colour=NA)+geom_point()+geom_line()+
  facet_grid(language~side)+scale_colour_manual(values=cols)+scale_fill_manual(values=cols)+
  labs(x="Condition",y="Adjusted CDI (%)")+theme(legend.position="none")
save_plot(pl,"Figure_S12",9,7)
# Compare computed values, never hard-code a successful validation status.
cc <- cor.test(ch$cdi_adjusted,ch$self_rating_pct,method="spearman",exact=FALSE)
ec <- cor.test(ex$cdi_adjusted,ex$self_rating_pct,method="spearman",exact=FALSE)
counts <- order_data %>% distinct(subject_id,testing_sequence) %>% count(testing_sequence)
reconciliation <- tibble(
  result=c("Table S3 interaction beta","Table S4 left-first","Table S4 right-first",
    "Table S5 language interaction beta","Figure 1a paired V","Figure 1a paired p",
    "Figure 1c dispersion F","Figure 1d Spearman rho","Table 1 surgery months mean",
    "Figure 1b Spearman rho","Figure 1b p"),
  reported=c(.003145,13,10,-7.448640,145,.84,3.59,.53,34.8,.33,.02),
  calculated=c(lme4::fixef(order_model)["sideRIGHT:testing_sequenceRIGHT_FIRST"],
    counts$n[match(c("LEFT_FIRST","RIGHT_FIRST"),counts$testing_sequence)],
    lme4::fixef(language_model)["sideRIGHT:languageFR"],unname(w$statistic),w$p.value,
    car::leveneTest(cdi_adjusted~side,data=ex)[1,"F value"],unname(ec$estimate),
    t1$mean[t1$variable=="months_since_surgery"],unname(cc$estimate),cc$p.value),
  tolerance=c(1e-6,0,0,1e-5,0,.005,.005,.005,.05,.005,.005)) %>%
  mutate(status=if_else(abs(calculated-reported)<=tolerance,"MATCH","REVIEW"))
save_table(reconciliation,"manuscript_reconciliation")
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
message("Calculated behavioral outputs: ",out,". See manuscript_reconciliation.csv.")
