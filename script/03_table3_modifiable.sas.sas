/* ====================================================================
   Table 3. Proportional odds model: modifiable factors
   Requires: 00_setup.sas (builds WORK.HCW_DER and formats)
   Output:   &outdir./Table3_Proportional_odds_modifiable.rtf
==================================================================== */
%include "00_setup.sas";

/* Ordinal logistic (proportional odds) — non-modifiable correlates */
ods exclude all;
ods output OddsRatios=t3_or ModelANOVA=t3_type3;
proc logistic data=work.hcw order=internal;
  class
    gender (ref='Male')
    age (ref='20-29')
    marital_status (ref='Single')
    healthcare_speciality_other_reco (ref='Researcher')
    All_department_coded (ref='Non-Clinical')
    covid_contact (ref='No')
    close_covid_recoded (ref='None affected')
    own_covid_recoded (ref='None affected')
    / param=ref;
  model k6_score_recoded = gender age marital_status
                            healthcare_speciality_other_reco All_department_coded
                            covid_contact close_covid_recoded own_covid_recoded;
run;
ods exclude none;

/* Type 3 p-values */
data t3_type3b;
  set t3_type3(keep=Effect ProbChiSq);
  length EffectLbl $50 EffectKey $50;
  EffectLbl = Effect;
  EffectKey = lowcase(translate(compbl(EffectLbl),'_',' '));
run;

/* Odds ratios table simplified */
data t3_orb;
  set t3_or;
  length EffectLbl $50 Level $60 EffectKey $50;
  EffectLbl = Effect;
  EffectKey = lowcase(translate(compbl(EffectLbl),'_',' '));
  Level = EffectLevel;
  OR = OddsRatioEst; LCL = LowerCL; UCL = UpperCL;
  keep EffectKey Level OR LCL UCL;
run;

/* Reference rows — single tidy dataset to avoid >32-char names */
data _refs;
  length EffectKey $50 Level $60 OR 8 LCL 8 UCL 8 ord 8;
  OR=1; LCL=. ; UCL=.;
  EffectKey='gender';                             Level='Male';                ord=1;  output;
  EffectKey='age';                                Level='20-29';               ord=3;  output;
  EffectKey='marital_status';                     Level='Single';              ord=5;  output;
  EffectKey='healthcare_speciality_other_reco';   Level='Non-Clinical Staff';  ord=7;  output;
  EffectKey='all_department_coded';               Level='Non-Clinical';        ord=9;  output;
  EffectKey='covid_contact';                      Level='No';                  ord=11; output;
  EffectKey='close_covid_recoded';                Level='None affected';       ord=13; output;
  EffectKey='own_covid_recoded';                  Level='None affected';       ord=15; output;
run;

/* Slot non-reference levels right after their header */
data t3_orc;
  set t3_orb;
  length ord 8;
  select (EffectKey);
    when ('gender')                           ord=2;
    when ('age')                              ord=4;
    when ('marital_status')                   ord=6;
    when ('healthcare_speciality_other_reco') ord=8;
    when ('all_department_coded')             ord=10;
    when ('covid_contact')                    ord=12;
    when ('close_covid_recoded')              ord=14;
    when ('own_covid_recoded')                ord=16;
    otherwise ord=100;
  end;
run;

/* Combine reference rows with model ORs and order for display */
data t3_all;
  set _refs t3_orc;
run;

proc sort data=t3_all; by ord; run;

/* Merge in Type3 p-values */
proc sql;
  create table t3_ready as
  select a.EffectKey,
         a.Level,
         case when missing(a.LCL) then ' ' else cats(put(a.OR,5.1)) end as ORc,
         case when missing(a.LCL) then '-' else cats(put(a.LCL,5.1),'–',put(a.UCL,5.1)) end as CI95,
         b.ProbChiSq as Pvalue format=pvalue6.4
  from t3_all as a
  left join t3_type3b as b
    on a.EffectKey=b.EffectKey
  order by a.ord;
quit;

/* Pretty labels for the left column */
data t3_ready2;
  set t3_ready;
  length Correlate $60;
  Correlate = translate(propcase(tranwrd(EffectKey,'_',' ')),'-','_');
run;

/* Show P-values once per correlate (first row) */
proc sort data=t3_ready2; by Correlate; run;
data t3_ready3;
  set t3_ready2;
  by Correlate;
  length PvalueDisp 8;
  if first.Correlate then PvalueDisp = Pvalue;
  else PvalueDisp = .;
run;

ods rtf file="&outdir./Table3_Proportional_odds_nonmodifiable.rtf"
    style=Journal startpage=no;
title "Table 3. Proportional odds model with non-modifiable correlates predicting psychological distress";
proc report data=t3_ready3 nowd; 
  columns Correlate Level ORc CI95 PvalueDisp;
  define Correlate / order order=data style=[font_weight=bold];
  define Level / display " " style=[cellwidth=60mm];
  define ORc / display "OR";
  define CI95 / display "95% CL";
  define PvalueDisp / display "P-value" format=pvalue6.4;
run;
ods rtf close;
