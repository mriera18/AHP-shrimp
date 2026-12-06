# AHP-shrimp

# AHP-Based Prioritization of Shrimp Processing Waste Valorization Alternatives in Ecuador

## Overview

This repository contains the R script and aggregated data matrices used to reproduce the Analytic Hierarchy Process (AHP) analysis presented in the study:

**"ANÁLISIS MULTICRITERIO PARA LA VALORIZACIÓN DE RESIDUOS DEL PROCESAMIENTO DE CAMARÓN: UN ESTUDIO DE CASO EN EL CONTEXTO ECUATORIANO"**

The study applies the AHP methodology to prioritize four potential alternatives for shrimp processing waste valorization in the Ecuadorian context.

## Repository contents

```text
shrimp-waste-valorization-ahp/
│
├── README.md
│
├── scripts/
│   └── AHP_shrimp_waste_analysis.R
│
└── data/
    └── Supplementary_Material_1.xlsx
```

### Files

- **`AHP_shrimp_waste_analysis.R`**: R script used to calculate the AHP priority vectors, consistency indicators, global priorities, and sensitivity analysis.
- **`Supplementary_Material_1.xlsx`**: Contains the five aggregated pairwise comparison matrices, the priority vectors, and the consistency indicators reported in the study.

Individual judgments provided by the experts are not included in this repository. Only aggregated matrices are shared.

## AHP model

The model considers four evaluation criteria:

1. Availability of shrimp waste.
2. Potential market.
3. Processing technology.
4. Economic benefit.

Four valorization alternatives are evaluated:

1. Animal feed.
2. Chitin.
3. Fatty acids.
4. Pigments.

The pairwise comparison matrices were aggregated using the geometric mean of the judgments provided by seven experts.

Priority vectors were calculated using the principal eigenvector method. Matrix consistency was evaluated through the Consistency Index (CI) and Consistency Ratio (CR), using Saaty's Random Index for matrices of order four.

## Requirements

The analysis was developed using **R version 4.5.2**.

The script uses the following R packages:

```r
install.packages(c(
  "AHPWR",
  "ahpsurvey",
  "readxl",
  "openxlsx",
  "ggplot2"
))
```

## Reproducing the analysis

1. Download or clone this repository.
2. Open the file `AHP_shrimp_waste_analysis.R` in RStudio.
3. Run the script.
4. When prompted, select the file `Supplementary_Material_1.xlsx`.
5. The script will process the aggregated matrices and generate the corresponding numerical results, tables, and sensitivity analysis figure.

The output files are saved in the same directory as the selected Excel input file.

## Sensitivity analysis

A one-at-a-time sensitivity analysis is performed by varying each criterion weight from 0.05 to 0.65, in increments of 0.01.

When a criterion weight is modified, the remaining criterion weights are proportionally adjusted to maintain a total weight of 1.

The local priorities of the alternatives remain unchanged throughout the sensitivity analysis.

## Scope and limitations

The results represent a preliminary prioritization based on expert judgments and the information available for the case study.

The AHP analysis does not constitute a detailed techno-economic feasibility assessment, a life-cycle assessment, or an evaluation of the environmental and social sustainability of the alternatives.

The sensitivity analysis explores the effect of changes in criterion weights under the assumptions of the model; it does not represent statistical probabilities or confidence intervals.

## Reproducibility and data availability

The aggregated comparison matrices and the R script are provided to facilitate verification and reproduction of the AHP calculations.

Individual expert responses are not disclosed.

## Contact

For questions regarding the methodology or the reproducibility of the analysis, please contact the corresponding author of the study.

