# Architecture

## High-level components

- **API**: ASP.NET Core REST endpoints, authentication, validation, and SignalR hubs.
- **Application**: use cases, DTOs, service contracts, and orchestration.
- **Domain**: business entities, enums, and domain rules.
- **Infrastructure**: Dapper repositories, SQL Server connections, stored-procedure calls, and external integrations.
- **Passenger app**: account, pickup/drop-off selection, fare estimate, ride request, live trip, payment, and rating.
- **Driver app**: availability, incoming requests, navigation hand-off, trip status, earnings, and profile.
- **Admin dashboard**: operations, drivers, vehicles, trips, pricing, users, roles, and reports.

## Initial API boundaries

- `/api/auth`
- `/api/passengers`
- `/api/drivers`
- `/api/vehicles`
- `/api/ride-requests`
- `/api/trips`
- `/api/pricing`
- `/api/payments`
- `/api/admin`

## Real-time events

SignalR will publish authenticated, scoped events such as driver location updates, ride offer changes, and trip status changes. A production implementation must validate that each connection is authorized for the relevant trip or company.

## Maps and location

Keep the map provider behind an application interface. This avoids coupling fare calculation and ride workflows to a single provider. Store coordinates as decimal values and record the coordinate reference convention (WGS84).

## Security baseline

- JWT access tokens with refresh-token rotation.
- Role and permission checks on server-side endpoints.
- Rate limiting for authentication and ride-request endpoints.
- Input validation and server-side fare calculation.
- Do not commit secrets, connection strings, signing keys, or provider API keys.
