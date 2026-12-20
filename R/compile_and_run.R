#' @export
complrun <- function(){
  pkgload::load_all()
  devtools::document()
  shiny::runApp()
}