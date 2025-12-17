# Energy BI Mini Project (Power BI)

## Business Problem
Analyze household electricity consumption to understand usage patterns over time, by region, and by household type, and estimate energy cost based on tariff plans.

## Data Sources
- Consumption dataset: Household Electric Power Consumption (CSV/Excel)
- SQL Server tables: Regions, TariffPlans, Households
- Dataset link: <PUT DATASET LINK HERE>

## ETL (Power Query)
1. Loaded consumption dataset (DateTime, Consumption_kWh).
2. Created HouseholdID using Index + Mod to enable joining with Households.
3. Merged with Households to add HouseholdType, RegionID, TariffID.
4. Merged with TariffPlans to add Rate_EUR and PlanName.
5. Created Cost_EUR = Consumption_kWh * Rate_EUR.
6. Merged with Regions to add RegionName.
7. Built DimDate table (Date, Year, Month, Month Name, Day).

## Data Model
Star schema:
- Fact: household_power_consumption
- Dimensions: DimDate, Households, Regions, TariffPlans

See: `screenshots/model.png`

## DAX Measures (KPIs)
- Total Energy (kWh)
- Total Cost (EUR)
- Average Consumption (kWh)

## Dashboard
Visuals:
- Total Energy by Year (Line)
- Total Energy by Region (Bar)
- Total Energy by Household Type (Bar)
- Top 10 Households by Total Energy (Table)
- Slicers: Year, Region, Household Type

See: `screenshots/dashboard.png`

## Insights
- Energy consumption increased across the observed period.
- Household types (House/Villa) tend to consume more than Apartment.
- Regions show close but comparable consumption levels.

## Recommendations
- Focus efficiency programs on high-consumption household types.
- Investigate peak usage periods for demand management.
- Consider tariff optimization for cost reduction.

## Challenges
- Large dataset size required careful transformations.
- Building a proper Date dimension and relationships to enable correct filtering.
