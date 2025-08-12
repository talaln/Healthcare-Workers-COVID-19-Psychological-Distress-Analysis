/* 99_run_all.sas — Run all tables end-to-end */

options mprint mlogic symbolgen;
%put NOTE: === Running HCW COVID-19 table pipeline ===;

%macro include_if_exists(path);
  %local fileref rc;
  %let fileref = __inc;
  filename &fileref "&path";
  %let rc = %sysfunc(fexist(&fileref));
  %if &rc %then %do;
    %put NOTE: Including &path;
    %include "&path";
  %end;
  %else %do;
    %put WARNING: File not found -> &path;
  %end;
  filename &fileref clear;
%mend;

/* Order: setup -> T1 -> T2 -> T3 -> T4 */
%include_if_exists(script/00_setup.sas);
%include_if_exists(script/01_table1_demographics.sas);
%include_if_exists(script/02_table2_nonmodifiable.sas);
%include_if_exists(script/03_table3_modifiable.sas);
%include_if_exists(script/04_table4_lr_models.sas);

%put NOTE: === Pipeline complete ===;