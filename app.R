# pkgload::load_all()
# source("dependencies.r")

library(shiny)
library(shinyjs)
library(bslib)
library(plotly)
library(tidyverse)

ui <- page_fillable(
  padding = 10,
  layout_columns(
    col_widths = c(3, 7, 2),
    fill = TRUE,
    fillable = TRUE,
    div(
      class = "d-flex flex-column h-100 gap-2",
      card(
        class = "flex-shrink-0 mb-0",
        p(
          class = "d-flex align-items-center gap-2 mb-0",
          shiny::icon("facebook-messenger"),
          "Messenger Friends",
          style = "font-size: 1.2rem; color: #18181b; font-weight:800;"
        ),
        p(
          "Created by Mateusz Lis",
          style = "font-size: 0.7rem; color: #575757; line-height:0.1; margin: 0; padding: 0;"
        )
      ),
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
        class = "h-100 mb-0",
        card_header(class = "py-2 px-2", "Chats"),
        card_body(
          class = "p-1 gap-1",
          actionButton(
            inputId = "all_chats_file_button",
            label = "All chats",
            class = "w-100 mb-0 text-start",
            icon = shiny::icon("users"),
            style = "font-size: 0.8rem; background-color: #f4f4f5; border: 1px solid #d4d4d8; color: #18181b;"
        ),
          uiOutput("all_files_available")
      )
    ),
      card(
        class = "flex-shrink-0 mb-0",
        actionButton("delete_all", "Delete all data", class = "btn-danger w-100")
      )
    ),
    navset_card_tab(
      id = "plot_navbar",
      title = "Data analysis",
      full_screen = TRUE,
      height = "100%",
      nav_panel("Cartesian Plot", plotlyOutput("test_cartesian", height = "100%")),
      nav_panel("Heatmap", plotlyOutput("test_heatmap", , height = "100%")),
      nav_panel("Pyramid Plot", plotlyOutput("test_pyramid", height = "100%")),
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
    card(
      class = "h-100 mb-0",
      card_header(class = "py-2 px-2", "Scripts"),
      card_body(
        class = "p-1 gap-1",
        actionButton(
          inputId = "test",
          label = "fn preprocess_zipfiles()",
          class = "w-100 mb-0 text-start",
          icon = shiny::icon("rust"),
          style = "font-family: 'JetBrains Mono', 'Cascadia Mono', 'Consolas', monospace; font-size: 0.8rem; background-color: #f4f4f5; border: 1px solid #d4d4d8; color: #18181b;"
        )
      )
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
  observeEvent(input$zipfiles, {
    listdatapaths <- input$zipfiles$datapath
    print(summary(listdatapaths))
    print(listdatapaths)
    print(typeof(listdatapaths))
    print("loops test")
    for(datapath in listdatapaths){
      print(add_filepath_string(datapath))
    }
    preprocess()
  })

  print(getdirff())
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

  output$test_heatmap <- renderPlotly({
    days <- c("Pon", "Wt", "Śr", "Czw", "Pt", "Sob", "Nd")
    hours <- sprintf("%02d:00", c(4:23, 0:3))

    dataFrame <- expand_grid(day = days, hour = hours) |>
      mutate(
        day = factor(day, levels = rev(days)),
        hour = factor(hour, levels = hours),
        count = sample(0:120, n(), replace = TRUE)
      )
    p <- ggplot(dataFrame, aes(x = hour, y = day, fill = count)) +
      geom_tile(color = "white", linewidth = 0.3) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
      labs(x = NULL, y = NULL, fill = "Msgs")
    ggplotly(p) |> config(displaylogo = FALSE)
  })

  output$test_pyramid <- renderPlotly({
    dates <- seq.Date(as.Date("2026-11-01"), by = "day", length.out = 20)
    dataFrame <- tibble(
      day = rep(dates, 2),
      user = rep(c("User A", "User B"), each = length(dates)),
      msgs = sample(5:100, 2 * length(dates), replace = TRUE)
    ) |> mutate(msgs_signed = if_else(user == "User A", -msgs, msgs))

    onebar <- ggplot(
      dataFrame,
      aes(x = day, fill = user, y = msgs_signed)
    ) + geom_col()

    p <- onebar + scale_y_continuous(
    labels = abs, 
    limits = max(dataFrame$msgs) * c(-1,1)
    ) + coord_flip() + labs(x = "day", y = "user", fill = "count", title = "title")
    ggplotly(p) |> config(displaylogo = FALSE)
  })

  output$all_files_available <- renderUI({
    files <- list.files(".data/preprocessed", pattern = "\\.csv$", full.names = FALSE)
    if (length(files) == 0){
      return(
            p("JanKowalski",
            class = "w-100 mb-0 text-start",
            icon = shiny::icon("user"),
            style = "font-size: 0.8rem; background-color: #f4f4f5; border: 1px solid #d4d4d8; color: #18181b;"
        )
      )
    }

    lapply(seq_along(files), function(i) {   
      actionButton(
        inputId = paste0("chat_file_",i),
        label = tools::file_path_sans_ext(files[i]),
        class = "w-100 mb-0 text-start",
        icon = shiny::icon("user"),
        style = "font-size: 0.8rem; background-color: #f4f4f5; border: 1px solid #d4d4d8; color: #18181b;"
      )
    })
  })
  # epsteinfiles = reactive({
  #   req(input$file)
  #   input$file
  # })
  # zipfiles = reactive({
  #   req(input$zipfiles)
  #   input$zipfiles
  # })

  # typeof = reactive({
  #   req(zipfiles())
  #   print(typeof(zipfiles()))
  # })
  
  # typeof(zipfiles())
  # summary(zipfiles())

  # output$content = renderText({
  #   return_txt_contents(epsteinfiles()$datapath)
  # })
  # output$content2 = renderText({
  #   return_temp_filepath(zipfiles()$datapath)
  # })
  # zipfiles = reactive({
  #   req(input$zipfiles)
  #   input$zipfiles
  # })
  # reactive({read_zipfiles(zipfiles()$datapath)})
  selected_file <- reactiveVal(NULL) # it is actually a path

  observe({
    input$all_chats_file_button
    input$uploaded_zipfiles
    input$delete_all
    observeEvent(input$all_chats_file_button, {
      selected_file <- reactiveVal(NULL)
      print("all chats so selected file is null")
    })
  })

  observe({
    input$uploaded_zipfiles
    input$delete_all
    files <- list.files(".data/preprocessed", pattern = "\\.csv$", full.names = FALSE)

    lapply(seq_along(files), function(i) {
      observeEvent(input[[paste0("chat_file_", i)]], {
        selected_file(file.path(".data", files[i]))
        print(selected_file)
      }, ignoreInit = TRUE)
    })
  })

  observe({
    input$uploaded_zipfiles
    input$delete_all
    has_files <- length(list.files(".data", all.files = FALSE, recursive = TRUE)) > 0
    if (has_files) {
      enable("delete_all")
    } else {
      disable("delete_all")
    }
  })
  observeEvent(input$delete_all, {
    print("Data deletion not implemented yet")
  })
}

shinyApp(ui, server)
