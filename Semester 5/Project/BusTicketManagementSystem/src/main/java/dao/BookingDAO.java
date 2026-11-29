
package dao;

import config.DatabaseConnection;

import java.sql.*;
import java.util.List;

public class BookingDAO {

    public boolean createBooking(
            int tripId,
            String customerName,
            String phone,
            List<String> seats,
            int bookedBy,
            String paymentMethod
    ) {

        if (seats == null || seats.isEmpty()) {
            return false;
        }

        String fareSQL = """
                SELECT r.fare
                FROM trips t
                JOIN routes r ON t.route_id = r.route_id
                WHERE t.trip_id = ?
                AND t.trip_status = 'SCHEDULED'
                AND t.departure_date >= CURDATE()
                """;

        String bookingSQL = """
                INSERT INTO bookings
                (ticket_number, trip_id, customer_name, phone,
                 seat_count, total_amount, booking_status, booked_by)
                VALUES (?, ?, ?, ?, ?, ?, 'CONFIRMED', ?)
                """;

        String seatCheckSQL = """
                SELECT COUNT(*)
                FROM booking_seats
                WHERE trip_id = ?
                AND seat_number = ?
                """;

        String seatInsertSQL = """
                INSERT INTO booking_seats
                (booking_id, trip_id, seat_number)
                VALUES (?, ?, ?)
                """;

        String paymentSQL = """
                INSERT INTO payments
                (booking_id, amount, payment_method, payment_status)
                VALUES (?, ?, ?, 'PAID')
                """;

        try (Connection con = DatabaseConnection.getConnection()) {

            con.setAutoCommit(false);

            try {
                double fare;

                try (PreparedStatement ps = con.prepareStatement(fareSQL)) {
                    ps.setInt(1, tripId);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Trip is not available.");
                        }

                        fare = rs.getDouble("fare");
                    }
                }

                for (String seat : seats) {
                    try (PreparedStatement ps =
                                 con.prepareStatement(seatCheckSQL)) {

                        ps.setInt(1, tripId);
                        ps.setString(2, seat);

                        try (ResultSet rs = ps.executeQuery()) {
                            rs.next();

                            if (rs.getInt(1) > 0) {
                                throw new SQLException(
                                        "Seat " + seat + " is already booked."
                                );
                            }
                        }
                    }
                }

                double totalAmount = fare * seats.size();

                String ticketNumber = "TKT-" +
                        System.currentTimeMillis();

                int bookingId;

                try (PreparedStatement ps = con.prepareStatement(
                        bookingSQL, Statement.RETURN_GENERATED_KEYS)) {

                    ps.setString(1, ticketNumber);
                    ps.setInt(2, tripId);
                    ps.setString(3, customerName);
                    ps.setString(4, phone);
                    ps.setInt(5, seats.size());
                    ps.setDouble(6, totalAmount);
                    ps.setInt(7, bookedBy);

                    ps.executeUpdate();

                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            throw new SQLException(
                                    "Unable to create booking."
                            );
                        }

                        bookingId = rs.getInt(1);
                    }
                }

                try (PreparedStatement ps =
                             con.prepareStatement(seatInsertSQL)) {

                    for (String seat : seats) {
                        ps.setInt(1, bookingId);
                        ps.setInt(2, tripId);
                        ps.setString(3, seat);
                        ps.addBatch();
                    }

                    ps.executeBatch();
                }

                try (PreparedStatement ps =
                             con.prepareStatement(paymentSQL)) {

                    ps.setInt(1, bookingId);
                    ps.setDouble(2, totalAmount);
                    ps.setString(3, paymentMethod);

                    ps.executeUpdate();
                }

                con.commit();
                return true;

            } catch (Exception e) {

                con.rollback();
                throw e;

            } finally {
                con.setAutoCommit(true);
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public String getLatestTicketNumber(int bookedBy) {

        String sql = """
            SELECT ticket_number
            FROM bookings
            WHERE booked_by = ?
            ORDER BY booking_id DESC
            LIMIT 1
            """;

        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, bookedBy);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getString("ticket_number");
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }

}
