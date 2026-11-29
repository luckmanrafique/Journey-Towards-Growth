
package util;

import config.DatabaseConnection;
import com.openhtmltopdf.pdfboxout.PdfRendererBuilder;

import java.awt.Desktop;
import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.*;
import java.util.LinkedHashMap;
import java.util.Map;

public class TicketPDFGenerator {

    public File generateTicket(String ticketNumber) throws Exception {

        String sql = """
                SELECT
                    b.ticket_number,
                    b.customer_name,
                    b.phone,
                    b.seat_count,
                    b.total_amount,
                    b.booking_status,
                    bus.bus_name,
                    bus.bus_number,
                    r.source,
                    r.destination,
                    r.distance,
                    t.departure_date,
                    t.departure_time,
                    COALESCE(p.payment_method, 'N/A') AS payment_method,
                    COALESCE(p.payment_status, 'PENDING') AS payment_status,
                    (
                        SELECT GROUP_CONCAT(
                            bs.seat_number
                            ORDER BY bs.seat_number
                            SEPARATOR ', '
                        )
                        FROM booking_seats bs
                        WHERE bs.booking_id = b.booking_id
                    ) AS seat_numbers
                FROM bookings b
                JOIN trips t ON b.trip_id = t.trip_id
                JOIN buses bus ON t.bus_id = bus.bus_id
                JOIN routes r ON t.route_id = r.route_id
                LEFT JOIN payments p ON b.booking_id = p.booking_id
                WHERE b.ticket_number = ?
                ORDER BY p.payment_id DESC
                LIMIT 1
                """;

        Map<String, String> values = new LinkedHashMap<>();

        // Retrieve ticket information from database

        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, ticketNumber);

            try (ResultSet rs = ps.executeQuery()) {

                if (!rs.next()) {
                    throw new SQLException(
                            "Ticket not found: " + ticketNumber
                    );
                }

                values.put("ticketNumber",
                        rs.getString("ticket_number"));

                values.put("customerName",
                        rs.getString("customer_name"));

                values.put("phone",
                        rs.getString("phone"));

                values.put("busName",
                        rs.getString("bus_name"));

                values.put("busNumber",
                        rs.getString("bus_number"));

                values.put("source",
                        rs.getString("source"));

                values.put("destination",
                        rs.getString("destination"));

                values.put("distance",
                        rs.getString("distance") == null
                                ? "N/A"
                                : rs.getString("distance"));

                values.put("journeyDate",
                        rs.getString("departure_date"));

                values.put("departureTime",
                        rs.getString("departure_time"));

                values.put("seatCount",
                        String.valueOf(rs.getInt("seat_count")));

                values.put("seatNumbers",
                        rs.getString("seat_numbers") == null
                                ? "N/A"
                                : rs.getString("seat_numbers"));

                values.put("paymentMethod",
                        rs.getString("payment_method"));

                values.put("paymentStatus",
                        rs.getString("payment_status"));

                values.put("totalAmount",
                        String.format("%.2f",
                                rs.getDouble("total_amount")));
            }
        }

        // Load HTML template

        String html;

        try (InputStream input = getClass()
                .getResourceAsStream("/tickets/ticket-template.html")) {

            if (input == null) {
                throw new Exception(
                        "Ticket HTML template not found."
                );
            }

            html = new String(
                    input.readAllBytes(),
                    StandardCharsets.UTF_8
            );
        }

        // Replace HTML placeholders

        for (Map.Entry<String, String> entry : values.entrySet()) {

            String placeholder = "${" + entry.getKey() + "}";

            html = html.replace(
                    placeholder,
                    escapeHtml(entry.getValue())
            );
        }

        // Create output directory

        Path folder = Path.of("generated_tickets")
                .toAbsolutePath();

        Files.createDirectories(folder);

        String safeTicketNumber = ticketNumber.replaceAll(
                "[^a-zA-Z0-9._-]",
                "_"
        );

        File pdfFile = folder.resolve(
                safeTicketNumber + ".pdf"
        ).toFile();

        // Generate PDF

        try {
            PdfRendererBuilder builder = new PdfRendererBuilder();

            builder.useFastMode();
            builder.withHtmlContent(html, null);

            java.io.ByteArrayOutputStream output =
                    new java.io.ByteArrayOutputStream();

            builder.toStream(output);
            builder.run();

            byte[] pdfBytes = output.toByteArray();

            System.out.println("Generated PDF bytes: " + pdfBytes.length);

            if (pdfBytes.length == 0) {
                throw new Exception("OpenHTMLtoPDF generated an empty PDF.");
            }

            Files.write(pdfFile.toPath(), pdfBytes);

            System.out.println("Saved PDF size: " + Files.size(pdfFile.toPath()));

        } catch (Exception e) {
            Files.deleteIfExists(pdfFile.toPath());
            e.printStackTrace();
            throw new Exception("PDF generation failed: " + e.getMessage(), e);
        }

        // Verify generated PDF

        if (!pdfFile.exists() || pdfFile.length() == 0) {

            Files.deleteIfExists(pdfFile.toPath());

            throw new Exception(
                    "Generated PDF is empty."
            );
        }

        System.out.println(
                "PDF generated successfully: "
                        + pdfFile.getAbsolutePath()
        );

        System.out.println(
                "PDF file size: " + pdfFile.length() + " bytes"
        );

        // Open PDF automatically

        if (Desktop.isDesktopSupported()
                && Desktop.getDesktop().isSupported(
                Desktop.Action.OPEN)) {

            Desktop.getDesktop().open(pdfFile);

        } else {

            System.out.println(
                    "Automatic PDF opening is not supported."
            );
        }

        return pdfFile;
    }

    private String escapeHtml(String value) {

        if (value == null) {
            return "";
        }

        return value
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
}
