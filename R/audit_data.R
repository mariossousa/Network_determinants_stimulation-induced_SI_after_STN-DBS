# Read-only checks of the two frozen inputs. Never repair or impute source values.
audit_data <- function(output_directory) {
  files <- c("re_speech_coded.csv","figure_1_coded.csv")
  inputs <- lapply(files,function(f) read.csv(file.path("data",f),check.names=FALSE,na.strings=c("","NA")))
  names(inputs) <- files
  report <- c("RE-SPEECH input audit", "Pseudonymized data are not anonymous. Sharing approval remains necessary.")
  for (f in files) {
    x <- inputs[[f]]
    stopifnot(all(!is.na(x$subject_id)),all(grepl("^P[0-9]{3}$",x$subject_id)),
              !anyDuplicated(x[c("subject_id","side","condition")]),
              all(x$side %in% c("LEFT","RIGHT")),
              all(x$condition %in% c(condition_levels,"ZERO","BIL","CHRONIC")))
    # All text fields are categorical; reject unexpected text or file paths.
    allowed <- list(subject_id=unique(x$subject_id),side=c("LEFT","RIGHT"),
      condition=c(condition_levels,"ZERO","BIL","CHRONIC"),gender=c("F","M"),
      language=c("DE","FR"),most_affect_side=c("left","right","LEFT","RIGHT"),
      testing_sequence=c("LEFT_FIRST","RIGHT_FIRST"))
    for (v in names(x)[vapply(x,is.character,logical(1))]) {
      if (is.null(allowed[[v]]) || any(!is.na(x[[v]]) & !x[[v]] %in% allowed[[v]]))
        stop("Unexpected text/category in ",f,": ",v,". Review before sharing.")
    }
    numeric_columns <- vapply(x,is.numeric,logical(1))
    stopifnot(!any(vapply(x[numeric_columns],function(z) any(is.infinite(z)),logical(1))))
    report <- c(report,"",f,sprintf("Rows: %d; participants: %d; duplicate keys: 0",nrow(x),length(unique(x$subject_id))),
      "Participant codes and categorical text checks: passed",
      paste("Condition counts:",paste(names(table(x$condition)),table(x$condition),collapse="; ")),
      "Missing values (not silently imputed):",
      paste(names(x),vapply(x,function(z) sum(is.na(z)),integer(1)),sep=": "))
  }
  master <- inputs[[1]]
  figure <- inputs[[2]]
  stopifnot(all(figure$subject_id %in% master$subject_id))
  key <- function(x) paste(x$subject_id,x$side,x$condition,sep="|")
  matched <- match(key(figure),key(master))
  stopifnot(!anyNA(matched))
  raw_difference <- max(abs(figure$globalscore-master$globalscore[matched]),na.rm=TRUE)
  recomputed <- make_cdi(master)$globalscore_recomputed
  finite <- is.finite(master$globalscore) & is.finite(recomputed)
  delta <- max(abs(master$globalscore[finite]-recomputed[finite]))
  stopifnot(any(finite),is.finite(delta),delta<1e-6,raw_difference<1e-6,
    identical(is.finite(master$globalscore),is.finite(recomputed)))
  report <- c(report,"", "Cross-file participant/hemisphere/condition matching: passed",
    sprintf("Maximum raw CDI difference between inputs: %.12g",raw_difference),
    sprintf("Maximum reconstructed versus stored raw CDI difference: %.12g",delta),
    "All finite/missing CDI patterns match reconstruction.",
    "Historical Figure 1 covariates remain separate from later clinical merges.",
    "No direct identifiers, calendar dates or local paths are expected in these schemas.",
    "Exact clinical values may still permit re-identification; this is not a disclosure-risk certification.")
  writeLines(report,file.path(output_directory,"data_audit.txt"))
}
