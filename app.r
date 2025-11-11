# Load libraries
rm(list=ls())
library(shiny)
library(ggplot2)
library(dplyr)
library(scales)
library(ggthemes)

# Load dataset
pop_df <- read.csv("DATASET.csv")

# UI
ui <- fluidPage(
  
  # Custom title style
  tags$head(
    tags$link(href="https://fonts.googleapis.com/css2?family=Poppins:wght@600&display=swap", rel="stylesheet"),
    tags$style(HTML("
      h2 {
        text-align: center;
        font-family: 'Poppins', sans-serif;
        font-size: 32px;
        color: #2c3e50;
        font-weight: 600;
        margin-bottom: 20px;
      }
    "))
  ),
  
  titlePanel("World Population Data Analysis"),
  
  sidebarLayout(
    sidebarPanel(
      # Hide sidebar when About tab is active
      conditionalPanel(
        condition = "input.tabs != 'About'",
        
        # Sliders (always visible for the 3 tabs)
        sliderInput("fert_rate", "Fertility Rate Range:",
                    min = min(pop_df$FertRate, na.rm = TRUE),
                    max = max(pop_df$FertRate, na.rm = TRUE),
                    value = c(min(pop_df$FertRate, na.rm = TRUE), max(pop_df$FertRate, na.rm = TRUE)),
                    step = 0.2),
        
        sliderInput("med_age", "Median Age Range:",
                    min = min(pop_df$MedAge, na.rm = TRUE),
                    max = max(pop_df$MedAge, na.rm = TRUE),
                    value = c(min(pop_df$MedAge, na.rm = TRUE), max(pop_df$MedAge, na.rm = TRUE)),
                    step = 1),
        
        sliderInput("density", "Population Density Range:",
                    min = min(pop_df$Density, na.rm = TRUE),
                    max = max(pop_df$Density, na.rm = TRUE),
                    value = c(min(pop_df$Density, na.rm = TRUE), max(pop_df$Density, na.rm = TRUE)),
                    step = 2),
        
        sliderInput("land_area", "Land Area Range:",
                    min = min(pop_df$LandArea, na.rm = TRUE),
                    max = max(pop_df$LandArea, na.rm = TRUE),
                    value = c(min(pop_df$LandArea, na.rm = TRUE), max(pop_df$LandArea, na.rm = TRUE)),
                    step = 50000),
        
        # X and Y variable selectors for Scatter Plot
        conditionalPanel(
          condition = "input.tabs == 'Scatter Plot'",
          selectInput("xvar", "X-axis Variable:",
                      choices = c("Population", "Density", "FertRate", "MedAge", "LandArea"),
                      selected = "Density"),
          selectInput("yvar", "Y-axis Variable:",
                      choices = c("Population", "Density", "FertRate", "MedAge", "LandArea"),
                      selected = "Population")
        ),
        
        # X variable selector only for Histogram
        conditionalPanel(
          condition = "input.tabs == 'Histogram'",
          selectInput("xvar_hist", "Variable for Histogram:",
                      choices = c("Population", "Density", "FertRate", "MedAge", "LandArea"),
                      selected = "FertRate")
        ),
        
        # Top N countries slider only for Top Countries tab
        conditionalPanel(
          condition = "input.tabs == 'Top Countries'",
          sliderInput("top_n", "Top N Countries:",
                      min = 1, max = 20, value = 10)
        )
      )
    ),
    
    mainPanel(
      tabsetPanel(
        id = "tabs",
        tabPanel("Scatter Plot", plotOutput("scatterPlot")),
        tabPanel("Histogram", plotOutput("histPlot")),
        tabPanel("Top Countries", plotOutput("topPlot")),
        tabPanel("About",
                 br(),
                 HTML("
                 <h3>About This Application</h3>
                 <p>This interactive dashboard explores world population data across various countries.</p>
                 
                 <h4>Data Source:</h4>
                 <ul>
                   <li>The dataset was <strong>scraped from the Worldometer website</strong> (<a href='https://www.worldometers.info/world-population/population-by-country/' target='_blank'>worldometers.info</a>).</li>
                   <li>It includes population, density, fertility rate, median age, and land area for countries worldwide.</li>
                 </ul>
                 
                 <h4>Methodology:</h4>
                 <ul>
                   <li><strong>Data Collection:</strong> Data was extracted using the <code>rvest</code> package in R by reading the HTML table structure from Worldometer. Only relevant columns like Population, Density, Fertility Rate, Median Age, and Land Area were retained.</li>
                   <li><strong>Data Cleaning:</strong> Missing values were removed, commas stripped, and all numerical fields were converted to numeric format for analysis. The cleaned data was then saved as <code>DATASET.csv</code>.</li>
                   <li><strong>Analysis:</strong> The relationships between key demographic indicators were analyzed using both univariate (histogram) and bivariate (scatter plot) visualization methods.</li>
                   <li><strong>Visualization:</strong> The dashboard employs <code>ggplot2</code> with the <code>theme_wsj()</code> for consistent visual styling and readability. Axes in scatter plots are log-scaled to handle large variations in data.</li>
                   <li><strong>Indicators Studied:</strong> Population size, population density, fertility rate, median age, and land area were evaluated to identify patterns such as urbanization, aging, or population decline.</li>
                 </ul>

                 <h4>Analytical Framework:</h4>
                 <ul>
                   <li><strong>Scatter Plot Module:</strong> Shows correlations between two quantitative indicators with linear regression trend lines.</li>
                   <li><strong>Histogram Module:</strong> Displays the distribution of selected variables to study their skewness and modality.</li>
                   <li><strong>Top-N Analysis:</strong> Ranks countries by population within the filtered subset, identifying population concentration trends.</li>
                 </ul>

                 <h4>Key Findings:</h4>
                 <ul>
                   <li>Strong negative correlation between fertility rate and median age (≈ -0.85), indicating aging populations in low-fertility nations.</li>
                   <li>Developed countries exhibit high median ages and low fertility, while developing nations show the opposite trend.</li>
                   <li>Urbanized nations like India and South Korea have dense populations but aging demographics, whereas countries like Nigeria show rapid population growth.</li>
                 </ul>

                 <p>This app is built using <strong>R Shiny</strong> and <strong>ggplot2</strong> and serves as a companion to the report <em>'An Insight into the World Population'</em> developed by Team 14.</p>
                 "))
      )
    )
  )
)

# Server
server <- function(input, output, session) {
  
  # Reactive filtered dataset
  filtered_data <- reactive({
    pop_df %>%
      filter(FertRate >= input$fert_rate[1] & FertRate <= input$fert_rate[2],
             MedAge >= input$med_age[1] & MedAge <= input$med_age[2],
             Density >= input$density[1] & Density <= input$density[2],
             LandArea >= input$land_area[1] & LandArea <= input$land_area[2])
  })
  
  # Scatter Plot
  output$scatterPlot <- renderPlot({
    req(input$xvar, input$yvar)
    ggplot(filtered_data(), aes_string(x = input$xvar, y = input$yvar)) +
      geom_point(color = "red", size = 1) +
      geom_smooth(method = "lm", se = FALSE) +
      labs(title = paste(input$yvar, "vs", input$xvar),
           subtitle = "Both axes are in log(base 10) scale") +
      scale_x_log10(labels = comma) +
      scale_y_log10(labels = comma) +
      theme_wsj()
  })
  
  # Histogram
  output$histPlot <- renderPlot({
    req(input$xvar_hist)
    ggplot(filtered_data(), aes_string(x = input$xvar_hist)) +
      geom_histogram(binwidth = diff(range(filtered_data()[[input$xvar_hist]]))/30,
                     fill = "red", color = "black") +
      labs(title = paste("Histogram of", input$xvar_hist),
           x = input$xvar_hist, y = "Count") +
      theme_wsj()
  })
  
  # Top N Countries
  output$topPlot <- renderPlot({
    req(input$top_n)
    filtered_data() %>%
      arrange(desc(Population)) %>%
      head(input$top_n) %>%
      ggplot(aes(x = reorder(Country, Population), y = Population, fill = Country)) +
      geom_bar(stat = "identity") +
      coord_flip() +
      labs(title = paste("Top", input$top_n, "Countries by Population"), x = "", y = "Population") +
      theme(legend.position = "none") +
      theme_wsj()
  })
}

# Run the app
shinyApp(ui = ui, server = server)

