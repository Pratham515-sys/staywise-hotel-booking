# Staywise · Hotel Booking Platform

Staywise is a full-stack hotel discovery and booking application built with Ruby on Rails. Guests can explore properties, compare rooms, and submit date-based reservation requests. Administrators manage the property catalogue and booking lifecycle from a role-protected dashboard.

## Product highlights

- Responsive hotel discovery with destination and rating filters
- Availability search by travel dates and guest count
- Property pages with room capacity, amenities, nightly rates, and booking entry points
- Account registration, sign-in, password recovery, and profile management with Devise
- Reservation requests with date validation, overlap prevention, nightly price totals, and cancellation
- Customer trip history and booking detail pages
- Role-protected admin dashboard with catalogue management and booking status controls
- Reservation guest counts validated against room capacity
- Accessible responsive navigation, clear empty states, inline validation, and reduced-motion support
- SQLite development database, Docker support, CI workflow, Brakeman, Bundler Audit, and RuboCop tooling

## Tech stack

- Ruby 3.4+
- Rails 8.1
- SQLite
- Devise and CanCanCan
- Hotwire (Turbo and Stimulus), Importmap, Propshaft
- Bootstrap 5.3 and Bootstrap Icons

## Run locally

Install Ruby 3.4 or newer, SQLite, and Bundler. Then from the project directory:

```sh
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Open <http://localhost:3000>.

The seed file creates sample properties and demo accounts. Demo credentials are `admin@staywise.test` / `ChangeMe123!` and `guest@staywise.test` / `ChangeMe123!`. They are for a local demo only. Change the passwords immediately if you expose a seeded environment publicly. Public signup cannot assign privileged roles.

To run the app in development with the included process manager, use `bin/dev`.

## Configuration

The app uses SQLite by default and requires no external service for the core booking flow. Outgoing email delivery should be configured before enabling password recovery in a deployed environment. The hero and property photography is loaded from Unsplash; provide locally hosted images if the deployment needs to work without third-party image access.

## Docker

Build and start the container with:

```sh
docker build -t staywise .
docker run --rm -p 3000:80 -e RAILS_MASTER_KEY=YOUR_MASTER_KEY staywise
```

Create or retrieve the credentials key with `bin/rails credentials:edit`, then configure `RAILS_MASTER_KEY` through your deployment secret manager. Never commit `config/master.key`, production credentials, or real customer data.

## Quality and security

Run the repository CI checks locally with:

```sh
bin/ci
```

For a focused security scan, run `bin/brakeman`; for dependency advisories, run `bin/bundler-audit check --update`.

The app validates overlapping reservations at the model layer and constrains accepted booking statuses. If you deploy multiple app processes and require strict race-free inventory allocation, add a database-specific locking strategy or a reservation service with transactional locking before taking real bookings.

## GitHub setup

This project directory is already a Git repository. Create an empty public repository on GitHub, then from this directory:

```sh
git init
git add .
git commit -m "Build Staywise hotel booking platform"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/staywise.git
git push -u origin main
```

Before publishing, review `.gitignore` and ensure no secret keys, local database files, logs, or personal data are staged.

## Suggested next steps

- Add automated model, request, and system coverage for the core booking and authorization flows
- Add property image uploads through Active Storage
- Add payment integration and transactional inventory locking before accepting real payments
- Configure production email, monitoring, and a production database

## Interview preparation

See [docs/INTERVIEW_GUIDE.md](docs/INTERVIEW_GUIDE.md) for a demo path, architecture overview, booking-rule walkthrough, design tradeoffs, and an honest list of current limitations.

## License

Choose and add a license before accepting external contributions or reuse.
