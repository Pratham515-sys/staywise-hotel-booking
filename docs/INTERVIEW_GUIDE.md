# Staywise interview guide

Use this guide to explain the project in your own words. Be clear about what is implemented and what is still a future improvement.

## A 30-second introduction

> Staywise is a Rails hotel discovery and booking app. Guests can search by destination, rating, dates, and party size, then request a room that fits their stay. The app checks room capacity and overlapping reservations, calculates the trip total, and keeps reservations in the guest's account. An admin manages properties, rooms, and reservation status. I focused on keeping search logic separate, enforcing permissions on the server, and protecting important booking rules in both Rails and the database.

Adapt the wording to match the parts you have personally reviewed and can explain.

## Demo path

1. Start the app with `ruby bin/rails server` and open <http://localhost:3000>.
2. Search a destination, select future check-in and check-out dates, and choose a guest count.
3. Open a result and point out that rooms over capacity or booked for overlapping dates are filtered out.
4. Sign in as `guest@staywise.test` with password `ChangeMe123!`, request a room, and open **My trips** to show its status and price summary.
5. Sign out and sign in as `admin@staywise.test` with the same demo password. Open the dashboard and change a reservation status.
6. Explain that these are local demo accounts only. Never use their sample passwords on a public deployment.

## How the code is organized

| Area | Where to look | Responsibility |
| --- | --- | --- |
| Routes | `config/routes.rb` | Maps URLs to hotel, room, booking, Devise, and admin actions. |
| Search | `app/queries/stay_search.rb` | Parses search input, reports invalid filters, and composes Active Record relations. |
| Controllers | `app/controllers/` | Coordinates requests, authentication, persistence, and redirects. |
| Domain models | `app/models/` | Defines associations, validations, lifecycle rules, and access policy. |
| Views and styles | `app/views/`, `app/assets/stylesheets/application.css` | Renders responsive pages and interaction feedback. |
| Data | `db/migrate/`, `db/schema.rb`, `db/seeds.rb` | Evolves the schema and supplies repeatable demo records. |

The main records are `User`, `Hotel`, `Room`, `Amenity`, and `Booking`. A hotel owns rooms, a room can have amenities, and a booking connects a guest to one room for a date range.

## Booking availability: the key rule

For a requested stay, a booking conflicts when:

```text
existing check-in < requested check-out
AND
existing check-out > requested check-in
```

This treats stays as half-open intervals: a guest checking out on Friday does not block another guest checking in on Friday. Cancelled reservations are excluded from the conflict query. The same rule is checked when a booking is saved, so bypassing the search page does not bypass the booking validation.

Search is helpful feedback, but it is not a reservation lock. Two requests arriving at nearly the same time can both pass an application-level check before either saves. Before taking real bookings at scale, add a transaction and database-specific locking or an inventory reservation design, then cover that behavior with concurrent request tests.

## Security and data integrity decisions

- Public signup does not accept the account role. Only trusted code or an existing admin can grant elevated access.
- Customer booking queries are scoped to the signed-in customer. Admin status changes have a separate server-side admin check.
- Hotel and room deletion is blocked when reservation history exists, preserving references and audit context.
- Booking status, positive prices and capacity, valid star ratings, guest counts, and date ordering have database constraints where supported, alongside user-friendly model validations.
- Search values are parsed and bounded before becoming query filters. Destination matching uses Active Record conditions and SQL wildcard escaping.
- Prices are summarized from the selected room rate and stay length. Payment capture, taxes, fees, and currency conversion are not implemented.

## Design tradeoffs to discuss

- **Why a `StaySearch` object?** Search parsing and relation composition are useful outside a single controller action. The object keeps optional filters, invalid input, and SQL query construction together without making the controller a large conditional block.
- **Why validate twice?** Search filtering helps the guest find a suitable room. Booking validation protects the data boundary for every way a reservation could be submitted.
- **Why keep cancelled bookings?** A cancelled record preserves a useful reservation history. Availability ignores it, while the guest and admin can still see its status.
- **Why add database constraints too?** Rails validations give actionable form messages. Database constraints also protect persisted data if another code path or task writes to the database.
- **Why use SQLite?** It keeps local setup light for a portfolio project. A production multi-process booking service should use a database and locking strategy designed for concurrent inventory updates.

## Honest scope and next improvements

This is a portfolio demonstration, not a production hotel marketplace. It has no payment processing, automated email delivery, uploaded property photography, reviews, or automated test suite yet. The hero and sample property photos come from Unsplash. The CI workflow includes lint and security jobs; run it in a supported Linux environment before presenting a green CI result. Brakeman did not meaningfully inspect the app in the current Windows environment, so don't claim a completed security audit based on that run.

Strong next steps are model/request/system coverage, transactional inventory locking, Active Storage image uploads, email configuration, and a production database/deployment setup.

## Before an interview

- Run through the demo path yourself and be ready to explain each screen.
- Read `StaySearch`, `Booking`, and the booking controller line by line.
- Be prepared to explain the overlap example and the concurrency limitation.
- Describe what you personally implemented, what you reused from Rails, and what you would improve next.
- Change or remove demo passwords before hosting a public copy.
