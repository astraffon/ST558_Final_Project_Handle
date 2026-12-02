library(plumber)
library(workflows)
library(recipes)
library(parsnip)
library(ranger)

# Read in our final fitted model and modeling dataset
final_model <- readRDS("model/final_model.rds")
model_data <- readRDS("model/model_data.rds")

# Create a function to identify the most prevalent category
most_prevalent <- function(x) {
  names(table(x))[which.max(table(x))]
}

# Determine the default values for our eight predictors
# Use the mean for numeric predictors
# Use the most prevalent category for categorical predictors
defaults <- list(
  population = mean(model_data$population),
  months_since_launch = mean(model_data$months_since_launch),
  months_since_mobile_launch = mean(model_data$months_since_mobile_launch),
  mobile_market_structure = most_prevalent(model_data$mobile_market_structure),
  distribution_channel = most_prevalent(model_data$distribution_channel),
  calendar_month = most_prevalent(model_data$calendar_month),
  inaugural_month = most_prevalent(model_data$inaugural_month),
  inaugural_mobile_month = most_prevalent(model_data$inaugural_mobile_month)
)

#* Predict monthly sports betting handle
#* @param population State population
#* @param months_since_launch Months since sports betting launch
#* @param months_since_mobile_launch Months since mobile launch (-1 if unavailable)
#* @param mobile_market_structure Competitive, Restricted, Exclusive or None
#* @param distribution_channel Mobile, Retail or Both
#* @param calendar_month Three-letter month abbreviation
#* @param inaugural_month TRUE or FALSE
#* @param inaugural_mobile_month TRUE or FALSE
#* @get /pred
function(
    population = defaults$population,
    months_since_launch = defaults$months_since_launch,
    months_since_mobile_launch = defaults$months_since_mobile_launch,
    mobile_market_structure = defaults$mobile_market_structure,
    distribution_channel = defaults$distribution_channel,
    calendar_month = defaults$calendar_month,
    inaugural_month = defaults$inaugural_month,
    inaugural_mobile_month = defaults$inaugural_mobile_month
) {
  
  # Create a dataset containing our predictor values
  # Match the data types and factor levels used to train our model
  new_data <- data.frame(
    population = as.numeric(population),
    months_since_launch = as.numeric(months_since_launch),
    months_since_mobile_launch = as.numeric(months_since_mobile_launch),
    mobile_market_structure = factor(
      mobile_market_structure,
      levels = levels(model_data$mobile_market_structure)
    ),
    distribution_channel = factor(
      distribution_channel,
      levels = levels(model_data$distribution_channel)
    ),
    calendar_month = factor(
      calendar_month,
      levels = levels(model_data$calendar_month)
    ),
    inaugural_month = factor(
      inaugural_month,
      levels = levels(model_data$inaugural_month)
    ),
    inaugural_mobile_month = factor(
      inaugural_mobile_month,
      levels = levels(model_data$inaugural_mobile_month)
    )
  )
  
  # Check for invalid predictor values
  if (anyNA(new_data)) {
    stop("One or more predictor values are invalid.")
  }
  
  # Obtain a prediction from our final model
  prediction <- predict(final_model, new_data = new_data)
  
  # Return predicted monthly handle per capita and total handle
  list(
    predicted_handle_per_capita = prediction$.pred,
    predicted_monthly_handle = prediction$.pred * new_data$population
  )
}

# Example 1 - Prediction using default values
# http://localhost:8000/pred

# Example 2 - Georgia launching with a competitive mobile market
# http://localhost:8000/pred?population=11302748&months_since_launch=0&months_since_mobile_launch=0&mobile_market_structure=Competitive&distribution_channel=Both&calendar_month=Jan&inaugural_month=TRUE&inaugural_mobile_month=TRUE

# Example 3 - North Carolina September 2026
# http://localhost:8000/pred?population=11197968&months_since_launch=30&months_since_mobile_launch=30&mobile_market_structure=Competitive&distribution_channel=Mobile&calendar_month=Sep&inaugural_month=FALSE&inaugural_mobile_month=FALSE


#* Provide information about our project
#* @get /info
function() {
  list(
    author = "Alfonso Straffon",
    website = "https://astraffon.github.io/ST558_Final_Project_Handle/"
  )
}

# http://localhost:8000/info