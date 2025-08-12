/* ====================================================================
   Table 4. Likelihood ratios for proportional odds models
   Requires: 00_setup.sas (builds WORK.HCW_DER and formats)
   Output:   &outdir./Table3_Proportional_odds_modifiable.rtf
==================================================================== */
%include "00_setup.sas";

/* Build base lists (character-coded vars so refs are stable) */
%let base_class_list =
  gender_c (ref='Male')
  age_c (ref='20-29')
  marital_status_c (ref='Single')
  hp_c (ref='Non-Clinical Staff')
  covid_contact_c (ref='No')
  close_covid_c (ref='None affected')
  own_covid_c (ref='None affected')
;
%let base_pred_list =
  gender_c age_c marital_status_c hp_c
  covid_contact_c close_covid_c own_covid_c
;
/* Optionally include department if present */
%if %var_exists(work.hcw_der, dept_c) %then %do;
 %let base_class_list = &base_class_list dept_c (ref='Non-Clinical');
 %let base_pred_list = &base_pred_list dept_c;
%end;
/* LR tests: Reduced vs Full models (A–T) */
%macro fit_lr(modname=, extra_effects=, out=);
 ods exclude all;
 ods output GlobalTests=gt_&out NObs=nobs_&out;
 proc logistic data=work.hcw_der order=internal;
  class &base_class_list &extra_effects / param=ref ref=first;
  model k6_score_recoded = &base_pred_list &extra_effects;
 run;
 ods exclude none;

 data _lr_&out;
  length Model $12 Predictors $200;
  set gt_&out;
  where Test = "Likelihood Ratio";
  Model="&modname";
  chisq = ChiSq;
  df = DF;
  Predictors="&extra_effects";
  keep Model Predictors df chisq;
run;

 data _n_&out;
  length Model $12;
  set nobs_&out;
  if _n_=1;
  Model="&modname";
  keep Model NObsUsed;
run;
%mend;

/* Reduced model (non‑modifiable only) */
%fit_lr(modname=Reduced, extra_effects=, out=red);

/* Full models (A–T) */
%fit_lr(modname=ModelA, extra_effects= financial_c sleep_insomnia_c thirty_day_work_c
 worried_c infected_c infect_others_c protective_equipment_c infect_family_c die_c lonely_c travel_ban_c job
 food_c medical_care_c continuation_covid19_c fitness_c hobbies_c world_c stigma, out=A);
%fit_lr(modname=ModelB, extra_effects= sleep_insomnia_c, out=B);
%fit_lr(modname=ModelC, extra_effects= worried_c, out=C);
%fit_lr(modname=ModelD, extra_effects= lonely_c, out=D);
%fit_lr(modname=ModelE, extra_effects= infected_c, out=E);
%fit_lr(modname=ModelF, extra_effects= world_c, out=F);
%fit_lr(modname=ModelG, extra_effects= continuation_covid19_c, out=G);
%fit_lr(modname=ModelH, extra_effects= hobbies_c, out=H);
%fit_lr(modname=ModelI, extra_effects= infect_others_c, out=I);
%fit_lr(modname=ModelJ, extra_effects= travel_ban_c, out=J);
%fit_lr(modname=ModelK, extra_effects= fitness_c, out=K);
%fit_lr(modname=ModelL, extra_effects= stigma_c, out=L);
%fit_lr(modname=ModelM, extra_effects= die_c, out=M);
%fit_lr(modname=ModelN, extra_effects= medical_care_c, out=N);
%fit_lr(modname=ModelO, extra_effects= infect_family_c, out=O);
%fit_lr(modname=ModelP, extra_effects= financial_c, out=P);
%fit_lr(modname=ModelQ, extra_effects= protective_equipment_c, out=Q);
%fit_lr(modname=ModelR, extra_effects= food_c, out=R);
%fit_lr(modname=ModelS, extra_effects= job_c, out=S);
%fit_lr(modname=ModelT, extra_effects= thirty_day_work_c, out=T);

/* Combine and compute increments */
data lr_all; set _lr_red _lr_A _lr_B _lr_C _lr_D _lr_E _lr_F _lr_G _lr_H _lr_I _lr_J _lr_K _lr_L _lr_M _lr_N _lr_O _lr_P _lr_Q _lr_R _lr_S _lr_T; run;
data n_all; set _n_red _n_A _n_B _n_C _n_D _n_E _n_F _n_G _n_H _n_I _n_J _n_K _n_L _n_M _n_N _n_O _n_P _n_Q _n_R _n_S _n_T; run;

proc sql;
 create table t4_reduced as
 select a.Model, "Gender, age, marital status, COVID-19 contact, healthcare personnel, hospital department (if present), someone close affected by COVID-19, self-affected by COVID-19" as Predictors length=200,
     b.NObsUsed as N, a.chisq as ChiSq, a.df as DF,
     1 - probchi(a.chisq, a.df) as PValue
 from lr_all as a
 inner join n_all as b on a.Model=b.Model
 where a.Model = "Reduced";

 create table t4_full as
 select a.Model, a.Predictors, b.NObsUsed as N,
     (a.chisq - r.chisq) as ChiSq,
     (a.df - r.df) as DF,
     1 - probchi(calculated ChiSq, calculated DF) as PValue
 from lr_all as a
 inner join n_all as b on a.Model=b.Model
 inner join (select chisq, df from lr_all where Model="Reduced") as r
 on 1=1
 where a.Model ne "Reduced"
 order by a.Model;
quit;

data t4_ready;
 set t4_reduced t4_full;
 length ModelDisp $10;
 if Model="Reduced" then ModelDisp="Reduced";
 else ModelDisp=compress(Model);
run;

ods rtf file="&outdir./Table4_Likelihood_ratios_models.rtf"
  style=Journal startpage=no;
title "Table 4. Likelihood ratios for proportional odds models with non-modifiable and modifiable correlates predicting psychological distress";
proc report data=t4_ready nowd;
 columns ModelDisp Predictors N ChiSq DF PValue;
 define ModelDisp / order "Model";
 define Predictors / display "Predictors";
 define N / display "N";
 define ChiSq / display "χ2" format=8.1;
 define DF / display "DF";
 define PValue / display "Pr > ChiSq" format=pvalue6.4;
run;
ods rtf close;
