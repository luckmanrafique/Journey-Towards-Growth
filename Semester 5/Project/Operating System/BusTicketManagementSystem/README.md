# Bus Ticket Management System

A terminal-based bus reservation application built with **Bash + MySQL/MariaDB**. It is based on the uploaded project and keeps its nine-table relational model while improving setup portability, login, seat validation, booking/cancellation workflow, and reporting.

## Features

### Passenger/staff workflow
- Username/password login with active-account check and role-based menu access.
- Search scheduled trips by source and destination.
- View trip, bus, route, fare, status, and remaining seat counts.
- Display seat availability for a selected trip.
- Book 1–10 seats in one booking; reject malformed, duplicate, invalid, or already-booked seats.
- Generate a unique ticket number and save payment method.
- Cancel a confirmed ticket, record the reason, and mark its payment as refunded.
- Look up booking history using the passenger phone number.

### Administrator workflow
- Add buses and automatically generate their seat labels (four seats per row: A1–A4, B1–B4, etc.).
- Add routes and fares.
- Schedule trips against existing buses and routes.
- View trips and booking/revenue summaries.
- Create staff accounts.

## Requirements
- Bash 4 or newer.
- MySQL 5.7+/8.x or compatible MariaDB server.
- MySQL command-line client (`mysql`).
- Windows: XAMPP + Git Bash (or WSL). Linux/macOS: installed MySQL client and server.

## Installation (XAMPP on Windows)
1. Extract this project folder.
2. Open XAMPP Control Panel and start **MySQL**.
3. Open Git Bash in the extracted project folder.
4. Run:
   ```bash
   chmod +x setup.sh main.sh
   ./setup.sh
   ```
5. Enter host (`127.0.0.1`), port (`3306` or your configured XAMPP port), MySQL username (`root` by default), and password (blank if your local XAMPP root has no password).
6. Start the application:
   ```bash
   ./main.sh
   ```

The setup script detects `mysql` from PATH and common XAMPP paths. If your client is elsewhere, set `MYSQL=/path/to/mysql` before running setup.

## Default application login
- Username: `admin`
- Password: `admin123`

This is a demo credential. Change it in your database before using the project beyond a classroom demonstration. Passwords are compared using MySQL SHA-256 hashes; this is a teaching implementation, not a production-grade password hashing scheme.

## Optional demo data
After setup, you can load a sample bus, Dhaka–Chattogram route, 40 seats, and a trip departing tomorrow:

```bash
mysql -h 127.0.0.1 -P 3306 -u root -p < database/sample_data.sql
```

If your root account has no password, omit `-p`. You can also create your own bus, route, and trip from the Admin Panel.

## Database tables
`users`, `buses`, `routes`, `trips`, `bus_seats`, `bookings`, `booking_seats`, `payments`, and `ticket_cancellations`.

## Configuration
The application accepts these environment variables:

```bash
DB_HOST=127.0.0.1 DB_PORT=3306 DB_NAME=bus_ticket_db DB_USER=root DB_PASS='your-password' ./main.sh
```

If `DB_PASS` is not set, the app asks for the MySQL password interactively. Do not commit real credentials to Git.

## Notes
- This is a shell/terminal project; Java visualization is not required for its core booking workflow.
- The application uses the database's unique `(trip_id, seat_number)` constraint to stop two confirmed bookings from owning the same trip seat. The booking operation is transactional; concurrent high-volume production use would still need stronger locking/retry handling and a proper application server.
- Cancellation marks the booking as cancelled and the payment as refunded in the database; it does not issue a real payment-provider refund.
- The included SQL schema is the source of truth. The nested `bus_ticket_db.zip` in the original upload contains raw MySQL table files and is not needed for installation; use the SQL schema instead.
