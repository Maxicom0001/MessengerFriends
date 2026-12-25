#' @export
complrun <- function(){
  if(!file.exists("dep")){
    install_dependencies()
    file.create("dep")
  } 
  pkgload::load_all()
  devtools::document()
  shiny::runApp()
}
