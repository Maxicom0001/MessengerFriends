# pkgload::load_all()
# source("dependencies.r")

library(shiny)
library(bslib)
library(plotly)
library(tidyverse)

ui <- page_fillable(
  padding = 10,
  layout_columns(
    col_widths = c(3, 7, 2),
    fill = TRUE,
    fillable = TRUE,

    # Left column
    div(
      class = "d-flex flex-column h-100 gap-2",
      card(
        class = "flex-shrink-0 mb-0",
        markdown("Download your chat history from [link](https://accountscenter.meta.com/)"),
        fileInput(
          "uploaded_zipfiles",
          "Your zip chat history",
          buttonLabel = "Choose files",
          accept = ".zip",
          multiple = TRUE
        ),
        textOutput("uploaded_zipfiles_succes_panel")
      ),
      card(
        class = "flex-grow-1 mb-0",
        card_header("Chats")
      ),
      card(
        class = "flex-shrink-0 mb-0",
        actionButton("delete_all", "Delete all data", class = "btn-danger w-100")
      )
    ),

    # Center column
    navset_card_tab(
      id = "plot_navbar",
      title = "Data analysis",
      full_screen = TRUE,
      height = "100%",
      nav_panel("a", plotlyOutput("test_cartesian", height = "100%")),
      nav_panel("b", "heatmap"),
      nav_panel("c", "diff2"),
      nav_panel("d", "diff3"),

      footer = card_footer(
        dateRangeInput(
          "date_range",
          "Filter timescale",
          start = "1939-01-09",
          end = "1945-10-05"
        )
      )
    ),

    # Right column
    card(
      class = "h-100 mb-0",
      card_header("Scripts")
    )
  )
)


  # class = "flex-row gap-3",
  # padding = "0",
  # layout_sidebar(
  #   sidebar = sidebar(
  #     position = "left",
  #     title = "File",
  #     card(
  #       card_header(
  #         card_title("Upload your ZIPs!")
  #       ),
  #       markdown("Download your chat history from [link](https://accountscenter.meta.com/)"),
  #       fileInput("uploaded_zipfiles", "Your zip chat history", buttonLabel = "Choose files", accept = ".zip", multiple = TRUE),
  #       textOutput("uploaded_zipfiles_succes_panel")
  #     )   
  #   )

  # ),
  # card(
  #   full_screen = TRUE,
  #   card_header(
  #     card_title("Data Analysis")
  #   ),
  #   plotOutput("plot_display")

  # ),
  # layout_sidebar(
  #   sidebar = sidebar(
  #     position = "right",
  #     title = "Available scripts"
  #   )
  # )

  

  # card(
  #   card_header(
  #     card_title("Test")
  #   ),
  #   markdown("Some text with a [link](https://github.com)."),
  #   fileInput("zipfiles", buttonLabel = "Upload files", "Import your messenger data", accept = ".zip", multiple = TRUE,),
  #   textOutput("content2")

  # )

server <- function(input, output) {
  output$uploaded_zipfiles_succes_panel <- renderText("Uploading was un/succesful!")
  output$test_cartesian <- renderPlotly({
  df <- tibble(
    x = seq(-10, 10, length.out = 200),
    y = sin(x) * exp(-0.05 * x^2) * 5
  )

  p <- ggplot(df, aes(x, y)) +
    geom_hline(yintercept = 0, linewidth = 0.8, color = "#222222") +
    geom_vline(xintercept = 0, linewidth = 0.8, color = "#222222") +
    geom_line(color = "#e63946", linewidth = 1) +
    theme_minimal() +
    labs(x = "x", y = "y")

  ggplotly(p) |> config(displaylogo = FALSE)
})
  # epsteinfiles = reactive({
  #   req(input$file)
  #   input$file
  # })
  # output$content = renderText({
  #   return_txt_contents(epsteinfiles()$datapath)
  # })
  # output$content2 = renderText({
  #   return_temp_filepath(epsteinfiles()$datapath)
  # })
  # zipfiles = reactive({
  #   req(input$zipfiles)
  #   input$zipfiles
  # })
  # reactive({read_zipfiles(zipfiles()$datapath)})
}

shinyApp(ui, server)
