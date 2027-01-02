# NOTES

## 12/20/26

Research Question (DRAFT):

**How do heatwaves in NYC made up of temperature states develop as time (in days) passes? How would a reduction of states impact information regarding dangerous conditions?**

Data Source: https://power.larc.nasa.gov/data-access-viewer/

Columns of dataset:

1. YEAR
2. DOY: Day of Year
3. T2M: MERRA-2 Temperature at 2 Meters (C)
4. T2MDEW: MERRA-2 Dew/Frost Point at 2 Meters (C)
5. TS: MERRA-2 Earth Skin Temperature (C)
6. T2M_RANGE: MERRA-2 Temperature at 2 Meters Range (C)
7. T2M_MAX: MERRA-2 Temperature at 2 Meters Maximum (C)
8. T2M_MIN: MERRA-2 Temperature at 2 Meters Minimum (C)
9. T2MWET: MERRA-2 Wet Bulb Temperature at 2 Meters (C)

Source: https://power.larc.nasa.gov/parameters/

Dates: 01/01/1981 through 09/23/26 in LST

## 12/21/26

Loading up dataset in Postgres (SQL)

Using Claude to create a guideline for data checks.

1. Null values: none
2. Convert YEAR and DOY into DATE
3. Create new table with DATE column and no YEAR and DOY columns
4. Extract YEAR and MONTH from DATE
5. Find average temperature and dew point per month

## 12/22/26

SQL (continued)

1. Summer averages and ranges
2. Hottest days per month and per year
3. Creating theoretical temperature states with counts

## 12/23/26

Heatwave Indicator: https://www.weather.gov/okx/extremeheat?googsrc=ai-uk 

SQL (continued)

1. Average temperature per month (across all years)
2. Average max temperature per month (across all years)
3. All days where max temperature is above 90 degrees F
4. Understanding LAG function to use for identifying when heatwaves occur

## 12/24/26

SQL (continued)

1. Figuring out all heatwaves in the dataset

## 12/26/26

Consider next steps of project

1. Determined temperature states based off potential heatwave day temperature, freezing temperature, Q1, Q2 (median), and Q3
2. Assigning each date a temperature state
3. Transition from one day's state to the next day
4. All state pairs

## 12/28/26

SQL (continued)

1. Edited tables from last session to include IDs for each temperature state
2. Found counts for each pair of temperature states (day 1 to day 2)
3. Concluded there were 16701 total pairs, one off from the total amount of rows since the last pair contained a null value in day 2

Working in Python

1. Created a df using the dataset containing the count of all state pairs
2. Took the states and created a transition matrix where the rows represent day 1 and the columns represent day 2

## 12/29/26

Python (continued)

1. Calculated the steady state and eigenvalues/eigenvectors of the transition matrix

## 12/31/26

Python (continued)

1. Created a state vector that assumed there was a 100% probability the max temperature would be 90 degrees F or hotter
2. Multiplied the state vector to the transition matrix to understand the Markov Chain
3. Created a table that shows how the Markov Chain behaves

 ## 1/1/27

 Python (continued)

 1. Imported dataset with all heatwaves (including 1 or 2 days even though technically it's not a heatwave)
 2. Found counts for duration of all heatwaves

## 1/2/27

Python (continued)

1. Found the probabilities of all heatwave durations (one day, two days, three days, etc)
2. Noticed as a heatwave's duration increased, the likelihood it would continue would increase, but the transition matrix assumes the likelihood remains the same (meaning the transition matrix and Markov chain are reduced models)
