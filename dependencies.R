#' @export
install_dependencies <- function(){
  install.packages(c(
    "rextendr", "devtools", "usethis",
    "shiny", "bslib", "shinyWidgets", "shinycssloaders", "bsicons", "shinyjs",
    "dplyr", "tidyr", "lubridate", "collapse",
    "plotly", "ggplot2", "reactable",
    "tidytext", "stopwords"
  ))
}

