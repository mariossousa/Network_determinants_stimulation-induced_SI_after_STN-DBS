write_results_index <- function(directory) {
  escape <- function(x) {
    x <- gsub("&","&amp;",x,fixed=TRUE)
    x <- gsub("<","&lt;",x,fixed=TRUE)
    gsub('"',"&quot;",x,fixed=TRUE)
  }
  files <- sort(list.files(directory))
  section <- function(title, pattern) {
    selected <- files[grepl(pattern,files)]
    c(paste0("<h2>",title,"</h2><ul>"),
      vapply(selected,function(f) {
        lab <- label_for_output(tools::file_path_sans_ext(f))
        description <- if(is.null(lab)) "" else paste0("<br><strong>",escape(lab[1]),"</strong><br>",escape(lab[2]))
        paste0('<li><a href="',utils::URLencode(f), '">',escape(f),"</a>",description,"</li>")
      },character(1)),"</ul>")
  }
  writeLines(c(
    '<!doctype html><html lang="en"><meta charset="utf-8"><title>RE-SPEECH results</title>',
    '<style>body{font:16px system-ui;max-width:1000px;margin:40px auto;padding:0 24px;color:#222}li{margin:8px 0}a{color:#24618b}h2{margin-top:32px}</style>',
    '<h1>RE-SPEECH manuscript results</h1>',
    '<p>Behavioral analyses only. Figure 1 uses separately fitted experimental and chronic CDI adjustments, validated against the original saved scores. See the comparison table for remaining discrepancies.</p>',
    '<p><a href="manuscript_reconciliation.csv">Manuscript comparison</a> · <a href="sessionInfo.txt">Software session</a></p>',
    section("Main tables","^Table_[12].*csv$"),
    section("Supplementary tables","^Table_S.*csv$"),
    section("Figures","^Figure_.*(png|pdf)$"),
    section("Figure source data and statistics","^Figure_.*csv$"),
    section("Reproducibility","^(data_audit|reproduction_checks|package_versions|input_checksum|adjustment_recipe).*"),
    "</html>"),file.path(directory,"index.html"))
}
