/* ====================================================================
   Table 1. Sample demographics and COVID-19 exposure (RTF)
   Requires: 00_setup.sas (builds WORK.HCW and formats)
   Output:   &outdir./Table1_Sample_demographics_and_COVID19_exposure.rtf
==================================================================== */
%include "00_setup.sas";

/* Helper macro that appends to t1_final */
data t1_final;
  length Section $80 Category $80;
  N = .; Pct = .;
  stop;
run;

%macro t1_block(var, fmt, labeltxt);
  %local den ntotal miss;
  /* Denominator + missing */
  proc sql noprint;
    select count(&var) into :den trimmed from work.hcw where not missing(&var);
    select count(*)     into :ntotal trimmed from work.hcw;
  quit;
  %let miss = %eval(&ntotal - &den);

  /* Frequencies */
  proc freq data=work.hcw noprint order=formatted;
    tables &var / missing out=_f_t1;
    format &var &fmt;
  run;

  /* Build block and append */
  data _b_t1;
    length Section $80 Category $80;
    set _f_t1 end=last;
    if missing(&var) then delete;
    Section = cats("&labeltxt"," (N = ", &den, ")");
    Category = vvalue(&var);
    N = COUNT;
    Pct = 100*COUNT/&den;
    output;
    if last then do;
      Category = cats("Frequency Missing = ", &miss);
      call missing(N,Pct);
      output;
    end;
    keep Section Category N Pct;
  run;

  proc append base=t1_final data=_b_t1 force; run; quit;
%mend;

%t1_block(gender, genderfmt., Gender);
%t1_block(age, $agefmt., Age);
%t1_block(marital_status, marfmt., Marital Status);
%t1_block(thirty_day_work, workfmt., Work);
%t1_block(covid_contact, yesnofmt., COVID-19 contact);
%t1_block(healthcare_speciality_other_reco, proffmt., Healthcare Personnel);
%t1_block(All_department_coded, deptfmt., Hospital Department);
%t1_block(close_covid_recoded, closecovid., Someone close affected by COVID-19);
%t1_block(own_covid_recoded, owncovid., Self-affected by COVID-19);

ods rtf file="&outdir./Table1_Sample_demographics_and_COVID19_exposure.rtf"
    style=Journal startpage=no;
title "Table 1. Sample demographics and COVID-19 exposure.";
proc report data=t1_final nowd spanrows;
  columns Section Category N Pct;
  define Section / group style=[font_weight=bold];
  define Category / display style=[cellwidth=80mm];
  define N / display "N";
  define Pct / display "%" format=6.1;
run;
ods rtf close;
