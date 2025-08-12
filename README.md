# Healthcare Workers’ COVID‑19 Psychological Distress — Analysis Repo

Reproducible SAS code and materials for the analyses used in:

> **Psychological distress reported by healthcare workers in Saudi Arabia during the COVID-19 pandemic: A cross‑sectional study (PLOS ONE, 2022).**

## 📌 Reference

Altwaijri, Y., Bilal, L., Almeharish, A., BinMuammar, A., DeVol, E., Hyder, S., **Naseem, M. T.**, Alfattani, A., AlShehri, A. A., & Almatrafi, R. (2022). *Psychological distress reported by healthcare workers in Saudi Arabia during the COVID-19 pandemic: A cross-sectional study.* **PLOS ONE, 17(6)**: e0268976. https://doi.org/10.1371/journal.pone.0268976

## 🎯 Goal of this repository

- Provide a clean, **reproducible SAS workflow** to re-run the study’s descriptive and inferential analyses.
- Share code and **synthetic example data** for demonstration.
- Enable others to extend the analysis (e.g., stratified models, sensitivity checks).

## 🗂️ Repository structure

```
.
├─ data/
│  ├─ hcw_synthetic.csv              # demo dataset (no real PHI)
│  └─ hcw_data_dictionary.csv        # variable names, labels, codes
├─ script/
│  ├─ 00_setup.sas                       # paths, formats, recodes, derived *_c variables
│  ├─ 01_table1_demographics.sas         # Table 1 (RTF)
│  ├─ 02_table2_nonmodifiable.sas        # Table 2 (RTF)
│  ├─ 03_table3_modifiable.sas           # Table 3 (RTF)
│  ├─ 04_table4_lr_models.sas            # Table 4 (RTF)
│  └─ 99_run_all.sas                     # convenience wrapper to run 00→04 in order
├─ results/
│  ├─ Table1_Sample_demographics_and_COVID19_exposure.rtf
│  ├─ Table2_Psychological_distress_prevalence.rtf
│  ├─ Table3_Proportional_odds_nonmodifiable.rtf
│  └─ Table4_Likelihood_ratios_models.rtf
└─ README.md
```


## 🔐 Data access & privacy

- **No real participant data are included.**  
- A **synthetic dataset** (`data/hcw_synthetic.csv`) is provided so anyone can run the pipeline without access to real data.

## 🧰 Requirements

This repo uses **SAS**. It runs in SAS Studio (SAS OnDemand for Academics or on-prem) and in local SAS installations.

- SAS 9.4M6+ or Viya SAS procedures recommended.
- RTF output uses ODS RTF with `style=Journal`.

## ▶️ How to run (SAS)

### Option A — run everything
1. Open `script/99_run_all.sas`.
2. Edit the **project root** (if the script asks for it) so paths point to this repo.
3. Submit the program. It will:
   - Read `data/hcw_synthetic.csv`
   - Create derived variables and formats
   - Generate **Table 1–4** as RTF files in `results/`

### Option B — run step-by-step
1. `script/00_setup.sas` — sets librefs/paths, formats, recodes; creates character-coded variables (`*_c`) used by models.
2. `script/01_table1_demographics.sas` — writes **Table 1** (sample demographics & COVID-19 exposure) to RTF.
3. `script/02_table2_nonmodifiable.sas` — writes **Table 2** (K6 prevalence overall & by non-modifiable factors) to RTF.
4. `script/03_table3_modifiable.sas` — writes **Table 3** (K6 prevalence by modifiable factors) to RTF.
5. `script/04_table4_lr_models.sas` — writes **Table 4** (likelihood-ratio model set) to RTF.

Results appear in `results/` with the filenames listed in the tree above.

## 🧪 Reproducibility notes

- The synthetic dataset is fixed for consistency across runs.  
- All tables are rendered as **RTF** to match journal-style outputs.  
- Scripts use **relative paths** rooted at the repository to avoid hard-coding local directories.

## 🛠️ Troubleshooting

- **Double `.sas.sas` extension** on Table 3 script: rename to `03_table3_modifiable.sas`.
- If you see `Invalid reference value` or `variable should be either numeric or specified in the CLASS statement`, ensure you ran `00_setup.sas` first (it creates the `*_c` character variables and formats that stabilize CLASS references).
- If RTF files don’t appear, verify write permissions on the `results/` folder and that ODS RTF isn’t redirected elsewhere in your SAS session.

## 📚 License & citation

- Code is provided under the **MIT License** (see `LICENSE`).
- If you use this repository, please cite the paper above and this repo.

```
Naseem, M.T., et al. (2025). HCW COVID-19 Psychological Distress — Analysis Code and Synthetic Data. GitHub repository.
```

## 🙌 Acknowledgments

This repository reflects work by the SNMHS team and collaborators listed in the paper. Analytic code was prepared by **Mohammad Talal Naseem** and colleagues for reproducibility and educational purposes.
