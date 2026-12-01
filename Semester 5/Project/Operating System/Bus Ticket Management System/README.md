# Bus Ticket Booking System — Bash + MySQL

A terminal-based shell-script adaptation of the uploaded Java bus booking project. It uses Bash for menus and workflow, and MySQL for persistent data.

## Features
- Search scheduled trips by origin/destination
- View available trips and fare
- Book seats and create ticket numbers
- Prevent duplicate seat booking through database uniqueness constraints
- Cancel tickets and mark payments refunded
- View booking history by passenger phone
- Admin/staff actions: add buses, routes, trips; view trip and revenue summaries

## Requirements
- Bash 4+
- MySQL or MariaDB server and the `mysql` command-line client
- MySQL account permitted to create a database

## Setup
1. Start MySQL/MariaDB.
2. In a terminal, enter this folder and run `chmod +x setup.sh main.sh`.
3. Run `./setup.sh` and enter your MySQL username/password. It creates `bus_ticket_db` and a default administrator record.
4. Configure connection settings if needed, then run `./main.sh`.

Environment variables supported by `main.sh`:
- `DB_HOST` (default `127.0.0.1`)
- `DB_PORT` (default `3306`)
- `DB_NAME` (default `bus_ticket_db`)
- `DB_USER` (default `root`)
- `DB_PASS` (default empty)

Example: `DB_USER=root DB_PASS='your-password' ./main.sh`

## Notes / limitations
- This is a command-line adaptation, not a GUI. It does not include Java Swing windows, charts, or PDF ticket output.
- The provided schema preserves the core tables from the original project's SQL structure. The shell version uses a simple default staff user ID of `1` for booking/cancellation records; for a class demo, create an initial staff/admin row before booking if the seeded admin is not ID 1.
- The default admin record is `admin` / `admin123` in the schema; this CLI prototype does not implement password-based login. Change/remove the seed account for real use.
- Use only for learning/demo. Before real deployment, add authentication/authorization, stricter input validation, transaction/error handling, and payment-provider integration.
- Run on Linux/macOS or WSL. On Windows, use WSL or Git Bash with a compatible MySQL client; XAMPP's Windows MySQL executable may require its full path.
