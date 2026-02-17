library(rvest)
library(dplyr)
il_counties <- c(
  "adams", "alexander", "bond", "boone", "brown", "bureau", "calhoun", "carroll", 
  "cass", "champaign", "christian", "clark", "clay", "clinton", "coles", "cook", 
  "crawford", "cumberland", "dekalb", "de-witt", "douglas", "dupage", "edgar", 
  "edwards", "effingham", "fayette", "ford", "franklin", "fulton", "gallatin", 
  "greene", "grundy", "hamilton", "hancock", "hardin", "henderson", "henry", 
  "iroquois", "jackson", "jasper", "jefferson", "jersey", "jo-daviess", "johnson", 
  "kane", "kankakee", "kendall", "knox", "lake", "lasalle", "lawrence", "lee", 
  "livingston", "logan", "mcdonough", "mchenry", "mclean", "macon", "macoupin", 
  "madison", "marion", "marshall", "mason", "massac", "menard", "mercer", "monroe", 
  "montgomery", "morgan", "moultrie", "ogle", "peoria", "perry", "piatt", "pike", 
  "pope", "pulaski", "putnam", "randolph", "richland", "rock-island", "st-clair", 
  "saline", "sangamon", "schuyler", "scott", "shelby", "stark", "stephenson", 
  "tazewell", "union", "vermilion", "wabash", "warren", "washington", "wayne", 
  "white", "whiteside", "will", "williamson", "winnebago", "woodford"
)

il_fips <- c(
  "17001", "17003", "17005", "17007", "17009", "17011", "17013", "17015",
  "17017", "17019", "17021", "17023", "17025", "17027", "17029", "17031",
  "17033", "17035", "17037", "17039", "17041", "17043", "17045", "17047",
  "17049", "17051", "17053", "17055", "17057", "17059", "17061", "17063",
  "17065", "17067", "17069", "17071", "17073", "17075", "17077", "17079",
  "17081", "17083", "17085", "17087", "17089", "17091", "17093", "17095",
  "17097", "17099", "17101", "17103", "17105", "17107", "17109", "17111",
  "17113", "17115", "17117", "17119", "17121", "17123", "17125", "17127",
  "17129", "17131", "17133", "17135", "17137", "17139", "17141", "17143",
  "17145", "17147", "17149", "17151", "17153", "17155", "17157", "17159",
  "17161", "17163", "17165", "17167", "17169", "17171", "17173", "17175",
  "17177", "17179", "17181", "17183", "17185", "17187", "17189", "17191",
  "17193", "17195", "17197", "17199", "17201", "17203"
)

county_data <- data.frame(
  county = il_counties,
  fips = il_fips,
  stringsAsFactors = FALSE
)

#Populations

populations <- numeric(nrow(county_data))

for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  pop_node <- html_nodes(html, "#cover-profile .primary .value") 

  populations[i] <- as.numeric(gsub(",", "", html_text(pop_node, trim = TRUE)))
  
  Sys.sleep(1)
}

county_data$population <- populations

#Square miles

areas <- numeric(nrow(county_data))

for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  area_node <- html_nodes(html, "#cover-profile .secondary:nth-child(1) .value") 
  
  areas[i] <- as.numeric(gsub(",", "", html_text(area_node, trim = TRUE)))
  
  Sys.sleep(1)
}

county_data$sqr_miles <- areas

#age

median_ages <- numeric(nrow(county_data))
for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  age_node <- html_nodes(html, "#demographics .value") 
  
  median_ages[i] <- as.numeric(sub(".*?([0-9]+\\.?[0-9]*).*", "\\1", html_text(age_node, trim = TRUE)))
  
  Sys.sleep(1)
}
county_data$median_age <- median_ages

#per capita income

per_capita_incomes <- numeric(nrow(county_data))

for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  income_node <- html_nodes(html, "#economics aside+ .column-quarter .value") 
  
  per_capita_incomes[i] <- as.numeric(gsub(",", "", sub(".*?([0-9,]+).*", "\\1", html_text(income_node, trim = TRUE))))
  
  Sys.sleep(1)
}

county_data$per_capita_income <- per_capita_incomes

#median household income

median_household_incomes <- numeric(nrow(county_data))

for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  median_income_node <- html_nodes(html, ".column-quarter+ .column-quarter .value") 
  
  median_household_incomes[i] <- as.numeric(gsub(",", "", sub(".*?([0-9,]+).*", "\\1", html_text(median_income_node, trim = TRUE))))
  
  Sys.sleep(1)
}

county_data$median_household_income <- median_household_incomes

#Percent below poverty line

poverty_percents <- numeric(nrow(county_data))
for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  poverty_node <- html_nodes(html, "#economics .percentage .value") 
  
  poverty_percents[i] <- as.numeric(sub(".*?([0-9]+\\.?[0-9]*).*", "\\1", html_text(poverty_node, trim = TRUE)))
  
  Sys.sleep(1)
}

county_data$percent_below_poverty_line <- poverty_percents

#number of households

num_households <- numeric(nrow(county_data))

for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  households_node <- html_nodes(html, "#families .count .value") 
  
  num_households[i] <- as.numeric(gsub(",", "", sub(".*?([0-9,]+).*", "\\1", html_text(households_node, trim = TRUE))))
  
  Sys.sleep(1)
}
county_data$number_of_households <- num_households

#fertility percent

fertility_percents <- numeric(nrow(county_data))

for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  fertility_node <- html_nodes(html, "#families .percentage .value") 
  
  fertility_percents[i] <- as.numeric(sub(".*?([0-9]+\\.?[0-9]*).*", "\\1", html_text(fertility_node, trim = TRUE)))
  
  Sys.sleep(1)
}
county_data$fertility_percent <- fertility_percents

# housing units
housing_units <- numeric(nrow(county_data))
for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  housing_node <- html_nodes(html, "#housing .count .value") 
  
  housing_units[i] <- as.numeric(gsub(",", "", sub(".*?([0-9,]+).*", "\\1", html_text(housing_node, trim = TRUE))))
  
  Sys.sleep(1)
}
county_data$housing_units <- housing_units


#housing value

median_housing_values <- numeric(nrow(county_data))
for (i in 1:nrow(county_data)) {
  
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  housing_value_node <- html_nodes(html, "#housing .dollar .value") 
  
  median_housing_values[i] <- as.numeric(gsub(",", "", sub(".*?([0-9,]+).*", "\\1", html_text(housing_value_node, trim = TRUE))))
  
  Sys.sleep(1)
}
county_data$median_housing_value <- median_housing_values

#percent moved
percent_moved <- numeric(nrow(county_data))
for (i in 1:nrow(county_data)) {
  url <- paste0("https://censusreporter.org/profiles/05000US",
                county_data$fips[i], "-",
                county_data$county[i], "-county-il/")
  
  html <- read_html(url, user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
  
  moved_node <- html_nodes(html, "#housing .percentage .value") 
  
  percent_moved[i] <- as.numeric(sub(".*?([0-9]+\\.?[0-9]*).*", "\\1", html_text(moved_node, trim = TRUE)))
  
  Sys.sleep(1)
}
county_data$percent_moved <- percent_moved


write.csv(county_data, "illinois_counties.csv", row.names = FALSE)