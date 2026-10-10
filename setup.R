# Run once from the project root. Installs missing packages only.
if (!file.exists("DESCRIPTION")) stop("Open the RE-SPEECH RStudio project first.")
packages <- trimws(strsplit(read.dcf("DESCRIPTION")[1,"Imports"],",")[[1]])
missing <- packages[!vapply(packages,requireNamespace,logical(1),quietly=TRUE)]
if(length(missing)) install.packages(missing,repos="https://cloud.r-project.org")
still_missing <- packages[!vapply(packages,requireNamespace,logical(1),quietly=TRUE)]
if(length(still_missing)) stop("Installation incomplete: ",paste(still_missing,collapse=", "))
message("Packages ready. Run source('run_manuscript.R').")
