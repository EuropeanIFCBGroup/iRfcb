#' Estimate Volume Analyzed from IFCB Header File
#'
#' This function reads an IFCB header file to extract sample run time and inhibittime,
#' and returns the associated estimate of sample volume analyzed (in milliliters).
#' The function assumes a standard IFCB configuration with a sample syringe operating
#' at 0.25 mL per minute, for IFCB instruments 007 and higher (except 008). This is
#' the R equivalent function of `IFCB_volume_analyzed` from the `ifcb-analysis` repository (Sosik and Olson 2007).
#'
#' @param hdr_file A character vector specifying the path(s) to one or more .hdr files or URLs.
#' @param hdrOnly_flag An optional flag indicating whether to skip ADC file estimation (default is FALSE).
#'   The header values are also used when the ADC file is empty, as for a sample that never triggered.
#' @param flowrate Milliliters per minute for syringe pump (default is 0.25).
#' @return A numeric vector containing the estimated sample volume analyzed for each header file.
#'
#' @export
#' @references Sosik, H. M. and Olson, R. J. (2007), Automated taxonomic classification of phytoplankton sampled with imaging-in-flow cytometry. Limnol. Oceanogr: Methods 5, 204–216.
#' @seealso \url{https://github.com/hsosik/ifcb-analysis}
#' @examples
#' \dontrun{
#' # Example: Estimate volume analyzed from an IFCB header file
#' hdr_file <- "path/to/IFCB_hdr_file.hdr"
#' ml_analyzed <- ifcb_volume_analyzed(hdr_file)
#' print(ml_analyzed)
#' }
ifcb_volume_analyzed <- function(hdr_file, hdrOnly_flag = FALSE, flowrate = 0.25) {

  if (is.character(hdr_file)) {
    hdr_file <- as.list(hdr_file)
  }

  ml_analyzed <- rep(NA, length(hdr_file))

  for (count in seq_along(hdr_file)) {
    # URLs are read directly by ifcb_get_runtime() and
    # ifcb_volume_analyzed_from_adc(), and cannot be checked with file.exists()
    is_url <- startsWith(hdr_file[[count]], "http")

    if (!is_url && !file.exists(hdr_file[[count]])) {
      cli_abort("Cannot open HDR file {.file {hdr_file[[count]]}}: File not found.")
    }
    hdr <- ifcb_get_runtime(hdr_file[[count]])
    runtime <- if (is.null(hdr$runtime)) NA_real_ else hdr$runtime
    inhibittime <- if (is.null(hdr$inhibittime)) NA_real_ else hdr$inhibittime

    if (!hdrOnly_flag) {
      adcfilename <- sub("\\.hdr$", ".adc", hdr_file[[count]])
      if (!is_url && !file.exists(adcfilename)) {
        cli_abort(c(
          "Cannot open ADC file {.file {adcfilename}}: File not found.",
          "i" = "To proceed without the ADC file for volume estimation, set {.code hdrOnly_flag = TRUE}."
        ))
      }
      adc_info <- ifcb_volume_analyzed_from_adc(adcfilename)

      inhibittime_adc <- adc_info$inhibittime
      runtime_adc <- adc_info$runtime

      # The ADC estimate replaces the header value when the two disagree by
      # more than 2%. isTRUE() keeps the header value when the ADC estimate is
      # NA (e.g. an ADC without run/inhibit columns), which is what the MATLAB
      # reference does implicitly: its NaN comparisons are always false.
      if (isTRUE(runtime / runtime_adc < 0.98 && runtime_adc > 0) ||
          isTRUE(runtime / runtime_adc > 1.02 && runtime_adc > 0)) {
        runtime <- runtime_adc
      }
      if (isTRUE(inhibittime / inhibittime_adc < 0.98 && inhibittime_adc > 0) ||
          isTRUE(inhibittime / inhibittime_adc > 1.02 && inhibittime_adc > 0)) {
        inhibittime <- inhibittime_adc
      }
    }

    looktime <- runtime - inhibittime  # seconds
    ml_analyzed[count] <- flowrate * looktime / 60
  }

  return(ml_analyzed)
}
