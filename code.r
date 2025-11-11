library(rvest)
library(dplyr)

# URL of the population table
url <- "https://www.worldometers.info/world-population/population-by-country/"

# Read the page
page <- read_html(url)

# Scrape the main table
pop_table <- page %>% 
  html_node("table") %>%  # only one table
  html_table(fill = TRUE)

# Inspect column names
colnames(pop_table)

# Select relevant columns dynamically (use current names)
pop_df <- pop_table %>%
  select(Rank = 1, Country = 2, Population = 3, YearlyChange = 4, NetChange = 5,
         Density = 6, LandArea = 7, Migrants = 8, FertRate = 9, MedAge = 10)

# Remove empty rows
pop_df <- pop_df %>% filter(Country != "")

# Convert numeric columns (remove commas and convert to numeric)
pop_df <- pop_df %>%
  mutate(across(c(Population, NetChange, Density, LandArea, Migrants, FertRate, MedAge),
                ~ as.numeric(gsub(",", "", .))))

# Identify numeric columns (those containing numbers with commas or decimals)
numeric_cols <- c("Population", "YearlyChange", "NetChange", "Density", 
                  "LandArea", "Migrants", "FertRate", "MedAge")

# Clean numeric columns: remove commas and convert to numeric
pop_df <- pop_df %>%
  mutate(across(all_of(numeric_cols), 
                ~ as.numeric(gsub(",", "", .))))

# Verify
str(pop_df)
summary(pop_df)

getwd()
write.csv(pop_df,"DATASET.csv")


# Preview
head(pop_df)







