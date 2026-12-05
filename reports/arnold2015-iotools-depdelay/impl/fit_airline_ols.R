#!/usr/bin/env Rscript
# Reimplementation of Arnold et al. (2015), Section 2, pp. 5–6.
# It follows the paper's normalization, model.matrix ordering and chunk-wise
# normal equations (equations 3–4), without materializing airline_mm.io.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("usage: fit_airline_ols.R DATA_DIR")
data_dir <- args[[1L]]
suppressPackageStartupMessages(library(iotools))

col_names <- c(
  "Year", "Month", "DayofMonth", "DayOfWeek", "DepTime", "CRSDepTime",
  "ArrTime", "CRSArrTime", "UniqueCarrier", "FlightNum", "TailNum",
  "ActualElapsedTime", "CRSElapsedTime", "AirTime", "ArrDelay", "DepDelay",
  "Origin", "Dest", "Distance", "TaxiIn", "TaxiOut", "Cancelled",
  "CancellationCode", "Diverted", "CarrierDelay", "WeatherDelay",
  "NASDelay", "SecurityDelay", "LateAircraftDelay"
)
col_classes <- c(
  rep("integer", 8), "character", "integer", "character",
  rep("integer", 5), "character", "character", rep("integer", 4),
  "character", rep("integer", 6)
)
stopifnot(length(col_names) == length(col_classes), length(col_names) == 29L)

normalize_df <- function(x) {
  names(x) <- col_names
  x$DayOfWeek <- factor(x$DayOfWeek, levels = 1:7)
  x$Month <- factor(x$Month, levels = 1:12)
  x$DepTime <- sprintf("%04d", x$DepTime)
  x$DepTime <- as.numeric(substr(x$DepTime, 1, 2)) * 60 +
    as.numeric(substr(x$DepTime, 3, 4))
  x
}

form <- ~ ArrDelay + DayOfWeek + DepTime + DepDelay + Month
xtx <- NULL
xty <- NULL
rows_read <- 0
rows_used <- 0
chunk_lines <- 250000L

for (year in 1988:2008) {
  path <- file.path(data_dir, paste0(year, ".csv.bz2"))
  if (!file.exists(path)) stop("missing input: ", path)
  con <- bzfile(path, open = "rt")
  header <- readLines(con, n = 1L, warn = FALSE)
  if (length(header) != 1L) stop("missing CSV header: ", path)

  repeat {
    lines <- readLines(con, n = chunk_lines, warn = FALSE)
    if (!length(lines)) break
    rows_read <- rows_read + length(lines)
    raw_chunk <- charToRaw(paste(lines, collapse = "\n"))
    dat <- dstrsplit(raw_chunk, sep = ",", col_types = col_classes)
    mm <- model.matrix(form, normalize_df(dat))
    rows_used <- rows_used + nrow(mm)
    chunk_xtx <- crossprod(mm[, -2L, drop = FALSE])
    chunk_xty <- crossprod(mm[, -2L, drop = FALSE], mm[, 2L, drop = FALSE])
    if (is.null(xtx)) {
      xtx <- chunk_xtx
      xty <- chunk_xty
    } else {
      xtx <- xtx + chunk_xtx
      xty <- xty + chunk_xty
    }
    rm(dat, mm, chunk_xtx, chunk_xty, lines)
  }
  close(con)
  message(sprintf("processed %d; rows read=%d; model rows=%d", year,
                  rows_read, rows_used))
}

qr_xtx <- qr(xtx)
keep_vars <- qr_xtx$pivot[seq_len(qr_xtx$rank)]
coefs <- solve(xtx[keep_vars, keep_vars, drop = FALSE],
               xty[keep_vars, , drop = FALSE])
if (!("DepDelay" %in% rownames(coefs))) stop("DepDelay coefficient missing")
cat(sprintf("VALUE ols_depdelay_coefficient %.12f\n", coefs["DepDelay", 1L]))
cat(sprintf("ROWS read=%d modeled=%d\n", rows_read, rows_used))
