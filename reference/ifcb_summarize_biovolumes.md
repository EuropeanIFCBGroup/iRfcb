# Summarize Biovolumes and Carbon Content from IFCB Data

This function calculates aggregated biovolumes and carbon content from
Imaging FlowCytobot (IFCB) samples based on biovolume information from
feature files. Images are grouped into classes either based on
classification files (`.mat`, `.h5`, or `.csv`), manually annotated
files, or a user-supplied list of images and their corresponding class
labels (e.g. from a CNN model).

## Usage

``` r
ifcb_summarize_biovolumes(
  feature_folder,
  class_files = NULL,
  class2use_file = NULL,
  hdr_folder = NULL,
  custom_images = NULL,
  custom_classes = NULL,
  custom_cell_counts = NULL,
  micron_factor = 1/3.4,
  diatom_class = "Bacillariophyceae",
  diatom_include = NULL,
  marine_only = FALSE,
  diatom_equation = c("large", "all", "auto"),
  threshold = "opt",
  feature_recursive = TRUE,
  class_recursive = TRUE,
  hdr_recursive = TRUE,
  drop_zero_volume = FALSE,
  feature_version = NULL,
  use_cell_counts = FALSE,
  single_cell_values = c(-1, 0),
  carbon_conversion = c("roi", "cell"),
  use_python = FALSE,
  verbose = TRUE,
  mat_folder = deprecated(),
  mat_files = deprecated(),
  mat_recursive = deprecated()
)
```

## Arguments

- feature_folder:

  Path to the folder containing feature files (e.g., CSV format).

- class_files:

  (Optional) A character vector of full paths to classification or
  manual annotation files (`.mat`, `.h5`, or `.csv`), or a single path
  to a folder containing such files. Supply a single file format per
  sample: a sample represented twice (e.g. by both a `.mat` and a `.h5`)
  would have its ROIs counted once per file, so this is rejected with an
  error naming the affected samples.

- class2use_file:

  (Optional) A character string specifying the path to the file
  containing the class2use variable (default NULL). Only needed when
  summarizing manual MATLAB results.

- hdr_folder:

  (Optional) Path to the folder containing HDR files. Needed for
  calculating cell, biovolume and carbon concentration per liter.

- custom_images:

  (Optional) A character vector of image filenames in the format
  DYYYYMMDDTHHMMSS_IFCBXXX_ZZZZZ(.png), where "XXX" represents the IFCB
  number and "ZZZZZ" represents the ROI number. These filenames should
  match the `roi_number` assignment in the `feature_files` and can be
  used as a substitute for classification files.

- custom_classes:

  (Optional) A character vector of corresponding class labels for
  `custom_images`.

- custom_cell_counts:

  (Optional) An integer vector of raw per-ROI chain counts corresponding
  to `custom_images` by position, as produced by the diatom chain
  counter (the `cell_count` data in `.mat`/`.h5`/`.csv` classification
  files). Sentinel values (`-1`, `0`) and `NA` are allowed and resolved
  exactly as when reading `class_files`. Requires
  `use_cell_counts = TRUE`. Passed to `ifcb_extract_biovolumes`.
  Default: NULL.

- micron_factor:

  Conversion factor from microns per pixel (default: 1/3.4).

- diatom_class:

  A character vector of diatom class names in the World Register of
  Marine Species (WoRMS). Default is "Bacillariophyceae".

- diatom_include:

  Optional character vector of class names that should always be treated
  as diatoms, overriding the boolean result of `ifcb_is_diatom`.
  Default: NULL.

- marine_only:

  Logical. If TRUE, restricts the WoRMS search to marine taxa only.
  Default is FALSE.

- diatom_equation:

  A character string selecting which Menden-Deuer and Lessard (2000)
  carbon-to-volume relationship to apply to diatoms. `"large"` (default)
  uses the large-diatom (\> 3000 micron^3) equation, matching the
  `ifcb-analysis` convention. `"all"` uses the all-sizes diatom
  equation, which assigns more carbon to small cells. `"auto"` selects
  between them per volume (large-diatom above 3000 micron^3, all-sizes
  at or below), keeping each in its calibrated range at the cost of a
  discontinuity at the boundary, where predicted carbon falls from about
  190 to 135 pgC as volume increases. Note that biovolume is measured
  per region of interest (ROI/image), not per cell, so chains of small
  cells register a large ROI biovolume unless
  `carbon_conversion = "cell"` is used. Passed to
  `ifcb_extract_biovolumes`.

- threshold:

  A character string controlling which classification to use. `"opt"`
  (default) uses the threshold-applied classification, where predictions
  below the per-class optimal threshold are labeled `"unclassified"`.
  Any other value (e.g. `"all"`) uses the raw winning class without any
  threshold applied.

- feature_recursive:

  Logical. If TRUE, the function will search for feature files
  recursively within the `feature_folder`. Default is TRUE.

- class_recursive:

  Logical. If TRUE, the function will search for classification files
  recursively when `class_files` is a folder. Default is TRUE.

- hdr_recursive:

  Logical. If TRUE, the function will search for HDR files recursively
  within the `hdr_folder` (if provided). Default is TRUE.

- drop_zero_volume:

  Logical. If `TRUE`, rows where `Biovolume` equals zero (e.g.,
  artifacts such as smudges on the flow cell) are removed. Default:
  `FALSE`.

- feature_version:

  Optional numeric or character version to filter feature files by (e.g.
  2 for "\_v2"). Default is NULL (no filtering). A sample with more than
  one feature file (e.g. both `_fea_v2.csv` and `_fea_v4.csv`) is an
  error, since its ROIs would be counted twice; set `feature_version` to
  select one.

- use_cell_counts:

  Logical. If `TRUE`, reads the optional per-ROI `cell_count` data
  stored by the diatom chain counter in `.mat`/`.h5`/`.csv`
  classification files and adds `cell_counts` (and
  `cell_counts_per_liter` when `hdr_folder` is supplied) to the output,
  reporting cell abundance alongside ROI counts. Supported with
  automated `class_files`, or with `custom_images` when the counts are
  supplied via `custom_cell_counts`. The function aborts if enabled but
  no chain-count data is available. For chain-length statistics (mean,
  median, max chain length) use
  [`ifcb_summarize_cell_counts`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_summarize_cell_counts.md).
  Note that `cell_counts` here is summed only over ROIs that also have
  matching feature (biovolume) data (the same ROI population as
  `counts`);
  [`ifcb_summarize_cell_counts`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_summarize_cell_counts.md)
  instead sums over all classified ROIs, so the two abundance totals can
  differ. Default is `FALSE`.

- single_cell_values:

  Integer vector of `cell_count` values that should be treated as a
  single cell when computing `cell_counts`. Default is `c(-1, 0)`, i.e.
  ROIs that were not counted (`-1`) and ROIs where no cells were
  detected (`0`) each count as one cell. Values not listed are used
  verbatim. Only used when `use_cell_counts = TRUE`.

- carbon_conversion:

  A character string controlling how the Menden-Deuer and Lessard (2000)
  relationships are applied. `"roi"` (default) applies the selected
  equation once to the whole ROI biovolume, matching the `ifcb-analysis`
  convention and reproducing previous results exactly. `"cell"` applies
  it to the per-cell volume and sums over the chain, which is how the
  relationships are defined; it requires `use_cell_counts = TRUE`.
  `carbon_ug` remains a per-class total in both cases. Unlike
  `cell_counts`, it is not `NA` for a sample whose classification file
  carries no `cell_count` data: those ROIs are converted as single
  cells, which is the value reported today rather than an unknown. See
  [`ifcb_extract_biovolumes`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_extract_biovolumes.md)
  for the full rationale.

- use_python:

  Logical. If `TRUE`, attempts to read the `.mat` file using a
  Python-based method. Default is `FALSE`.

- verbose:

  A logical indicating whether to print progress messages. Default is
  TRUE.

- mat_folder:

  **\[deprecated\]** Use `class_files` instead.

- mat_files:

  **\[deprecated\]** Use `class_files` instead.

- mat_recursive:

  **\[deprecated\]** Use `class_recursive` instead.

## Value

A data frame summarizing aggregated biovolume and carbon content per
class per sample. Columns include 'sample', 'classifier', 'class',
'biovolume_mm3', 'carbon_ug', 'ml_analyzed', 'biovolume_mm3_per_liter',
and 'carbon_ug_per_liter'. When `use_cell_counts = TRUE`, the cell
abundance columns 'cell_counts' (and 'cell_counts_per_liter' when
`hdr_folder` is provided) are also included. `cell_counts` is `NA` for a
sample whose classification file carries no `cell_count` data, since the
cell total is unknown there; it is not reported as `0`, which would be
indistinguishable from a taxon that was genuinely absent.

## Details

This function performs the following steps:

1.  Extracts biovolumes and carbon content from feature and
    classification results using `ifcb_extract_biovolumes`.

2.  Optionally incorporates volume data from HDR files to calculate
    volume analyzed per sample.

3.  Computes biovolume and carbon content per liter of sample analyzed.

The classification or manual annotation files are generated by the
`ifcb-analysis` repository (Sosik and Olson 2007). Users can optionally
provide a **custom classification** by supplying a vector of image
filenames (`custom_images`) along with corresponding class labels
(`custom_classes`). This allows summarization of biovolume and carbon
content without requiring classification or manual annotation files
(e.g. results from a CNN model).

Biovolumes are converted to carbon according to Menden-Deuer and Lessard
2000 for individual regions of interest (ROI), applying different
conversion factors to diatoms and non-diatom protists. The diatom
relationship is selected with `diatom_equation` (`"large"`, the default,
or `"all"`). If provided, the function also incorporates sample volume
data from HDR files to compute biovolume and carbon content per liter of
sample.

If `use_python = TRUE`, the function tries to read the `.mat` file using
[`ifcb_read_mat()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_read_mat.md),
which relies on `SciPy`. This approach may be faster than the default R
reader, especially for large `.mat` files. To enable this functionality,
ensure Python is properly configured with the required dependencies. You
can initialize the Python environment and install necessary packages
using
[`ifcb_py_install()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_py_install.md).

## References

Menden-Deuer Susanne, Lessard Evelyn J., (2000), Carbon to volume
relationships for dinoflagellates, diatoms, and other protist plankton,
Limnology and Oceanography, 45(3), 569-579, doi:
10.4319/lo.2000.45.3.0569.

Sosik, H. M. and Olson, R. J. (2007), Automated taxonomic classification
of phytoplankton sampled with imaging-in-flow cytometry. Limnol.
Oceanogr: Methods 5, 204–216.

Groves, G. J. J., Arthur, G., Bresnan, E., Whyte, C., Arce, P. and
Davidson, K. (2026), Automatic enumeration of chains of marine diatoms
using "You Only Look Once" - a machine learning approach. Journal of
Plankton Research, 48(2), fbaf064, doi: 10.1093/plankt/fbaf064.

## See also

[`ifcb_summarize_cell_counts`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_summarize_cell_counts.md)
[`ifcb_extract_biovolumes`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_extract_biovolumes.md)
<https://github.com/nodc-sweden/ifcb-pytorch-classify>

## Examples

``` r
if (FALSE) { # \dontrun{
# Example usage:
ifcb_summarize_biovolumes("path/to/features", "path/to/classified",
                          hdr_folder = "path/to/hdr")

# Using custom classification result:
images <- c("D20220522T003051_IFCB134_00002",
            "D20220522T003051_IFCB134_00003")
classes <- c("Mesodinium_rubrum",
             "Mesodinium_rubrum")

ifcb_summarize_biovolumes(feature_folder = "path/to/features",
                          hdr_folder = "path/to/hdr",
                          custom_images = images,
                          custom_classes = classes)
} # }
```
