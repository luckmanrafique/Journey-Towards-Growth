# Project Guide

## Architecture

```text
Terminal user
    |
    v
main.sh (menus, validation, workflow)
    |
    v
mysql command-line client
    |
    v
MySQL / MariaDB
    |
    +-- users
    +-- buses ---- bus_seats
    +-- routes ---- trips
    +-- bookings ---- booking_seats
    |       |
    |       +---- payments
    |       +---- ticket_cancellations
```

## Booking workflow
1. User signs in.
2. User chooses a scheduled trip.
3. The app lists the bus's seat labels and indicates seats already booked on that trip.
4. User enters passenger details, seat labels, and payment method.
5. A database transaction validates the trip, bus seat membership, and current confirmed bookings before creating the booking, seat rows, and payment row.
6. The generated ticket number is displayed.

## Cancellation workflow
1. User enters the ticket number and reason.
2. The app finds a confirmed booking under a transaction.
3. Booking status changes to `CANCELLED`, payment status changes to `REFUNDED`, and a cancellation record is created.
4. Cancelled seats become available again because availability counts only seats attached to confirmed bookings.

## Demo checklist
- [ ] Start MySQL and run `./setup.sh`.
- [ ] Optionally load `database/sample_data.sql`.
- [ ] Sign in as `admin` / `admin123`.
- [ ] Add a bus and verify generated seats.
- [ ] Add a route and schedule a trip.
- [ ] Search for the trip and book an available seat.
- [ ] Try booking the same seat again; it should fail.
- [ ] View booking history by passenger phone.
- [ ] Cancel the ticket and verify the seat becomes available.
- [ ] Check the admin report.
