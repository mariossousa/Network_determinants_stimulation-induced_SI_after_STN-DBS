# Figure 1: original experimental/chronic source tables, adjusted SEPARATELY.
figure_data <- read.csv(here("data","figure_1_coded.csv"),check.names=FALSE) %>%
  standardize_analysis_data() %>% mutate(self_rating_pct=subsp_norm)
score_name <- "cleaned_globalscore_agegendlangddchargemoca"
assert_columns(figure_data,c(score_name,"subsp_norm"))
stopifnot(!anyDuplicated(figure_data[c("subject_id","side","condition")]))
figure_data$cdi_adjusted <- NA_real_
adjustment_checks <- list()
for (population in c("experimental","chronic")) {
  ii <- if(population=="experimental") figure_data$condition %in% condition_levels else figure_data$condition=="CHRONIC"
  z <- droplevels(figure_data[ii,])
  m <- lmer(globalscore~age+gender+language+disease_duration+contralateral_chargeperpulse+moca+(1|subject_id),data=z,na.action=na.exclude)
  calculated <- as.numeric(residuals(m))
  difference <- max(abs(calculated-z[[score_name]]),na.rm=TRUE)
  if(!is.finite(difference)||difference>1e-6) stop("Original CDI does not reproduce for ",population)
  figure_data$cdi_adjusted[ii] <- calculated
  adjustment_checks[[population]] <- tibble(population=population,n=nobs(m),max_absolute_difference=difference,singular=lme4::isSingular(m))
  save_table(tidy(m,effects="fixed"),paste0("Figure_1_adjustment_",population))
}
save_table(bind_rows(adjustment_checks),"Figure_1_adjustment_validation")
ch <- figure_data %>% filter(condition=="CHRONIC",is.finite(cdi_adjusted))
ex <- figure_data %>% filter(condition %in% condition_levels,is.finite(cdi_adjusted)) %>%
  mutate(condition=factor(condition,levels=condition_levels))
cols <- c(LEFT="#5DA5DA",RIGHT="#E07B7B")
theme_set(theme_classic(base_size=12))
pa <- ggplot(ch,aes(side,cdi_adjusted,fill=side))+geom_violin(alpha=.35,colour=NA)+
  geom_boxplot(width=.2,outlier.shape=NA)+geom_jitter(width=.07,shape=21,size=2)+
  geom_hline(yintercept=0,linetype=2,colour="grey60")+scale_fill_manual(values=cols)+
  labs(x="Chronic stimulation",y="Adjusted CDI (%)")+theme(legend.position="none")
save_plot(pa,"Figure_1a",6,4)
summary <- mean_ci(ex,"cdi_adjusted",c("condition","side"))
pc <- ggplot(summary,aes(condition,mean,group=side,colour=side,fill=side))+
  geom_ribbon(aes(ymin=lower,ymax=upper),alpha=.25,colour=NA)+geom_line()+geom_point()+
  geom_hline(yintercept=0,linetype=2,colour="grey60")+facet_wrap(~side)+
  scale_colour_manual(values=cols)+scale_fill_manual(values=cols)+
  scale_x_discrete(labels=c("BT09"="-0.9 mA","BT06"="-0.6 mA","BT03"="-0.3 mA","OT"="SI threshold","AT03"="+0.3 mA","AT06"="+0.6 mA","AT09"="+0.9 mA"))+
  labs(x="Condition",y="Adjusted CDI (%)")+theme(legend.position="none",axis.text.x=element_text(angle=40,hjust=1))
save_plot(pc,"Figure_1c")
for(n in c("chronic","experimental")) {
  z <- if(n=="chronic") ch else ex
  z <- filter(z,is.finite(self_rating_pct),is.finite(cdi_adjusted))
  if(nrow(z)<3) {
    save_table(tibble(panel=n,status="NOT REPRODUCED: insufficient finite self-ratings",n=nrow(z)),paste0("Figure_1_",n,"_missing_input"))
    next
  }
  ct <- cor.test(z$cdi_adjusted,z$self_rating_pct,method="spearman",exact=FALSE)
  save_table(tibble(n=nrow(z),rho=unname(ct$estimate),p=ct$p.value),paste0("Figure_1_",n,"_correlation"))
  pp <- ggplot(z,aes(cdi_adjusted,self_rating_pct))+geom_hline(yintercept=0,linetype=2,colour="grey70")+
    geom_vline(xintercept=0,linetype=2,colour="grey70")+geom_point(colour="#557782",alpha=.7)+
    geom_smooth(method="lm",se=FALSE,linetype=2,colour="grey30")+
    labs(x="Adjusted CDI (%)",y="Self-assessed speech change (%)",
         subtitle=sprintf("Spearman rho = %.3f; p = %.4g",ct$estimate,ct$p.value))
  save_plot(pp,if(n=="chronic") "Figure_1b" else "Figure_1d",5,4)
}
paired <- ch %>% select(subject_id,side,cdi_adjusted) %>% pivot_wider(names_from=side,values_from=cdi_adjusted) %>% drop_na(LEFT,RIGHT)
w <- wilcox.test(paired$LEFT,paired$RIGHT,paired=TRUE,exact=FALSE)
save_table(tibble(pairs=nrow(paired),V=unname(w$statistic),p=w$p.value),"Figure_1a_paired_test")
save_table(as.data.frame(car::leveneTest(cdi_adjusted~side,data=ex,center=median)),"Figure_1c_dispersion")
save_table(ch %>% group_by(side) %>% summarise(n=n(),improvement=sum(cdi_adjusted<0),worsening=sum(cdi_adjusted>0),.groups="drop"),"Figure_1a_counts")
save_table(figure_data %>% select(subject_id,side,condition,globalscore,cdi_adjusted,self_rating_pct),"Figure_1_source_data")
