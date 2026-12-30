# Advanced Taxi System

A modular ride-hailing platform designed for taxi companies.

## Technology

- Backend: ASP.NET Core Web API (.NET 8), Dapper, SQL Server, Stored Procedures
- Passenger and Driver mobile apps: Flutter
- Administration dashboard: Vue 3 / Vuexy
- Real-time trip and driver location updates: SignalR
- Maps: provider adapter (Google Maps, Mapbox, or OpenStreetMap-based services)

## Solution structure

```
src/
  backend/
    AdvancedTaxi.Api/
    AdvancedTaxi.Application/
    AdvancedTaxi.Domain/
    AdvancedTaxi.Infrastructure/
  admin-web/
  mobile/
    passenger/
    driver/
database/
  scripts/
docs/
```

## Core modules

1. Authentication, users, roles, and permissions
2. Companies, branches, drivers, and vehicles
3. Passenger ride requests and fare estimates
4. Driver availability and live location
5. Trip lifecycle, cancellation, and trip history
6. Payments, wallets, and transactions
7. Ratings, notifications, and operational reports

## Database conventions

- SQL Server is the primary database.
- Data access uses Dapper and stored procedures.
- Tables are related in queries using explicit SQL JOINs; this project does not rely on database foreign-key constraints.
- Audit columns and status lookup tables are used where appropriate.

## Development status

This repository currently contains the initial architecture and database foundation. Application modules will be added incrementally and tested before being marked production-ready.

## Getting started

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [database/scripts/001_initial_schema.sql](database/scripts/001_initial_schema.sql).
