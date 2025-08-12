/* ====================================================================
   Table 2. Proportional odds model: non‑modifiable factors
   Requires: 00_setup.sas (builds WORK.HCW_DER and formats)
   Output:   &outdir./Table2_Proportional_odds_nonmodifiable.rtf
==================================================================== */
%include "00_setup.sas";

%let z=2.575829; /* 99% two-sided z critical */

/* Macro for a group; creates _p_group dataset with N, Prev, SE, 99% CI */
%macro make_prev(dsopt=, group=Overall, outds=);
  /* Denominator */
  proc sql noprint;
    select count(k6_score_recoded) into :den trimmed
    from work.hcw &dsopt
    where not missing(k6_score_recoded);
  quit;

  proc freq data=work.hcw &dsopt noprint;
    tables k6_score_recoded / missing out=_p;
    /* removed */
  run;

  data &outds;
    set _p end=last;
    length Group $30 Level $28;
    Group="&group";
    Level=vvalue(k6_score_recoded);
    N=COUNT;
    p = N / &den;
    Prev = 100*p;
    SE = 100*sqrt(p*(1-p)/&den);
    LCL = 100*max(0, (p - &z*sqrt(p*(1-p)/&den)));
    UCL = 100*min(1, (p + &z*sqrt(p*(1-p)/&den)));
    output;

    retain sumMS 0;
    if k6_score_recoded in (1,2) then sumMS + COUNT;
    if last then do;
      Level="Mild/moderate/severe";
      N=sumMS;
      p = N / &den;
      Prev = 100*p;
      SE = 100*sqrt(p*(1-p)/&den);
      LCL = 100*max(0, (p - &z*sqrt(p*(1-p)/&den)));
      UCL = 100*min(1, (p + &z*sqrt(p*(1-p)/&den)));
      output;
    end;
    drop PERCENT p COUNT sumMS;
  run;
%mend;

%make_prev(dsopt=, group=Overall, outds=_p_overall);
%make_prev(dsopt=(where=(covid_contact=1)), group=COVID-19 contact: Yes, outds=_p_yes);
%make_prev(dsopt=(where=(covid_contact=2)), group=COVID-19 contact: No,  outds=_p_no);

data t2_ready;
  set _p_overall _p_yes _p_no;
  length CI99 $20.;
  CI99 = cats(put(LCL,5.1),'–',put(UCL,5.1));
  keep Group Level N Prev SE CI99;
run;

ods rtf file="&outdir./Table2_Psychological_distress_prevalence.rtf"
    style=Journal startpage=no;
title "Table 2. Prevalence of psychological distress (by COVID-19 contact)";
proc report data=t2_ready nowd;
  columns Group Level N Prev SE CI99;
  define Group / order " ";
  define Level / display "Psychological Distress: K6 score";
  define N / display "N";
  define Prev / display "Prevalence %" format=5.1;
  define SE / display "SE" format=5.1;
  define CI99 / display "99% CI";
run;
footnote "SE: Standard Error";
ods rtf close;
