# Urban Food Desert Analysis 🏙️

A SQL project analyzing food access inequality across urban neighborhoods.

## Problem
Millions of people live in food deserts — areas with no nearby affordable,
nutritious food. This project uses SQL to identify which neighborhoods are
most affected and who is most vulnerable.

## Database Schema
- `neighborhoods` — population, income, area
- `grocery_stores` — type, fresh produce availability, affordability
- `residents` — age group, vehicle access, distance to nearest store

## Key Queries
- Identify food desert neighborhoods (LEFT JOIN + WHERE IS NULL)
- Compare income levels between food deserts vs. areas with access
- Find vulnerable residents (no vehicle + far from stores)
- Rank neighborhoods by food access score
- Calculate % of residents more than 1km from any store

## Tools Used
- MySQL 8.0
- MySQL Workbench
