#' Format internal cell_type IDs (underscore / hash) for axes and legends.
#'
#' @param x Character vector of IDs (e.g. from `cell_type` column).
#' @return Same-length character vector with spaces, title-style words, and common immune-genomics abbreviations.
#' @examples
#' presentation_cell_type(c("cd4_naive_t_cell", "natural_killer_cell_cd56_bright#immature"))
presentation_cell_type <- function(x) {
  x <- trimws(as.character(x))
  out <- vapply(x, format_one_cell_type, character(1), USE.NAMES = FALSE)
  Encoding(out) <- "UTF-8"
  out
}

format_one_cell_type <- function(s) {
  if (is.na(s) || !nzchar(s)) {
    return(s)
  }
  s <- gsub("#", " · ", s, fixed = TRUE)
  s <- gsub("_", " ", s, fixed = TRUE)
  s <- gsub("\\s+", " ", s)
  words <- strsplit(s, " ", fixed = TRUE)[[1]]
  words <- vapply(words, format_cell_word, character(1))
  paste(words, collapse = " ")
}

format_cell_word <- function(word) {
  if (!nzchar(word)) {
    return(word)
  }
  wl <- tolower(word)

  abbrev <- c(
    "cd4" = "CD4",
    "cd8" = "CD8",
    "cd56" = "CD56",
    "nk" = "NK",
    "ilc" = "ILC",
    "mait" = "MAIT",
    "th1" = "Th1",
    "th17" = "Th17",
    "th22" = "Th22",
    "vd2" = "Vd2",
    "ra" = "RA",
    "iga" = "IgA",
    "igg" = "IgG",
    "igm" = "IgM",
    "m1" = "M1",
    "m2" = "M2",
    "t" = "T",
    "b" = "B",
    "dc" = "DC"
  )

  if (!is.na(abbrev[wl])) {
    return(unname(abbrev[wl]))
  }

  paste0(toupper(substring(wl, 1, 1)), substring(wl, 2))
}
