pkgload::load_all()
source("dependencies.r")

library(shiny)
library(tidyverse)
library(bslib)

ui <- page_fillable(
  card(
    card_header(
      card_title("Test")
    ),
    markdown("Some text with a [link](https://github.com)."),
    fileInput("file", buttonLabel = "Upload files", "Import your messenger data", accept = ".txt", multiple = TRUE,),
    textOutput("content")

  ),
  card(
    card_header(
      card_title("Test")
    ),
    markdown("Some text with a [link](https://github.com)."),
    fileInput("zipfiles", buttonLabel = "Upload files", "Import your messenger data", accept = ".zip", multiple = TRUE,),
    textOutput("content2")

  )
)

server <- function(input, output) {
  epsteinfiles = reactive({
    req(input$file)
    input$file
  })
  output$content = renderText({
    return_txt_contents(epsteinfiles()$datapath)
  })
  output$content2 = renderText({
    return_temp_filepath(epsteinfiles()$datapath)
  })
  zipfiles = reactive({
    req(input$zipfiles)
    input$zipfiles
  })
  reactive({read_zipfiles(zipfiles()$datapath)})
}

shinyApp(ui, server)
