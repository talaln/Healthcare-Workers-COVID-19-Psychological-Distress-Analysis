
/*===============================================================
  00_setup.sas
  Shared setup for HCW COVID-19 tables (RTF only)
===============================================================*/
options nodate nonumber;
ods listing close;

%let repo_root=..;  /* <-- adjust if needed */
%let data_csv=&repo_root./data/hcw_synthetic.csv;
%let outdir=&repo_root./results;

/* Formats (escape & with %nrstr(&)) */
proc format;
  value hospfmt
    1="%nrstr(KFSH&RC) - Riyadh"
    2="%nrstr(KFSH&RC) (KFNCCC) - Riyadh"
    3="%nrstr(KFSH&RC) - Jeddah"
    4="%nrstr(KFSH&RC) - Medinah"
    5="%nrstr(KFSH&RC) - (City not mentioned)"
    6="Prince Mohammad Bin Abdulaziz Hospital"
    7="King Faisal Hospital"
  ;
  value genderfmt 1="Male" 2="Female";
  value $agefmt "20-29"="20-29" "30-39"="30-39" "40-49"="40-49" "50-59"="50-59" "60-70"="60-70";
  value marfmt 1="Single" 2="Married" 3="Divorced/separated" 4="Widowed";
  value proffmt 1="Nurse" 2="Physician" 3="Allied Health Professional" 4="Non-Clinical Staff" 5="Researcher";
  value deptfmt 1="Clinical" 2="Non-Clinical";
  value yesnofmt 1="Yes" 2="No";
  value closecovid 1="None affected" 2="Quarantine" 3="Infected" 4="Hospitalized" 5="Someone close to you died";
  value owncovid   1="None affected" 2="Quarantine" 3="Infected" 4="Hospitalized";
  value workfmt 1="Completely teleworking online from home" 2="Completely working in the hospital"
                3="Working from home and the hospital" 4="Not working at all / on leave";
  value financefmt 1="Not applicable" 2="Increase in work hours (you//household)"
                   3="Other income loss (retirement, stocks, etc.)"
                   4="Job loss/laid off/reduced hours (you/household)";
  value sleepfmt 1="Always" 2="Sometimes" 3="Never";
  value worry4f 1="Not worried at all" 2="Not very worried" 3="Somewhat worried" 4="Very worried";
  value worry3f 1="Does not worry me at all" 2="Worries me somewhat" 3="Worries me a lot";
  value k6cat 1="Severe" 2="Mild/moderate" 3="No/low distress";
run;

/* Import + apply formats/labels */
proc import datafile="&data_csv" out=work.hcw dbms=csv replace;
  guessingrows=max;
run;

data work.hcw;
  set work.hcw;
  format
    hospital hospfmt.
    gender genderfmt.
    age $agefmt.
    marital_status marfmt.
    healthcare_speciality_other_reco proffmt.
    All_department_coded deptfmt.
    thirty_day_work workfmt.
    covid_contact yesnofmt.
    close_covid_recoded closecovid.
    own_covid_recoded owncovid.
    sleep_insomnia_recoded sleepfmt.
    financial_recoded financefmt.
    worried worry4f.
    infected infect_others protective_equipment infect_family die lonely travel_ban job
      food medical_care continuation_covid19 fitness hobbies world stigma worry3f.
  ;
  label
    respondent_id = "Primary key"
    hospital = "Hospital"
    gender = "Gender"
    age = "Age"
    marital_status = "Marital Status"
    healthcare_speciality_other_reco = "Healthcare Personnel"
    All_department_coded = "Hospital Department"
    thirty_day_work = "Work"
    covid_contact = "COVID-19 contact"
    close_covid_recoded = "Someone close affected by COVID-19"
    own_covid_recoded = "Self-affected by COVID-19"
    k6_total = "K6 total (0-24)"
  ;

  /* Ensure K6 categories present */
  length k6_score_recoded 8;
  if missing(k6_score_recoded) then do;
    if 0 <= k6_total <= 4 then k6_score_recoded=3;         /* No/low distress */
    else if 5 <= k6_total <= 12 then k6_score_recoded=2;   /* Mild/moderate */
    else if 13 <= k6_total <= 24 then k6_score_recoded=1;  /* Severe */
  end;
  format k6_score_recoded k6cat.;
run;

/* ------------------------------------------------------------------
   Create character-coded versions for robust CLASS refs in modeling
   (works whether raw vars are numeric coded or already character).
-------------------------------------------------------------------*/
data work.hcw_der;
  set work.hcw;
  length
    gender_c $12 age_c $8 marital_status_c $24
    hp_c $28 dept_c $16 covid_contact_c $3 close_covid_c $24 own_covid_c $16
    sleep_insomnia_c $9 financial_c $40 thirty_day_work_c $48
    worried_c $30 infected_c $30 infect_others_c $30 protective_equipment_c $30
    infect_family_c $30 die_c $30 lonely_c $30 travel_ban_c $30 job_c $30
    food_c $30 medical_care_c $30 continuation_covid19_c $30 fitness_c $30
    hobbies_c $30 world_c $30 stigma_c $30
  ;
  gender_c              = vvalue(gender);
  age_c                 = vvalue(age);
  marital_status_c      = vvalue(marital_status);
  hp_c                  = vvalue(healthcare_speciality_other_reco);
  dept_c                = vvalue(All_department_coded);
  covid_contact_c       = vvalue(covid_contact);
  close_covid_c         = vvalue(close_covid_recoded);
  own_covid_c           = vvalue(own_covid_recoded);
  sleep_insomnia_c      = vvalue(sleep_insomnia_recoded);
  financial_c           = vvalue(financial_recoded);
  thirty_day_work_c     = vvalue(thirty_day_work);

  worried_c             = vvalue(worried);
  infected_c            = vvalue(infected);
  infect_others_c       = vvalue(infect_others);
  protective_equipment_c= vvalue(protective_equipment);
  infect_family_c       = vvalue(infect_family);
  die_c                 = vvalue(die);
  lonely_c              = vvalue(lonely);
  travel_ban_c          = vvalue(travel_ban);
  job_c                 = vvalue(job);
  food_c                = vvalue(food);
  medical_care_c        = vvalue(medical_care);
  continuation_covid19_c= vvalue(continuation_covid19);
  fitness_c             = vvalue(fitness);
  hobbies_c             = vvalue(hobbies);
  world_c               = vvalue(world);
  stigma_c              = vvalue(stigma);
run;



/* ---------- Utility macro: does a variable exist in a dataset? ---------- */
%macro var_exists(ds, var);
  %local dsid rc pos;
  %let dsid = %sysfunc(open(&ds));
  %if &dsid %then %do;
    %let pos = %sysfunc(varnum(&dsid,&var));
    %let rc  = %sysfunc(close(&dsid));
    %if &pos > 0 %then %do; 1 %end; %else %do; 0 %end;
  %end;
  %else 0;
%mend;
