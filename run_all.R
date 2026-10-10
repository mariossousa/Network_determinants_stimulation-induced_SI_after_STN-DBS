required <- c(
  "broom.mixed", "car", "dplyr", "emmeans", "ggplot2", "here", "knitr",
  "lme4", "lmerTest", "performance", "purrr", "readr", "rmarkdown",
  "stringr", "tibble", "tidyr", "writexl"
)

missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Install the missing packages before running the workflow: ",
       paste(missing, collapse = ", "))
}

input_file <- here::here("data", "re_speech_analysis.csv")
if (!file.exists(input_file)) {
  stop("Missing frozen analysis dataset: ", input_file,
       "\nSee data/README.md for the required schema.")
}

dir.create(here::here("results", "figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(here::here("results", "tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(here::here("results", "models"), recursive = TRUE, showWarnings = FALSE)

notebooks <- c(
  "01_primary_analysis.Rmd",
  "02_testing_order_and_normalization.Rmd",
  "03_imaging_outcomes.Rmd"
)

for (notebook in notebooks) {
  message("Rendering ", notebook)
  rmarkdown::render(
    input = here::here("analysis", notebook),
    output_dir = here::here("results"),
    envir = new.env(parent = globalenv()),
    clean = TRUE,
    quiet = FALSE
  )
}

writeLines(capture.output(sessionInfo()), here::here("results", "sessionInfo.txt"))
message("Analysis complete. Outputs are in: ", here::here("results"))
