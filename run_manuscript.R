# Open RE_SPEECH_Nature_Communications.Rproj before running.
local({
  if (!file.exists("DESCRIPTION") || !file.exists("analysis/manuscript/00_inputs.R"))
    stop("Open the RE-SPEECH RStudio project, then source('run_manuscript.R').")
  required <- trimws(strsplit(read.dcf("DESCRIPTION")[1, "Imports"], ",")[[1]])
  missing <- required[!vapply(required, requireNamespace, logical(1), quietly=TRUE)]
  if (length(missing)) stop("Missing packages: ",paste(missing,collapse=", "),
                            ". Run source('setup.R') once.")
  if (!file.exists("data/re_speech_coded.csv"))
    stop("Missing data/re_speech_coded.csv. See data/README.md.")
  if (!file.exists("data/figure_1_coded.csv"))
    stop("Missing data/figure_1_coded.csv: original behavioral figure inputs are required.")
  for (script in c("00_inputs.R","01_tables.R","02_figure_1.R","03_supplementary_figures.R")) {
    message("Running ",script)
    sys.source(file.path("analysis","manuscript",script), envir=environment())
  }
  versions <- data.frame(package=required,
    version=vapply(required,function(p) as.character(utils::packageVersion(p)),character(1)))
  write.csv(versions,file.path(out,"package_versions.csv"),row.names=FALSE)
  inputs <- c("data/re_speech_coded.csv","data/figure_1_coded.csv")
  writeLines(paste(inputs,unname(tools::md5sum(inputs))),
             file.path(out,"input_checksum.txt"))
  sys.source("R/audit_data.R",envir=environment())
  audit_data(out)
  source("R/results_index.R",local=TRUE)
  write_results_index(out)
  message("Open results/behavioral/index.html to browse the results.")
})
