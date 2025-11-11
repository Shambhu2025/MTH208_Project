data_set <- read.csv("DATASET.csv")
demographics_df <- as.data.frame(data_set)

# We'll select only the numeric columns for the summary
numeric_vars <- c("Population", "Density", "LandArea", "FertRate", "MedAge")
summary(demographics_df[numeric_vars])

# Load the corrplot library
library(corrplot)

# Select only the numeric columns for correlation analysis
numeric_vars <- c("Population", "Density", "LandArea", "FertRate", "MedAge")
correlation_matrix <- cor(demographics_df[numeric_vars], use = "complete.obs")

# Visualize the correlation matrix with a heatmap
corrplot(correlation_matrix, method = "color", type = "upper", 
         addCoef.col = "black", # Add correlation coefficient on the plot
         tl.col = "black", tl.srt = 45, # Text label color and rotation
         diag = FALSE) # Hide correlation of variables with themselves

library(ggplot2)

# Plotting Density vs. Fertility Rate
ggplot(demographics_df, aes(x = Density, y = FertRate)) +
  geom_point(alpha = 0.6, color = "blue") + # alpha makes points semi-transparent
  geom_smooth(method = "lm", col = "red", se = FALSE) + # Adds a linear trend line without the confidence interval
  scale_x_log10() + # Use log scale for density due to high skewness
  labs(title = "Higher Population Density Tends to Correlate with Lower Fertility Rates",
       x = "Population Density (people per sq. km) - Log Scale",
       y = "Fertility Rate (children per woman)") +
  theme_minimal()

# Plotting Density vs. Median Age
ggplot(demographics_df, aes(x = Density, y = MedAge)) +
  geom_point(alpha = 0.6, color = "green") +
  geom_smooth(method = "lm", col = "purple", se = FALSE) +
  scale_x_log10() +
  labs(title = "Population Density vs. Median Age",
       x = "Population Density (people per sq. km) - Log Scale",
       y = "Median Age") +
  theme_minimal()

library(ggrepel) # For non-overlapping labels
library(dplyr)   # For easier data manipulation

# Identify the top 3 and bottom 3 most populous countries
# Make sure your dataframe has a 'Country' column with the names
top_3 <- demographics_df %>% arrange(desc(Population)) %>% head(3)
bottom_3 <- demographics_df %>% arrange(Population) %>% head(3)
countries_to_label <- bind_rows(top_3, bottom_3)

# Create the plot again, this time with the labels
ggplot(demographics_df, aes(x = LandArea, y = Population)) +
  geom_point(alpha = 0.6, color = "orange") +
  geom_smooth(method = "lm", col = "darkred", se = FALSE) +
  
  # Add labels for the specified countries
  geom_text_repel(data = countries_to_label, 
                  aes(label = Country), 
                  box.padding = 0.5, 
                  point.padding = 0.5,
                  segment.color = 'grey50') +
  
  scale_x_log10(labels = scales::comma) +
  scale_y_log10(labels = scales::comma) +
  labs(title = "Population vs. Land Area with Key Countries Highlighted",
       subtitle = "Highlighting the most and least populous nations",
       x = "Land Area (sq. km) - Log Scale",
       y = "Total Population - Log Scale") +
  theme_minimal()


# Calculate the mean and median for adding reference lines
mean_age <- mean(demographics_df$MedAge, na.rm = TRUE)
median_age <- median(demographics_df$MedAge, na.rm = TRUE)

# Plotting the histogram for Median Age
ggplot(demographics_df, aes(x = MedAge)) +
  geom_histogram(binwidth = 2, fill = "skyblue", color = "black", alpha = 0.7) +
  
  # Add vertical lines for mean and median
  geom_vline(aes(xintercept = mean_age), color = "red", linetype = "dashed", size = 1) +
  geom_vline(aes(xintercept = median_age), color = "darkgreen", linetype = "solid", size = 1) +
  
  # Add text labels for the lines
  annotate("text", x = mean_age + 4, y = 20, label = paste("Mean =", round(mean_age, 1)), color = "red") +
  annotate("text", x = median_age - 4, y = 20, label = paste("Median =", round(median_age, 1)), color = "darkgreen") +
  
  labs(title = "Distribution of Median Age Across Countries",
       subtitle = "Shows a bimodal distribution, suggesting two groups of countries",
       x = "Median Age",
       y = "Number of Countries") +
  theme_minimal()
