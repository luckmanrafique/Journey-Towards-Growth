
#!/usr/bin/env bash
set -Eeuo pipefail

# ============================================================
#              BUS TICKET MANAGEMENT SYSTEM
#                       MAIN SCRIPT
# ============================================================

ROOT="$(cd "$(dirname "$0")" && pwd)"

DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-bus_ticket_db}"
DB_USER="${DB_USER:-root}"
DB_PASS="${DB_PASS:-}"

# ============================================================
#                       TERMINAL COLORS
# ============================================================

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    CYAN='\033[0;36m'
    MAGENTA='\033[0;35m'
    WHITE='\033[1;37m'
    GRAY='\033[0;90m'
    BOLD='\033[1m'
    RESET='\033[0m'
else
    RED=''
    GREEN=''
    YELLOW=''
    BLUE=''
    CYAN=''
    MAGENTA=''
    WHITE=''
    GRAY=''
    BOLD=''
    RESET=''
fi

# ============================================================
#                     MYSQL CONNECTION
# ============================================================

find_mysql() {
    if command -v mysql >/dev/null 2>&1; then
        command -v mysql
        return
    fi

    for p in \
        /c/xampp/mysql/bin/mysql.exe \
        /c/xampp/mysql/bin/mysql \
        /opt/lampp/bin/mysql
    do
        [[ -x "$p" ]] && {
            printf '%s\n' "$p"
            return
        }
    done

    return 1
}

MYSQL="${MYSQL:-$(find_mysql || true)}"

if [[ -z "$MYSQL" ]]; then
    echo "MySQL client not found. Start XAMPP and ensure mysql is on PATH." >&2
    exit 1
fi

if [[ -z "$DB_PASS" && -t 0 ]]; then
    read -r -s -p "MySQL password (Enter if blank): " DB_PASS
    echo
fi

# Original tab-separated output.
# Other functions depend on this format.

mysql_cmd() {
    local -a a=(
        -h "$DB_HOST"
        -P "$DB_PORT"
        -u "$DB_USER"
        "--database=$DB_NAME"
        --batch
        --raw
        --skip-column-names
    )

    [[ -n "$DB_PASS" ]] && a+=("-p$DB_PASS")

    "$MYSQL" "${a[@]}" -e "$1"
}

# Formatted table output for reports and display.

mysql_table_cmd() {
    local -a a=(
        -h "$DB_HOST"
        -P "$DB_PORT"
        -u "$DB_USER"
        "--database=$DB_NAME"
        --table
    )

    [[ -n "$DB_PASS" ]] && a+=("-p$DB_PASS")

    "$MYSQL" "${a[@]}" -e "$1"
}

# ============================================================
#                       HELPER FUNCTIONS
# ============================================================

sqlq() {
    local s=${1//\\/\\\\}
    s=${s//\'/\\\'}
    printf '%s' "$s"
}

num() {
    [[ "${1:-}" =~ ^[0-9]+$ ]]
}

waitkey() {
    read -r -p $'\nPress Enter to continue...' _ || true
}

msg() {
    printf "\n${YELLOW}➜${RESET} %b\n" "$*"
}

success_msg() {
    printf "\n${GREEN}✔ %b${RESET}\n" "$*"
}

error_msg() {
    printf "\n${RED}✘ %b${RESET}\n" "$*"
}

info_msg() {
    printf "\n${CYAN}ℹ %b${RESET}\n" "$*"
}

section_title() {
    printf "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
    printf "  ${BOLD}${WHITE}%s${RESET}\n" "$1"
    printf "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n\n"
}

# ============================================================
#                         MAIN HEADER
# ============================================================

header() {
    clear 2>/dev/null || true

    printf "\n"
    printf "${CYAN}╔══════════════════════════════════════════════════════════╗${RESET}\n"
    printf "${CYAN}║${RESET}                                                          ${CYAN}║${RESET}\n"
    printf "${CYAN}║${RESET}              ${BOLD}${WHITE}BUS TICKET MANAGEMENT SYSTEM${RESET}                ${CYAN}║${RESET}\n"
    printf "${CYAN}║${RESET}                                                          ${CYAN}║${RESET}\n"
    printf "${CYAN}║${RESET}                  ${GRAY}SMART BOOKING SYSTEM${RESET}                    ${CYAN}║${RESET}\n"
    printf "${CYAN}║${RESET}                                                          ${CYAN}║${RESET}\n"
    printf "${CYAN}╚══════════════════════════════════════════════════════════╝${RESET}\n"
    printf "\n"
}

# ============================================================
#                     DATABASE VALIDATION
# ============================================================

if ! mysql_cmd 'SELECT 1' >/dev/null 2>&1; then
    error_msg "Cannot connect to MySQL/database."
    info_msg "Run setup.sh and check your database settings."
    exit 1
fi

# ============================================================
#                        USER SESSION
# ============================================================

USER_ID=''
USER_ROLE=''
USER_NAME=''

# ============================================================
#                            LOGIN
# ============================================================

login() {
    local u p q row

    while [[ -z "$USER_ID" ]]; do

        header
        section_title "USER LOGIN"

        read -r -p "Username: " u
        read -r -s -p "Password: " p
        echo

        q=$(sqlq "$u")

        row=$(mysql_cmd "
            SELECT CONCAT(
                user_id, '|',
                role, '|',
                REPLACE(full_name, '|', '/')
            )
            FROM users
            WHERE username='$q'
              AND password_hash=SHA2('$(sqlq "$p")',256)
              AND is_active=1
            LIMIT 1;
        " 2>/dev/null || true)

        if [[ -n "$row" ]]; then

            IFS='|' read -r USER_ID USER_ROLE USER_NAME <<< "$row"

            success_msg "Welcome, $USER_NAME ($USER_ROLE)."

        else

            error_msg "Invalid username/password or inactive account."
            sleep 1

        fi

    done
}

# ============================================================
#                       VIEW ALL TRIPS
# ============================================================

show_trips() {

    section_title "SCHEDULED TRIPS"

    mysql_cmd "
        SELECT
            t.trip_id,
            b.bus_name,
            b.bus_number,
            CONCAT(r.source,' -> ',r.destination),
            t.departure_date,
            t.departure_time,
            FORMAT(r.fare,2),
            GREATEST(
                b.seat_capacity - (
                    SELECT COUNT(*)
                    FROM booking_seats bs
                    JOIN bookings bk
                        ON bk.booking_id=bs.booking_id
                    WHERE bs.trip_id=t.trip_id
                      AND bk.booking_status='CONFIRMED'
                ), 0
            ),
            t.trip_status
        FROM trips t
        JOIN buses b ON b.bus_id=t.bus_id
        JOIN routes r ON r.route_id=t.route_id
        ORDER BY t.departure_date,t.departure_time;
    " | awk -F '\t' '
        BEGIN {
            printf "%-5s %-18s %-12s %-30s %-12s %-10s %-10s %-8s %s\n",
            "ID","BUS","NUMBER","ROUTE","DATE","TIME","FARE","LEFT","STATUS";

            print "---------------------------------------------------------------------------------------------------------------"
        }

        {
            printf "%-5s %-18s %-12s %-30s %-12s %-10s %-10s %-8s %s\n",
            $1,$2,$3,$4,$5,$6,$7,$8,$9
        }
    '
}

# ============================================================
#                        SEARCH TRIPS
# ============================================================

search_trips() {

    local s d qs qd

    section_title "SEARCH BUSES"

    read -r -p "Departure city: " s
    read -r -p "Destination city: " d

    qs=$(sqlq "$s")
    qd=$(sqlq "$d")

    mysql_table_cmd "
        SELECT
            t.trip_id AS 'Trip ID',
            b.bus_name AS 'Bus',
            b.bus_number AS 'Bus Number',
            t.departure_date AS 'Date',
            t.departure_time AS 'Departure',
            FORMAT(r.fare,2) AS 'Fare',
            GREATEST(
                b.seat_capacity - (
                    SELECT COUNT(*)
                    FROM booking_seats bs
                    JOIN bookings bk
                        ON bk.booking_id=bs.booking_id
                    WHERE bs.trip_id=t.trip_id
                      AND bk.booking_status='CONFIRMED'
                ), 0
            ) AS 'Available Seats'
        FROM trips t
        JOIN buses b ON b.bus_id=t.bus_id
        JOIN routes r ON r.route_id=t.route_id
        WHERE LOWER(r.source)=LOWER('$qs')
          AND LOWER(r.destination)=LOWER('$qd')
          AND t.trip_status='SCHEDULED'
          AND t.departure_date>=CURDATE()
        ORDER BY t.departure_date,t.departure_time;
    "
}

# ============================================================
#                         SEAT DISPLAY
# ============================================================

show_seats() {

    local trip=$1
    local bus

    bus=$(mysql_cmd "
        SELECT bus_id
        FROM trips
        WHERE trip_id=$trip
          AND trip_status='SCHEDULED';
    ")

    [[ -n "$bus" ]] || {
        error_msg "Trip not found or not bookable."
        return 1
    }

    section_title "SEAT AVAILABILITY"

    info_msg "A1 = Available | A1[X] = Booked"

    mysql_cmd "
        SELECT GROUP_CONCAT(
            CONCAT(
                s.seat_number,
                IF(bs.seat_number IS NULL,'','[X]')
            )
            ORDER BY LENGTH(s.seat_number),s.seat_number
            SEPARATOR '  '
        )
        FROM bus_seats s
        LEFT JOIN (
            SELECT bs.seat_number
            FROM booking_seats bs
            JOIN bookings b
                ON b.booking_id=bs.booking_id
            WHERE bs.trip_id=$trip
              AND b.booking_status='CONFIRMED'
        ) bs ON bs.seat_number=s.seat_number
        WHERE s.bus_id=$bus;
    "
}

# ============================================================
#                         BOOK TICKET
# ============================================================

book_ticket() {

    local trip name phone seats method
    local qname qphone count fare ticket
    local qticket seat vals=''
    local seat
    local -a arr

    section_title "BOOK A TICKET"

    show_trips

    read -r -p "Trip ID: " trip

    num "$trip" || {
        error_msg "Invalid trip ID."
        return
    }

    show_seats "$trip" || return

    read -r -p "Passenger name: " name
    read -r -p "Phone: " phone
    read -r -p "Seat numbers (comma separated, e.g. A1,A2): " seats

    [[ -n "$name" && -n "$phone" && -n "$seats" ]] || {
        error_msg "All fields are required."
        return
    }

    seats=${seats//[[:space:]]/}
    seats=${seats^^}

    IFS=',' read -r -a arr <<< "$seats"

    count=${#arr[@]}

    (( count > 0 && count <= 10 )) || {
        error_msg "Select between 1 and 10 seats per booking."
        return
    }

    declare -A seen=()

    for seat in "${arr[@]}"; do

        [[ "$seat" =~ ^[A-Z]{1,2}[0-9]{1,2}$ ]] || {
            error_msg "Invalid seat: $seat"
            return
        }

        [[ -z "${seen[$seat]+x}" ]] || {
            error_msg "Duplicate seat selected."
            return
        }

        seen[$seat]=1
        vals+="'$(sqlq "$seat")',"

    done

    vals=${vals%,}

    qname=$(sqlq "$name")
    qphone=$(sqlq "$phone")

    read -r -p "Payment method (CASH/CARD/MOBILE_BANKING) [CASH]: " method

    method=${method:-CASH}
    method=${method^^}

    [[ "$method" =~ ^(CASH|CARD|MOBILE_BANKING)$ ]] || {
        error_msg "Invalid payment method."
        return
    }

    ticket="BTS$(date +%y%m%d%H%M%S)$RANDOM"
    qticket=$(sqlq "$ticket")

    mysql_cmd "
        START TRANSACTION;

        SET @trip=$trip;

        SET @bus=(
            SELECT bus_id
            FROM trips
            WHERE trip_id=@trip
              AND trip_status='SCHEDULED'
              AND departure_date>=CURDATE()
            FOR UPDATE
        );

        SET @fare=(
            SELECT r.fare
            FROM trips t
            JOIN routes r ON r.route_id=t.route_id
            WHERE t.trip_id=@trip
        );

        SET @valid=(
            SELECT COUNT(*)
            FROM bus_seats
            WHERE bus_id=@bus
              AND seat_number IN ($vals)
        );

        SET @taken=(
            SELECT COUNT(*)
            FROM booking_seats bs
            JOIN bookings b ON b.booking_id=bs.booking_id
            WHERE bs.trip_id=@trip
              AND b.booking_status='CONFIRMED'
              AND bs.seat_number IN ($vals)
        );

        INSERT INTO bookings(
            ticket_number,
            trip_id,
            customer_name,
            phone,
            seat_count,
            total_amount,
            booked_by
        )
        SELECT
            '$qticket',
            @trip,
            '$qname',
            '$qphone',
            $count,
            $count*@fare,
            $USER_ID
        WHERE @bus IS NOT NULL
          AND @valid=$count
          AND @taken=0;

        SET @bid=LAST_INSERT_ID();

        INSERT INTO booking_seats(
            booking_id,
            trip_id,
            seat_number
        )
        SELECT
            @bid,
            @trip,
            seat_number
        FROM bus_seats
        WHERE bus_id=@bus
          AND seat_number IN ($vals)
          AND @bid>0;

        INSERT INTO payments(
            booking_id,
            amount,
            payment_method,
            payment_status
        )
        SELECT
            @bid,
            $count*@fare,
            '$method',
            'PAID'
        WHERE @bid>0;

        COMMIT;

        SELECT IF(
            @bid>0,
            CONCAT(
                'SUCCESS|',
                @bid,
                '|',
                '$qticket',
                '|',
                FORMAT($count*@fare,2)
            ),
            'FAILED|Seat unavailable, invalid trip, or invalid seat.'
        );
    " | while IFS='|' read -r status bid tk amount; do

        if [[ "$status" == SUCCESS ]]; then

            section_title "BOOKING CONFIRMED"

            printf "${GREEN}Ticket Number :${RESET} %s\n" "$tk"
            printf "${GREEN}Booking ID    :${RESET} %s\n" "$bid"
            printf "${GREEN}Total Amount  :${RESET} %s\n" "$amount"

            success_msg "Your ticket has been booked successfully."

        else

            error_msg "$bid"

        fi

    done
}

# ============================================================
#                       CANCEL TICKET
# ============================================================

cancel_ticket() {

    local ticket qt reason qr

    section_title "CANCEL TICKET"

    read -r -p "Ticket number: " ticket
    read -r -p "Cancellation reason: " reason

    qt=$(sqlq "$ticket")
    qr=$(sqlq "${reason:-Cancelled by passenger}")

    mysql_cmd "
        START TRANSACTION;

        SET @bid=(
            SELECT booking_id
            FROM bookings
            WHERE ticket_number='$qt'
              AND booking_status='CONFIRMED'
            FOR UPDATE
        );

        UPDATE bookings
        SET booking_status='CANCELLED'
        WHERE booking_id=@bid;

        UPDATE payments
        SET payment_status='REFUNDED'
        WHERE booking_id=@bid;

        INSERT INTO ticket_cancellations(
            booking_id,
            cancelled_by,
            seat_numbers,
            cancellation_reason
        )
        SELECT
            @bid,
            $USER_ID,
            (
                SELECT GROUP_CONCAT(seat_number)
                FROM booking_seats
                WHERE booking_id=@bid
            ),
            '$qr'
        WHERE @bid IS NOT NULL;

        COMMIT;

        SELECT IF(
            @bid IS NULL,
            'Ticket not found/already cancelled.',
            'Ticket cancelled; payment marked REFUNDED.'
        );
    "
}

# ============================================================
#                      BOOKING HISTORY
# ============================================================

booking_history() {

    local phone q

    section_title "BOOKING HISTORY"

    read -r -p "Passenger phone: " phone

    q=$(sqlq "$phone")

    mysql_table_cmd "
        SELECT
            b.ticket_number AS 'Ticket Number',
            b.customer_name AS 'Passenger',
            b.phone AS 'Phone',
            b.seat_count AS 'Seats',
            GROUP_CONCAT(
                bs.seat_number
                ORDER BY bs.seat_number
            ) AS 'Seat Numbers',
            FORMAT(b.total_amount,2) AS 'Total Amount',
            b.booking_status AS 'Status',
            b.booking_time AS 'Booking Time'
        FROM bookings b
        LEFT JOIN booking_seats bs
            ON bs.booking_id=b.booking_id
        WHERE b.phone='$q'
        GROUP BY b.booking_id
        ORDER BY b.booking_time DESC;
    "
}

# ============================================================
#                         ADD NEW BUS
# ============================================================

admin_add_bus() {

    local name no type cap
    local qn qno qt id vals=''
    local i row col seat

    section_title "ADD NEW BUS"

    read -r -p "Bus name: " name
    read -r -p "Bus number: " no
    read -r -p "Bus type [AC]: " type
    read -r -p "Seat capacity [40]: " cap

    type=${type:-AC}
    cap=${cap:-40}

    num "$cap" && ((cap>=1 && cap<=100)) || {
        error_msg "Capacity must be 1-100."
        return
    }

    [[ -n "$name" && -n "$no" ]] || {
        error_msg "Name and number required."
        return
    }

    qn=$(sqlq "$name")
    qno=$(sqlq "$no")
    qt=$(sqlq "$type")

    mysql_cmd "
        INSERT INTO buses(
            bus_name,
            bus_number,
            bus_type,
            seat_capacity
        )
        VALUES('$qn','$qno','$qt',$cap);

        SELECT LAST_INSERT_ID();
    " | {
        read -r id

        for ((i=1;i<=cap;i++)); do

            row=$(( (i-1)/4 ))
            col=$(( (i-1)%4+1 ))

            seat="$(printf \\$(printf '%03o' $((65+row))))$col"

            vals+="($id,'$seat'),"

        done

        vals=${vals%,}

        mysql_cmd "
            INSERT INTO bus_seats(bus_id,seat_number)
            VALUES $vals;
        "

        success_msg "Bus added with ID $id and $cap seats."
    }
}

# ============================================================
#                         ADD NEW ROUTE
# ============================================================

admin_add_route() {

    local s d dist fare qs qd

    section_title "ADD NEW ROUTE"

    read -r -p "Source: " s
    read -r -p "Destination: " d
    read -r -p "Distance km: " dist
    read -r -p "Fare: " fare

    [[ "$dist" =~ ^[0-9]+([.][0-9]+)?$ &&
       "$fare" =~ ^[0-9]+([.][0-9]+)?$ ]] || {
        error_msg "Distance and fare must be numeric."
        return
    }

    qs=$(sqlq "$s")
    qd=$(sqlq "$d")

    mysql_cmd "
        INSERT INTO routes(
            source,
            destination,
            distance,
            fare
        )
        VALUES('$qs','$qd',$dist,$fare);

        SELECT CONCAT('Route added. ID=',LAST_INSERT_ID());
    "
}

# ============================================================
#                       SCHEDULE NEW TRIP
# ============================================================

admin_add_trip() {

    local bid rid date time

    section_title "SCHEDULE NEW TRIP"

    info_msg "Available buses"

    mysql_table_cmd "
        SELECT
            bus_id AS 'Bus ID',
            bus_name AS 'Bus Name',
            bus_number AS 'Bus Number'
        FROM buses
        WHERE status='ACTIVE';
    "

    info_msg "Available routes"

    mysql_table_cmd "
        SELECT
            route_id AS 'Route ID',
            source AS 'Source',
            destination AS 'Destination',
            fare AS 'Fare'
        FROM routes;
    "

    read -r -p "Bus ID: " bid
    read -r -p "Route ID: " rid
    read -r -p "Departure date YYYY-MM-DD: " date
    read -r -p "Departure time HH:MM:SS: " time

    num "$bid" && num "$rid" || {
        error_msg "Invalid IDs."
        return
    }

    [[ "$date" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ &&
       "$time" =~ ^([01][0-9]|2[0-3]):[0-5][0-9](:[0-5][0-9])?$ ]] || {
        error_msg "Invalid date/time format."
        return
    }

    mysql_cmd "
        INSERT INTO trips(
            bus_id,
            route_id,
            departure_date,
            departure_time
        )
        VALUES($bid,$rid,'$date','$time');

        SELECT CONCAT('Trip scheduled. ID=',LAST_INSERT_ID());
    "
}

# ============================================================
#                       ADMIN REPORTS
# ============================================================

admin_report() {

    section_title "BOOKING SUMMARY"

    mysql_table_cmd "
        SELECT
            COUNT(*) AS 'Bookings',
            COALESCE(
                SUM(booking_status='CONFIRMED'),0
            ) AS 'Confirmed',
            COALESCE(
                SUM(booking_status='CANCELLED'),0
            ) AS 'Cancelled',
            FORMAT(
                COALESCE(
                    SUM(
                        CASE
                            WHEN booking_status='CONFIRMED'
                            THEN total_amount
                            ELSE 0
                        END
                    ),0
                ),2
            ) AS 'Revenue'
        FROM bookings;
    "

    section_title "PAYMENT SUMMARY"

    mysql_table_cmd "
        SELECT
            payment_method AS 'Payment Method',
            COUNT(*) AS 'Transactions',
            FORMAT(
                COALESCE(
                    SUM(
                        CASE
                            WHEN payment_status='PAID'
                            THEN amount
                            ELSE 0
                        END
                    ),0
                ),2
            ) AS 'Collected'
        FROM payments
        GROUP BY payment_method
        ORDER BY payment_method;
    "

    success_msg "Report generated successfully."
}

# ============================================================
#                       CREATE STAFF
# ============================================================

admin_users() {

    local u p n q

    section_title "CREATE STAFF ACCOUNT"

    read -r -p "New username: " u
    read -r -p "Full name: " n
    read -r -s -p "Temporary password: " p
    echo

    [[ -n "$u" && -n "$p" && -n "$n" ]] || {
        error_msg "All fields required."
        return
    }

    q=$(sqlq "$u")

    mysql_cmd "
        INSERT INTO users(
            username,
            password_hash,
            full_name,
            role
        )
        VALUES(
            '$q',
            SHA2('$(sqlq "$p")',256),
            '$(sqlq "$n")',
            'STAFF'
        );

        SELECT 'Staff account created.';
    "
}

# ============================================================
#                       ADMIN CONTROL PANEL
# ============================================================

admin_menu() {

    [[ "$USER_ROLE" == ADMIN ]] || {
        error_msg "Admin privileges required."
        return
    }

    local c

    while true; do

        section_title "ADMIN CONTROL PANEL"

        printf "  ${CYAN}1.${RESET}  Add Bus\n"
        printf "  ${CYAN}2.${RESET}  Add Route\n"
        printf "  ${CYAN}3.${RESET}  Schedule Trip\n"
        printf "  ${CYAN}4.${RESET}  View Trips\n"
        printf "  ${CYAN}5.${RESET}  Reports\n"
        printf "  ${CYAN}6.${RESET}  Create Staff Account\n"
        printf "  ${RED}0.${RESET}  Back to Main Menu\n"

        printf "\n${YELLOW}Choose an option:${RESET} "
        read -r c

        case "$c" in

            1) admin_add_bus ;;
            2) admin_add_route ;;
            3) admin_add_trip ;;
            4) show_trips ;;
            5) admin_report ;;
            6) admin_users ;;
            0) break ;;
            *) error_msg "Invalid option. Please try again." ;;

        esac

        [[ "$c" == "0" ]] || waitkey

    done
}

# ============================================================
#                         APPLICATION
# ============================================================

login

while true; do

    header

    printf "${GREEN}Logged in:${RESET} ${BOLD}%s${RESET} " "$USER_NAME"
    printf "${GRAY}(%s)${RESET}\n\n" "$USER_ROLE"

    printf "${CYAN}━━━━━━━━━━━━━━━━━━ MAIN MENU ━━━━━━━━━━━━━━━━━━${RESET}\n\n"

    printf "  ${CYAN}1.${RESET}  Search Buses\n"
    printf "  ${CYAN}2.${RESET}  View All Scheduled Trips\n"
    printf "  ${CYAN}3.${RESET}  Book a Ticket\n"
    printf "  ${CYAN}4.${RESET}  Cancel a Ticket\n"
    printf "  ${CYAN}5.${RESET}  View Booking History\n"
    printf "  ${CYAN}6.${RESET}  Admin Panel\n"
    printf "  ${CYAN}7.${RESET}  Log Out\n"
    printf "  ${RED}0.${RESET}  Exit\n"

    printf "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"

    read -r -p "$(printf "${YELLOW}Select an option: ${RESET}")" choice || break

    case "$choice" in

        1) search_trips ;;
        2) show_trips ;;
        3) book_ticket ;;
        4) cancel_ticket ;;
        5) booking_history ;;
        6) admin_menu ;;

        7)
            USER_ID=''
            USER_ROLE=''
            USER_NAME=''
            login
            ;;

        0)
            printf "\n${GREEN}Thank you for using Bus Ticket Management System!${RESET}\n"
            exit 0
            ;;

        *)
            error_msg "Invalid option. Please try again."
            ;;

    esac

    waitkey

done
