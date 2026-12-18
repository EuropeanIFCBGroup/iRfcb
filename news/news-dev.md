# Version dev

## iRfcb (development version)

### New features

- [`ifcb_extract_biovolumes()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_extract_biovolumes.md)
  and
  [`ifcb_summarize_biovolumes()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_summarize_biovolumes.md)
  gain a `custom_cell_counts` argument, so `use_cell_counts = TRUE` (and
  with it `carbon_conversion = "cell"`) now works with
  `custom_images`/`custom_classes`, which previously could not use
  chain-count abundance or per-cell carbon at all. The counts are
  matched to `custom_images` by position and follow the same semantics
  as counts read from classification files, including `NA` marking a ROI
  without chain-count data, which makes the affected sample’s
  `cell_counts` `NA` rather than a silent partial sum. Invalid input
  (wrong length, all-`NA`, counts without `custom_images` or without
  `use_cell_counts = TRUE`) fails with an error saying what to change.

- The SHARK column template
  ([`ifcb_get_shark_colnames()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_get_shark_colnames.md)
  and
  [`ifcb_get_shark_example()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_get_shark_example.md))
  gains a `COUNT_UNIT` column after `IMAGE_COUNT`, giving the unit
  `COUNT` and `ABUND` are reported in, such as `cell`, `chain`,
  `colony`, `filament` or `coenobium`. The column is optional and is not
  part of the `minimal = TRUE` template.

### Minor improvements and fixes

- `.h5` classification files are read several times faster, by skipping
  a full garbage collection per file.
- A damaged or incomplete `.h5` classification file now stops with an
  error naming the file and what is wrong with it, instead of a
  misleading `class_labels_auto does not exist` or a raw HDF5 error.
- Fixed the scores of single-class `.h5` classification files being read
  transposed.
- [`ifcb_merge_manual()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_merge_manual.md)
  no longer relabels annotations when `skip_class` is used. Dropping the
  skipped classes shifted the index of every class after them, so ROIs
  in the additions files ended up under the wrong class. ROIs annotated
  with a skipped class are now left unannotated (`NaN`), unless the
  class also exists in the base set.
- [`ifcb_extract_biovolumes()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_extract_biovolumes.md)
  and
  [`ifcb_summarize_biovolumes()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_summarize_biovolumes.md)
  now use `class_files` when both `class_files` and
  `custom_images`/`custom_classes` are supplied, as the documentation
  and the warning have always said. Previously the custom classification
  was used instead.
- [`ifcb_get_ferrybox_data()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_get_ferrybox_data.md)
  now returns one row per input timestamp. Repeated timestamps, and
  timestamps rounding to the same minute, were previously collapsed into
  a single row, so the result no longer lined up with the input.
- [`ifcb_summarize_png_metadata()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_summarize_png_metadata.md)
  now joins feature files of any version. Only `_fea_v2.csv` files were
  matched, so features from `_fea_v4.csv` or `_features_v4.csv` files
  were returned as `NA`.
- [`ifcb_download_dashboard_data()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_download_dashboard_data.md)
  now retries a failed download once per attempt. A single failure in a
  batch previously used up several attempts at once, and slept between
  each, so `max_retries` was rarely honoured.
- [`ifcb_psd()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_psd.md)
  now runs with its default arguments. Flag thresholds left at `NULL`
  were passed on to Python, where the comparison failed, and
  `plot_folder` failed when no sample was flagged.
- [`ifcb_annotate_batch()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_annotate_batch.md)
  now creates manual files for new samples when `manual_output` differs
  from `manual_folder`, and updates files found in subfolders with
  `manual_recursive = TRUE`. Both previously stopped with “Manual file
  not found”.
- [`ifcb_read_summary()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_read_summary.md)
  no longer depends on `use_python` for the orientation of the class
  matrices. `use_python = TRUE` failed when the file was read by the
  native reader after all, for a summary supplied as a list, for a
  summary holding several samples, and with `biovolume = TRUE`.
- [`ifcb_volume_analyzed()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_volume_analyzed.md)
  now accepts URLs to `.hdr` files, as documented. They were rejected as
  missing files.
- [`ifcb_summarize_png_counts()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_summarize_png_counts.md)
  no longer fails when only some samples have a header file in
  `hdr_folder`, or when a class folder holds no images. The `time`
  column is now an `hms` value whether or not `hdr_folder` is supplied;
  with `hdr_folder` it used to be a character string.
- [`ifcb_zip_matlab()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_zip_matlab.md)
  now includes `MANIFEST.txt` in the archive when no `readme_file` is
  supplied.
- [`ifcb_zip_matlab()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_zip_matlab.md),
  [`ifcb_zip_pngs()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_zip_pngs.md),
  [`ifcb_zip_images_by_class()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_zip_images_by_class.md)
  and
  [`split_large_zip()`](https://europeanifcbgroup.github.io/iRfcb/reference/split_large_zip.md)
  now stage their files in a folder of their own, removed when the
  function exits. They used fixed folders in the session temporary
  directory, so files left behind by a failed run could end up in the
  next archive.
- An empty `.adc` file, as written for a sample that never triggered, is
  now read as a sample without ROIs instead of stopping with “no lines
  available in input”.
  [`ifcb_volume_analyzed()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_volume_analyzed.md)
  falls back to the header values, as the MATLAB reference does, so
  [`ifcb_qc_sample()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_qc_sample.md)
  now reports and checks a volume for such a sample instead of leaving
  `volume_ok` as `NA`.
  [`ifcb_annotate_batch()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_annotate_batch.md)
  skips the sample with a warning and
  `ifcb_download_dashboard_data(convert_adc = TRUE)` leaves the file
  alone.
- [`ifcb_extract_biovolumes()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_extract_biovolumes.md)
  and
  [`ifcb_summarize_biovolumes()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_summarize_biovolumes.md)
  now stop when a sample has more than one feature file, such as both
  `_fea_v2.csv` and `_fea_v4.csv`, instead of counting its ROIs twice.
  Set `feature_version` to select one.
- [`ifcb_is_in_basin()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_is_in_basin.md)
  and
  [`ifcb_which_basin()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_which_basin.md)
  now return `NA` for points with a missing latitude or longitude
  instead of stopping, like
  [`ifcb_is_near_land()`](https://europeanifcbgroup.github.io/iRfcb/reference/ifcb_is_near_land.md).
