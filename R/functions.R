condition_levels <- c("BT09", "BT06", "BT03", "OT", "AT03", "AT06", "AT09")
side_levels <- c("LEFT", "RIGHT")

cdi_features <- c(
  "ArticulationRate.text.", "HNR.phonationA.", "LTAS_skew_read",
  "MPT.phonationA.", "stdF0.text.", "Int_std_read", "VOT.ddk."
)

features_to_invert <- c(
  "ArticulationRate.text.", "HNR.phonationA.",
  "MPT.phonationA.", "stdF0.text.", "Int_std_read"
)

assert_columns <- function(data, columns, label = deparse(substitute(data))) {
  missing <- setdiff(columns, names(data))
  if (length(missing)) {
    stop(label, " is missing required column(s): ", paste(missing, collapse = ", "))
  }
  invisible(data)
}

standardize_analysis_data <- function(data) {
  assert_columns(data, c("subject_id", "side", "condition", "globalscore"))
  data %>%
    dplyr::mutate(
      subject_id = factor(as.character(subject_id)),
      side = factor(toupper(as.character(side)), levels = side_levels),
      condition = toupper(as.character(condition)),
      condition = dplyr::recode(
        condition,
        "09BT" = "BT09", "06BT" = "BT06", "03BT" = "BT03",
        "03AT" = "AT03", "06AT" = "AT06", "09AT" = "AT09"
      ),
      gender = if ("gender" %in% names(data)) factor(gender) else NULL,
      language = if ("language" %in% names(data)) factor(language) else NULL,
      most_affect_side = if ("most_affect_side" %in% names(data))
        factor(most_affect_side) else NULL
    )
}

experimental_data <- function(data) {
  data %>%
    dplyr::filter(condition %in% condition_levels) %>%
    dplyr::mutate(condition = factor(condition, levels = condition_levels)) %>%
    droplevels()
}

fit_complete_case_lmer <- function(formula, data, reml = TRUE) {
  variables <- all.vars(formula)
  assert_columns(data, variables)
  model_data <- data %>%
    dplyr::select(dplyr::all_of(variables)) %>%
    tidyr::drop_na() %>%
    droplevels()
  if (!nrow(model_data)) stop("No complete rows remain for model: ", deparse(formula))
  model <- lmerTest::lmer(
    formula,
    data = model_data,
    REML = reml,
    control = lme4::lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))
  )
  attr(model, "analysis_n") <- nrow(model_data)
  attr(model, "analysis_subjects") <- dplyr::n_distinct(model_data$subject_id)
  model
}

model_sample <- function(model) {
  tibble::tibble(
    observations = attr(model, "analysis_n"),
    participants = attr(model, "analysis_subjects"),
    singular = lme4::isSingular(model, tol = 1e-4)
  )
}

derive_testing_sequence <- function(data) {
  assert_columns(data, c("subject_id", "side", "visit"))

  if ("testing_sequence" %in% names(data)) {
    sequence_table <- data %>%
      dplyr::distinct(subject_id, testing_sequence) %>%
      dplyr::mutate(testing_sequence = toupper(as.character(testing_sequence)))
  } else {
    sequence_table <- data %>%
      dplyr::filter(side %in% side_levels, !is.na(visit)) %>%
      dplyr::group_by(subject_id, side) %>%
      dplyr::summarise(first_visit = min(as.numeric(visit)), .groups = "drop") %>%
      tidyr::pivot_wider(names_from = side, values_from = first_visit) %>%
      dplyr::mutate(
        testing_sequence = dplyr::case_when(
          LEFT < RIGHT ~ "LEFT_FIRST",
          RIGHT < LEFT ~ "RIGHT_FIRST",
          TRUE ~ NA_character_
        )
      ) %>%
      dplyr::select(subject_id, testing_sequence)
  }

  ambiguous <- sequence_table %>%
    dplyr::filter(is.na(testing_sequence) |
                    !testing_sequence %in% c("LEFT_FIRST", "RIGHT_FIRST"))
  if (nrow(ambiguous)) {
    stop("Testing sequence is missing or ambiguous for participant(s): ",
         paste(as.character(ambiguous$subject_id), collapse = ", "),
         ". Resolve this against the source record before analysis.")
  }

  sequence_table %>%
    dplyr::mutate(testing_sequence = factor(
      testing_sequence, levels = c("LEFT_FIRST", "RIGHT_FIRST")
    ))
}

leave_one_subject_out <- function(formula, data) {
  variables <- all.vars(formula)
  assert_columns(data, variables)
  model_data <- data %>%
    dplyr::select(dplyr::all_of(variables)) %>%
    tidyr::drop_na() %>%
    droplevels()
  outcome <- all.vars(formula)[1]
  ids <- levels(model_data$subject_id)

  predictions <- purrr::map_dfr(ids, function(held_out_id) {
    training <- dplyr::filter(model_data, subject_id != held_out_id) %>% droplevels()
    testing <- dplyr::filter(model_data, subject_id == held_out_id)
    fitted_model <- lme4::lmer(
      formula, data = training, REML = TRUE,
      control = lme4::lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))
    )
    tibble::tibble(
      subject_id = held_out_id,
      observed = testing[[outcome]],
      predicted = stats::predict(
        fitted_model, newdata = testing, re.form = NA, allow.new.levels = TRUE
      )
    )
  })

  errors <- predictions$observed - predictions$predicted
  metrics <- tibble::tibble(
    observations = nrow(predictions),
    participants = dplyr::n_distinct(predictions$subject_id),
    mae = mean(abs(errors)),
    rmse = sqrt(mean(errors^2)),
    spearman_rho = stats::cor(
      predictions$observed, predictions$predicted,
      method = "spearman", use = "complete.obs"
    )
  )
  list(predictions = predictions, metrics = metrics)
}

mean_ci <- function(data, outcome, groups) {
  data %>%
    dplyr::group_by(dplyr::across(dplyr::all_of(groups))) %>%
    dplyr::summarise(
      n = sum(!is.na(.data[[outcome]])),
      mean = mean(.data[[outcome]], na.rm = TRUE),
      sd = stats::sd(.data[[outcome]], na.rm = TRUE),
      se = sd / sqrt(n),
      lower = mean - stats::qt(.975, pmax(n - 1, 1)) * se,
      upper = mean + stats::qt(.975, pmax(n - 1, 1)) * se,
      .groups = "drop"
    )
}

make_cdi <- function(data, denominator_floor = 0) {
  assert_columns(data, c("subject_id", "side", "condition", cdi_features))
  aligned <- data %>%
    dplyr::mutate(
      dplyr::across(dplyr::all_of(features_to_invert), ~ -.x)
    )

  off <- aligned %>%
    dplyr::filter(condition == "ZERO") %>%
    dplyr::group_by(subject_id, side) %>%
    dplyr::summarise(
      dplyr::across(dplyr::all_of(cdi_features), ~ mean(.x, na.rm = TRUE)),
      .groups = "drop"
    ) %>%
    dplyr::rename_with(~ paste0(.x, "_OFF"), dplyr::all_of(cdi_features))

  result <- aligned %>% dplyr::left_join(off, by = c("subject_id", "side"))
  for (feature in cdi_features) {
    off_name <- paste0(feature, "_OFF")
    norm_name <- paste0(feature, "_norm")
    floor_value <- if (length(denominator_floor) == 1L) {
      denominator_floor
    } else if (!is.null(names(denominator_floor)) && feature %in% names(denominator_floor)) {
      denominator_floor[[feature]]
    } else {
      stop("denominator_floor must be a scalar or a named value for every CDI feature")
    }
    denominator <- pmax(abs(result[[off_name]]), floor_value)
    result[[norm_name]] <- 100 * (result[[feature]] - result[[off_name]]) / denominator
  }

  norm_columns <- paste0(cdi_features, "_norm")
  result %>%
    dplyr::rowwise() %>%
    dplyr::mutate(
      globalscore_recomputed = mean(dplyr::c_across(dplyr::all_of(norm_columns)),
                                    na.rm = TRUE),
      cdi_features_available = sum(!is.na(dplyr::c_across(dplyr::all_of(norm_columns))))
    ) %>%
    dplyr::ungroup()
}

off_denominator_table <- function(data) {
  assert_columns(data, c("subject_id", "side", "condition", cdi_features))
  data %>%
    dplyr::filter(condition == "ZERO") %>%
    dplyr::select(subject_id, side, dplyr::all_of(cdi_features)) %>%
    tidyr::pivot_longer(dplyr::all_of(cdi_features), names_to = "feature",
                        values_to = "off_value") %>%
    dplyr::group_by(feature) %>%
    dplyr::summarise(
      n = sum(!is.na(off_value)),
      minimum_absolute = min(abs(off_value), na.rm = TRUE),
      q1_absolute = stats::quantile(abs(off_value), .25, na.rm = TRUE),
      median_absolute = stats::median(abs(off_value), na.rm = TRUE),
      q3_absolute = stats::quantile(abs(off_value), .75, na.rm = TRUE),
      maximum_absolute = max(abs(off_value), na.rm = TRUE),
      .groups = "drop"
    )
}

safe_write_xlsx <- function(named_list, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  writexl::write_xlsx(named_list, path)
  invisible(path)
}
