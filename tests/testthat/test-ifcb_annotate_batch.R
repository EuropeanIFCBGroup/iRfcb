test_that("ifcb_annotate_batch creates and updates mat files as expected", {

  # Create a temporary directory for the manual_folder
  manual_folder <- file.path(tempdir(), "manual_folder")
  out_folder <- file.path(tempdir(), "out")
  new_folder <- file.path(tempdir(), "new")
  dir.create(out_folder, showWarnings = FALSE)

  # Extract the files
  unzip(test_path("test_data/test_data.zip"),
        files = c("test_data/manual/D20220522T003051_IFCB134.mat",
                  "test_data/config/class2use.mat",
                  "test_data/data/D20220522T003051_IFCB134.adc"),
        exdir = manual_folder,
        junkpaths = TRUE)

  adc_folder <- file.path(manual_folder, "2022", "D20220522")

  if (!dir.exists(adc_folder)) {
    dir.create(adc_folder, recursive = TRUE)
  }

  file.copy(file.path(manual_folder, "D20220522T003051_IFCB134.adc"),
            file.path(adc_folder, "D20220522T003051_IFCB134.adc"))

  # Create a new file
  expect_warning(ifcb_annotate_batch(png_images = c("D20220522T003051_IFCB134_00002.png",
                                                    "D20220522T003051_IFCB134_00003.png"),
                                     class = "Nodularia_spumigena",
                                     manual_folder = new_folder,
                                     adc_files = manual_folder,
                                     class2use_file = file.path(manual_folder, "class2use.mat")),
                 "More than one")

  classlist <- ifcb_get_mat_variable(file.path(new_folder, "D20220522T003051_IFCB134.mat"),
                                     "classlist")

  expect_equal(nrow(classlist), 3)

  # Update existing file
  ifcb_annotate_batch(png_images = c("D20220522T003051_IFCB134_00002.png",
                                     "D20220522T003051_IFCB134_00003.png"),
                      class = "Nodularia_spumigena",
                      manual_folder = manual_folder,
                      adc_files = manual_folder,
                      class2use_file = file.path(manual_folder, "class2use.mat"))

  classlist_new <- ifcb_get_mat_variable(file.path(manual_folder, "D20220522T003051_IFCB134.mat"),
                                         "classlist")


  expect_equal(classlist_new[,2], c(NaN, 10, 10))

  # Clean up
  unlink(out_folder, recursive = TRUE)
  unlink(manual_folder, recursive = TRUE)
  unlink(new_folder, recursive = TRUE)
  unlink(adc_folder, recursive = TRUE)
})

test_that("ifcb_annotate_batch handles errors gracefully", {
  # Create a temporary directory for the manual_folder
  manual_folder <- file.path(tempdir(), "manual_folder")
  out_folder <- file.path(tempdir(), "out")
  new_folder <- file.path(tempdir(), "new")
  dir.create(out_folder, showWarnings = FALSE)

  # Extract the files
  unzip(test_path("test_data/test_data.zip"),
        files = c("test_data/manual/D20220522T003051_IFCB134.mat",
                  "test_data/config/class2use.mat",
                  "test_data/data/D20220522T003051_IFCB134.adc"),
        exdir = manual_folder,
        junkpaths = TRUE)

  adc_folder <- file.path(manual_folder, "2022", "D20220522")

  if (!dir.exists(adc_folder)) {
    dir.create(adc_folder, recursive = TRUE)
  }

  copy <- file.copy(file.path(manual_folder, "D20220522T003051_IFCB134.adc"),
                    file.path(adc_folder, "D20220522T003051_IFCB134.adc"))

  # Expect warning for non exisiting class2use file
  lifecycle::expect_deprecated(ifcb_annotate_batch(png_images = c("D20220522T003051_IFCB134_00002.png",
                                                  "D20220522T003051_IFCB134_00003.png"),
                                   class = "Nodularia_spumigena",
                                   manual_folder = manual_folder,
                                   adc_folder = manual_folder,
                                   class2use_file = file.path(manual_folder, "class2use.mat")))

  # Expect error for non exisiting class2use file
  expect_error(ifcb_annotate_batch(png_images = c("D20220522T003051_IFCB134_00002.png",
                                                  "D20220522T003051_IFCB134_00003.png"),
                                   class = "Nodularia_spumigena",
                                   manual_folder = new_folder,
                                   adc_files = manual_folder,
                                   class2use_file = file.path(manual_folder, "non_exisiting_file")),
               "does not exist")

  # Expect error for non exisiting class
  expect_error(ifcb_annotate_batch(png_images = c("D20220522T003051_IFCB134_00002.png",
                                                  "D20220522T003051_IFCB134_00003.png"),
                                   class = "non_exisiting_class",
                                   manual_folder = new_folder,
                                   adc_files = manual_folder,
                                   class2use_file = file.path(manual_folder, "class2use.mat")),
               "not found in")

  unlink(adc_folder, recursive = TRUE)
  unlink(file.path(manual_folder, "D20220522T003051_IFCB134.adc"))

  # Expect error for non exisiting class
  expect_warning(ifcb_annotate_batch(png_images = c("D20220522T003051_IFCB134_00002.png",
                                                    "D20220522T003051_IFCB134_00003.png"),
                                     class = "Nodularia_spumigena",
                                     manual_folder = new_folder,
                                     adc_files = manual_folder,
                                     class2use_file = file.path(manual_folder, "class2use.mat")),
                 "ADC file not found for sample")

  # Clean up
  unlink(out_folder, recursive = TRUE)
  unlink(manual_folder, recursive = TRUE)
  unlink(new_folder, recursive = TRUE)
})

test_that("ifcb_annotate_batch creates new files in a separate manual_output", {
  base <- tempfile("annotate_batch_output_")
  manual_folder <- file.path(base, "manual")
  manual_output <- file.path(base, "output")
  data_folder <- file.path(base, "data")
  dir.create(data_folder, recursive = TRUE)
  on.exit(unlink(base, recursive = TRUE), add = TRUE)

  unzip(test_path("test_data/test_data.zip"),
        files = c("test_data/config/class2use.mat",
                  "test_data/data/D20220522T003051_IFCB134.adc"),
        exdir = data_folder, junkpaths = TRUE)

  ifcb_annotate_batch(png_images = "D20220522T003051_IFCB134_00002.png",
                      class = "Nodularia_spumigena",
                      manual_folder = manual_folder,
                      adc_files = file.path(data_folder, "D20220522T003051_IFCB134.adc"),
                      class2use_file = file.path(data_folder, "class2use.mat"),
                      manual_output = manual_output)

  classlist <- ifcb_get_mat_variable(file.path(manual_output, "D20220522T003051_IFCB134.mat"),
                                     "classlist")
  expect_equal(classlist[, 2], c(1, 10, 1))
  expect_length(list.files(manual_folder), 0)
})

test_that("ifcb_annotate_batch updates files found in subfolders with manual_recursive", {
  base <- tempfile("annotate_batch_recursive_")
  manual_folder <- file.path(base, "manual")
  sub_folder <- file.path(manual_folder, "2022")
  manual_output <- file.path(base, "output")
  dir.create(sub_folder, recursive = TRUE)
  on.exit(unlink(base, recursive = TRUE), add = TRUE)

  unzip(test_path("test_data/test_data.zip"),
        files = c("test_data/config/class2use.mat",
                  "test_data/data/D20220522T003051_IFCB134.adc"),
        exdir = base, junkpaths = TRUE)
  unzip(test_path("test_data/test_data.zip"),
        files = "test_data/manual/D20220522T003051_IFCB134.mat",
        exdir = sub_folder, junkpaths = TRUE)

  ifcb_annotate_batch(png_images = "D20220522T003051_IFCB134_00003.png",
                      class = "Nodularia_spumigena",
                      manual_folder = manual_folder,
                      adc_files = file.path(base, "D20220522T003051_IFCB134.adc"),
                      class2use_file = file.path(base, "class2use.mat"),
                      manual_output = manual_output,
                      manual_recursive = TRUE)

  classlist <- ifcb_get_mat_variable(file.path(manual_output, "D20220522T003051_IFCB134.mat"),
                                     "classlist")
  expect_equal(classlist[3, 2], 10)
})

test_that("ifcb_annotate_batch skips a sample whose ADC file is empty", {
  base <- tempfile("annotate_batch_empty_")
  dir.create(base)
  on.exit(unlink(base, recursive = TRUE), add = TRUE)

  unzip(test_path("test_data/test_data.zip"),
        files = "test_data/config/class2use.mat", exdir = base, junkpaths = TRUE)
  adc_file <- file.path(base, "D20220522T003051_IFCB134.adc")
  file.create(adc_file)

  expect_warning(
    ifcb_annotate_batch(png_images = "D20220522T003051_IFCB134_00002.png",
                        class = "Nodularia_spumigena",
                        manual_folder = file.path(base, "manual"),
                        adc_files = adc_file,
                        class2use_file = file.path(base, "class2use.mat")),
    "empty"
  )
  expect_length(list.files(file.path(base, "manual")), 0)
})

test_that("ifcb_annotate_batch keeps annotations from earlier calls", {
  base <- tempfile("annotate_batch_repeat_")
  manual_folder <- file.path(base, "manual")
  sub_folder <- file.path(manual_folder, "2022")
  manual_output <- file.path(base, "output")
  dir.create(sub_folder, recursive = TRUE)
  on.exit(unlink(base, recursive = TRUE), add = TRUE)

  sample <- "D20220522T003051_IFCB134"
  unzip(test_path("test_data/test_data.zip"),
        files = c("test_data/config/class2use.mat",
                  paste0("test_data/data/", sample, ".adc")),
        exdir = base, junkpaths = TRUE)

  annotate <- function(roi, ...) {
    ifcb_annotate_batch(png_images = sprintf("%s_%05d.png", sample, roi),
                        class = "Nodularia_spumigena",
                        manual_folder = manual_folder,
                        adc_files = file.path(base, paste0(sample, ".adc")),
                        class2use_file = file.path(base, "class2use.mat"), ...)
  }
  classes <- function(folder) {
    ifcb_get_mat_variable(file.path(folder, paste0(sample, ".mat")), "classlist")[2:3, 2]
  }

  # A new sample with a separate output folder
  annotate(2, manual_output = manual_output)
  annotate(3, manual_output = manual_output)
  expect_equal(classes(manual_output), c(10, 10))

  # An existing file in a subfolder is updated where it is, without a second copy
  unzip(test_path("test_data/test_data.zip"),
        files = paste0("test_data/manual/", sample, ".mat"),
        exdir = sub_folder, junkpaths = TRUE)
  annotate(2, manual_recursive = TRUE)
  annotate(3, manual_recursive = TRUE)
  expect_equal(classes(sub_folder), c(10, 10))
  expect_equal(list.files(manual_folder, recursive = TRUE),
               file.path("2022", paste0(sample, ".mat")))

  # With several copies, the one directly in `manual_folder` is updated
  unzip(test_path("test_data/test_data.zip"),
        files = paste0("test_data/manual/", sample, ".mat"),
        exdir = manual_folder, junkpaths = TRUE)
  expect_warning(annotate(2, manual_recursive = TRUE), "More than one manual file")
  expect_equal(classes(manual_folder), c(10, 5))
})
