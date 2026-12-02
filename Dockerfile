# Start with an image containing R and Plumber
FROM rstudio/plumber

# Install required Linux system libraries
RUN apt-get update -qq && apt-get install -y \
    libssl-dev libcurl4-openssl-dev libxml2-dev libicu-dev

# Install the R packages required by our model
RUN R -e "install.packages(c('workflows', 'recipes', 'parsnip', 'ranger'), repos='https://cloud.r-project.org')"

# Verify that all required packages were installed successfully
RUN R -e "stopifnot(all(sapply(c('plumber', 'workflows', 'recipes', 'parsnip', 'ranger'), requireNamespace, quietly=TRUE)))"

# Set our working directory inside the container
WORKDIR /app

# Copy our API script and saved model files
COPY myAPI.R myAPI.R
COPY model/ model/

# Expose port 8000
EXPOSE 8000

# Run our Plumber API
ENTRYPOINT ["R", "-e", "pr <- plumber::plumb('myAPI.R'); pr$run(host='0.0.0.0', port=8000)"]