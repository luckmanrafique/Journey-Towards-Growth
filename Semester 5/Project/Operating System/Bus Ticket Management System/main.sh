#!/usr/bin/env bash

set -u

# =====================================================
# BUS TICKET BOOKING SYSTEM
# Bash + MySQL (XAMPP)
# =====================================================

ROOT="$(cd "$(dirname "$0")" && pwd)"

# XAMPP MySQL executable
MYSQL="/c/xampp/mysql/bin/mysql.exe"

# Database configuration
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-bus_ticket_db}"
DB_USER="${DB_USER:-root}"

# -----------------------------------------------------
# Check MySQL executable
# -----------------------------------------------------

if [[ ! -f "$MYSQL" ]]; then
    echo "ERROR: mysql.exe was not found."
    echo "Expected location: C:/xampp/mysql/bin/mysql.exe"
    echo "Please check your XAMPP installation."
    exit 1
fi

# -----------------------------------------------------
# MySQL password
# -----------------------------------------------------

read -r -s -p "MySQL password (press Enter if blank): " DB_PASS
echo

# -----------------------------------------------------
# MySQL command function
# -----------------------------------------------------

mysql_cmd() {

    local -a args

    args=(
        -h "$DB_HOST"
        -P "$DB_PORT"
        -u "$DB_USER"
        "--database=$DB_NAME"
        --batch
        --raw
        --skip-column-names
        -e "$1"
    )

    if [[ -n "$DB_PASS" ]]; then
        args+=("-p$DB_PASS")
    fi

    "$MYSQL" "${args[@]}"
}

# -----------------------------------------------------
# Check database connection
# -----------------------------------------------------

if ! mysql_cmd "SELECT 1;" >/dev/null 2>&1; then

    echo
    echo "Could not connect to MySQL."
    echo "Make sure MySQL is running in XAMPP."
    echo "Check your username, password and port."
    exit 1

fi

# -----------------------------------------------------
# SQL text escaping
# -----------------------------------------------------

sqlq() {

    local s="$1"

    s=${s//\\/\\\\}
    s=${s//\'/\\\'}

    printf "%s" "$s"
}

# -----------------------------------------------------
# Input functions
# -----------------------------------------------------

readval() {

    local variable="$1"
    local prompt="$2"
    local value

    read -r -p "$prompt" value

    printf -v "$variable" '%s' "$value"
}

waitkey() {

    read -r -p $'\nPress Enter to continue...' _
}

# -----------------------------------------------------
# Header
# -----------------------------------------------------

header() {

    clear 2>/dev/null || true

    echo "========================================"
    echo "       BUS TICKET BOOKING SYSTEM"
    echo "========================================"
}

# -----------------------------------------------------
# Display scheduled trips
# -----------------------------------------------------

show_trips() {

    mysql_cmd "
        SELECT
            t.trip_id,
            b.bus_name,
            CONCAT(r.source, ' -> ', r.destination),
            t.departure_date,
            t.departure_time,
            r.fare,
            (
                SELECT COUNT(*)
                FROM bus_seats s
                WHERE s.bus_id = b.bus_id
            ) -
            (
                SELECT COUNT(*)
                FROM booking_seats bs
                JOIN bookings bk
                    ON bk.booking_id = bs.booking_id
                WHERE bs.trip_id = t.trip_id
                  AND bk.booking_status = 'CONFIRMED'
            ) AS seats_left
        FROM trips t
        JOIN buses b
            ON b.bus_id = t.bus_id
        JOIN routes r
            ON r.route_id = t.route_id
        WHERE t.trip_status = 'SCHEDULED'
          AND CONCAT(
              t.departure_date,
              ' ',
              t.departure_time
          ) >= NOW()
        ORDER BY
            t.departure_date,
            t.departure_time;
    "
}

# -----------------------------------------------------
# Search trips
# -----------------------------------------------------

search_trips() {

    local src dst
    local s d

    readval src "From: "
    readval dst "To: "

    s=$(sqlq "$src")
    d=$(sqlq "$dst")

    mysql_cmd "
        SELECT
            t.trip_id,
            b.bus_name,
            CONCAT(r.source, ' -> ', r.destination),
            t.departure_date,
            t.departure_time,
            r.fare
        FROM trips t
        JOIN buses b
            ON b.bus_id = t.bus_id
        JOIN routes r
            ON r.route_id = t.route_id
        WHERE t.trip_status = 'SCHEDULED'
          AND r.source LIKE '%$s%'
          AND r.destination LIKE '%$d%'
          AND CONCAT(
              t.departure_date,
              ' ',
              t.departure_time
          ) >= NOW()
        ORDER BY
            t.departure_date,
            t.departure_time;
    "
}

# -----------------------------------------------------
# Book ticket
# -----------------------------------------------------

book_ticket() {

    local tid cname phone seats uid
    local name ph ticket
    local seat
    local seat_list=""
    local seat_count=0

    show_trips

    echo

    readval tid "Trip ID: "
    readval cname "Passenger name: "
    readval phone "Phone number: "
    readval seats "Seat numbers (A1,A2): "
    readval uid "Staff user ID [1]: "

    uid="${uid:-1}"

    # Validate numeric inputs
    if [[ ! "$tid" =~ ^[0-9]+$ ]]; then
        echo "Invalid trip ID."
        return
    fi

    if [[ ! "$uid" =~ ^[0-9]+$ ]]; then
        echo "Invalid staff user ID."
        return
    fi

    name=$(sqlq "$cname")
    ph=$(sqlq "$phone")

    # Validate and prepare seat list
    IFS=',' read -ra seat_array <<< "$seats"

    for seat in "${seat_array[@]}"; do

        seat=$(echo "$seat" | xargs)

        if [[ -z "$seat" ]]; then
            continue
        fi

        if [[ ! "$seat" =~ ^[A-Za-z][0-9]+$ ]]; then
            echo "Invalid seat number: $seat"
            return
        fi

        seat=$(sqlq "$seat")

        if [[ -n "$seat_list" ]]; then
            seat_list+=","
        fi

        seat_list+="'$seat'"
        ((seat_count++))

    done

    if [[ "$seat_count" -eq 0 ]]; then
        echo "No seats selected."
        return
    fi

    # Prevent duplicate seat selection
    if [[ "$seat_count" -ne "${#seat_array[@]}" ]]; then
        echo "Please enter valid seat numbers."
        return
    fi

    ticket="BT$(date +%s)${RANDOM}"

    mysql_cmd "
        START TRANSACTION;

        SET @trip = $tid;
        SET @uid = $uid;
        SET @count = $seat_count;

        SET @fare = (
            SELECT r.fare
            FROM trips t
            JOIN routes r
                ON r.route_id = t.route_id
            WHERE t.trip_id = @trip
              AND t.trip_status = 'SCHEDULED'
        );

        SET @bus = (
            SELECT bus_id
            FROM trips
            WHERE trip_id = @trip
        );

        SET @valid = (
            SELECT COUNT(*)
            FROM bus_seats
            WHERE bus_id = @bus
              AND seat_number IN ($seat_list)
        );

        SET @taken = (
            SELECT COUNT(*)
            FROM booking_seats bs
            JOIN bookings b
                ON b.booking_id = bs.booking_id
            WHERE bs.trip_id = @trip
              AND b.booking_status = 'CONFIRMED'
              AND bs.seat_number IN ($seat_list)
        );

        INSERT INTO bookings (
            ticket_number,
            trip_id,
            customer_name,
            phone,
            seat_count,
            total_amount,
            booked_by
        )
        SELECT
            '$ticket',
            @trip,
            '$name',
            '$ph',
            @count,
            @count * @fare,
            @uid
        WHERE @fare IS NOT NULL
          AND @valid = @count
          AND @taken = 0;

        SET @bid = LAST_INSERT_ID();

        INSERT INTO booking_seats (
            booking_id,
            trip_id,
            seat_number
        )
        SELECT
            @bid,
            @trip,
            seat_number
        FROM bus_seats
        WHERE bus_id = @bus
          AND seat_number IN ($seat_list)
          AND @bid > 0;

        INSERT INTO payments (
            booking_id,
            amount,
            payment_method,
            payment_status
        )
        SELECT
            @bid,
            @count * @fare,
            'CASH',
            'PAID'
        WHERE @bid > 0;

        COMMIT;

        SELECT
            IF(
                @bid > 0,
                CONCAT(
                    'BOOKED. Ticket: $ticket',
                    ' | Amount: ',
                    @count * @fare
                ),
                'Booking failed: invalid trip, seat, or seat already booked.'
            );
    "
}

# -----------------------------------------------------
# Cancel ticket
# -----------------------------------------------------

cancel_ticket() {

    local ticket t

    readval ticket "Ticket number: "

    t=$(sqlq "$ticket")

    mysql_cmd "
        START TRANSACTION;

        SET @bid = (
            SELECT booking_id
            FROM bookings
            WHERE ticket_number = '$t'
              AND booking_status = 'CONFIRMED'
        );

        UPDATE bookings
        SET booking_status = 'CANCELLED'
        WHERE booking_id = @bid;

        UPDATE payments
        SET payment_status = 'REFUNDED'
        WHERE booking_id = @bid;

        INSERT INTO ticket_cancellations (
            booking_id,
            cancelled_by,
            seat_numbers,
            cancellation_reason
        )
        SELECT
            @bid,
            1,
            (
                SELECT GROUP_CONCAT(seat_number)
                FROM booking_seats
                WHERE booking_id = @bid
            ),
            'Cancelled through terminal'
        WHERE @bid IS NOT NULL;

        COMMIT;

        SELECT IF(
            @bid IS NULL,
            'Ticket not found or already cancelled.',
            'Ticket cancelled successfully.'
        );
    "
}

# -----------------------------------------------------
# Booking history
# -----------------------------------------------------

my_bookings() {

    local phone p

    readval phone "Passenger phone: "

    p=$(sqlq "$phone")

    mysql_cmd "
        SELECT
            ticket_number,
            customer_name,
            phone,
            seat_count,
            total_amount,
            booking_status,
            booking_time
        FROM bookings
        WHERE phone = '$p'
        ORDER BY booking_time DESC;
    "
}

# -----------------------------------------------------
# Admin: Add bus
# -----------------------------------------------------

admin_add_bus() {

    local n no ty cap
    local nn nno tty
    local seat_values=""
    local i row col seat

    readval n "Bus name: "
    readval no "Bus number: "
    readval ty "Bus type: "
    readval cap "Seat capacity [45]: "

    cap="${cap:-45}"

    if [[ ! "$cap" =~ ^[0-9]+$ ]] || \
       [[ "$cap" -lt 1 ]] || \
       [[ "$cap" -gt 100 ]]; then

        echo "Seat capacity must be between 1 and 100."
        return
    fi

    nn=$(sqlq "$n")
    nno=$(sqlq "$no")
    tty=$(sqlq "$ty")

    mysql_cmd "
        INSERT INTO buses (
            bus_name,
            bus_number,
            bus_type,
            seat_capacity
        )
        VALUES (
            '$nn',
            '$nno',
            '$tty',
            $cap
        );

        SELECT CONCAT(
            'Bus added. ID=',
            LAST_INSERT_ID()
        );
    "

    # Generate seats in Bash
    local bus_id

    bus_id=$(
        mysql_cmd "
            SELECT bus_id
            FROM buses
            WHERE bus_number = '$nno';
        "
    )

    for ((i=1; i<=cap; i++)); do

        row=$(( (i-1) / 4 ))
        col=$(( (i-1) % 4 + 1 ))

        seat="$(printf '%s' "$(printf "\\$(printf '%03o' $((65+row)))")")$col"

        seat_values+="($bus_id,'$seat'),"

    done

    seat_values="${seat_values%,}"

    mysql_cmd "
        INSERT INTO bus_seats (
            bus_id,
            seat_number
        )
        VALUES $seat_values;
    "

    echo "Seats generated successfully."
}

# -----------------------------------------------------
# Admin: Add route
# -----------------------------------------------------

admin_add_route() {

    local src dst dist fare
    local s d

    readval src "Source: "
    readval dst "Destination: "
    readval dist "Distance (km): "
    readval fare "Fare: "

    if [[ ! "$dist" =~ ^[0-9]+([.][0-9]+)?$ ]] || \
       [[ ! "$fare" =~ ^[0-9]+([.][0-9]+)?$ ]]; then

        echo "Distance and fare must be numeric."
        return
    fi

    s=$(sqlq "$src")
    d=$(sqlq "$dst")

    mysql_cmd "
        INSERT INTO routes (
            source,
            destination,
            distance,
            fare
        )
        VALUES (
            '$s',
            '$d',
            $dist,
            $fare
        );

        SELECT CONCAT(
            'Route added. ID=',
            LAST_INSERT_ID()
        );
    "
}

# -----------------------------------------------------
# Admin: Schedule trip
# -----------------------------------------------------

admin_add_trip() {

    echo
    echo "Available buses:"
    mysql_cmd "
        SELECT bus_id, bus_name, bus_number
        FROM buses
        WHERE status = 'ACTIVE';
    "

    echo
    echo "Available routes:"
    mysql_cmd "
        SELECT route_id, source, destination, fare
        FROM routes;
    "

    local bid rid date time

    readval bid "Bus ID: "
    readval rid "Route ID: "
    readval date "Date (YYYY-MM-DD): "
    readval time "Time (HH:MM:SS): "

    if [[ ! "$bid" =~ ^[0-9]+$ ]] || \
       [[ ! "$rid" =~ ^[0-9]+$ ]]; then

        echo "Invalid bus or route ID."
        return
    fi

    mysql_cmd "
        INSERT INTO trips (
            bus_id,
            route_id,
            departure_date,
            departure_time
        )
        VALUES (
            $bid,
            $rid,
            '$date',
            '$time'
        );

        SELECT CONCAT(
            'Trip added. ID=',
            LAST_INSERT_ID()
        );
    "
}

# -----------------------------------------------------
# Admin: Reports
# -----------------------------------------------------

admin_report() {

    echo
    echo "Booking and revenue report"

    mysql_cmd "
        SELECT
            COUNT(*) AS total_bookings,
            COALESCE(SUM(total_amount), 0) AS total_revenue
        FROM bookings
        WHERE booking_status = 'CONFIRMED';
    "
}

# -----------------------------------------------------
# Admin menu
# -----------------------------------------------------

admin_menu() {

    while true; do

        echo
        echo "================================"
        echo "           ADMIN MENU"
        echo "================================"
        echo "1. Add bus"
        echo "2. Add route"
        echo "3. Schedule trip"
        echo "4. View trips"
        echo "5. Booking/revenue report"
        echo "0. Back"

        local choice

        readval choice "Choice: "

        case "$choice" in

            1)
                admin_add_bus
                ;;

            2)
                admin_add_route
                ;;

            3)
                admin_add_trip
                ;;

            4)
                show_trips
                ;;

            5)
                admin_report
                ;;

            0)
                break
                ;;

            *)
                echo "Invalid choice."
                ;;

        esac

        waitkey

    done
}

# -----------------------------------------------------
# Main menu
# -----------------------------------------------------

while true; do

    header

    cat <<'MENU'
1. Search buses
2. View all scheduled trips
3. Book a ticket
4. Cancel a ticket
5. View booking history
6. Admin / staff menu
0. Exit
MENU

    local_choice=""

    readval local_choice "Select: "

    case "$local_choice" in

        1)
            search_trips
            ;;

        2)
            show_trips
            ;;

        3)
            book_ticket
            ;;

        4)
            cancel_ticket
            ;;

        5)
            my_bookings
            ;;

        6)
            admin_menu
            ;;

        0)
            echo "Thank you for using Bus Ticket Booking System."
            exit 0
            ;;

        *)
            echo "Invalid option."
            ;;

    esac

    waitkey

done