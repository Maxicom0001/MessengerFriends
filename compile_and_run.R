#' @export
complrun <- function(){
  if(!file.exists("dep")){
    install_dependencies()
    file.create("dep")
  } 
  fs::dir_delete(".data/preprocessed")
  pkgload::load_all()
  devtools::document()
  shiny::runApp()
}
