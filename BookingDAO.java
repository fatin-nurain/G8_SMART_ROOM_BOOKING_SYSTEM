package com.srbs.dao;

import com.srbs.model.Booking;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    private String jdbcURL = "jdbc:mysql://localhost:3306/smart_booking";
    private String jdbcUsername = "root";
    private String jdbcPassword = "admin";

    protected Connection getConnection() {
        Connection connection = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            connection = DriverManager.getConnection(jdbcURL, jdbcUsername, jdbcPassword);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return connection;
    }

    // Menguji status pertindihan slot tempahan
    public boolean isSlotBooked(int roomId, String bookingDate, String timeSlot) {
        String sql = "SELECT id FROM bookings WHERE room_id=? AND booking_date=? AND time_slot=?";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, roomId);
            ps.setString(2, bookingDate);
            ps.setString(3, timeSlot);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next(); // Pulangkan true jika slot sudah diduduki
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // 🌟 SOA UPGRADE: Mengembalikan objek lengkap termasuk Generated ID daripada Database
    

       public Booking insertBooking(Booking booking) {
    // 🌟 DIUBAH: Status terus dimasukkan sebagai 'Confirmed' secara automatik
    String sql = "INSERT INTO bookings (room_id, student_id, booking_date, time_slot, status) VALUES (?,?,?,?,'Confirmed')";
    try (Connection conn = getConnection();
         PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
        
        ps.setInt(1, booking.getRoomId());
        ps.setString(2, booking.getStudentId());
        ps.setString(3, booking.getBookingDate());
        ps.setString(4, booking.getTimeSlot());
        
        ps.executeUpdate();

        try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
            if (generatedKeys.next()) {
                booking.setId(generatedKeys.getInt(1));
            }
        }
        // Set nilai objek kembalian sebagai Confirmed untuk paparan UI klien
        booking.setStatus("Confirmed"); 
    } catch (Exception e) {
        e.printStackTrace();
    }
    return booking; 
}
       public boolean updateBookingStatus(int bookingId, String newStatus) {
    String sql = "UPDATE bookings SET status = ? WHERE id = ?";
    try (Connection conn = getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        
        ps.setString(1, newStatus);
        ps.setInt(2, bookingId);
        
        int rowsUpdated = ps.executeUpdate();
        return rowsUpdated > 0;
    } catch (Exception e) {
        e.printStackTrace();
        return false;
    }
}

    // Membawa keluar semua log rekod transaksi tempahan global
    public List<Booking> getAllBookings() {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT * FROM bookings";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Booking booking = new Booking();
                booking.setId(rs.getInt("id"));
                booking.setRoomId(rs.getInt("room_id"));
                booking.setStudentId(rs.getString("student_id"));
                booking.setBookingDate(rs.getString("booking_date"));
                booking.setTimeSlot(rs.getString("time_slot"));
                booking.setStatus(rs.getString("status"));

                bookings.add(booking);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return bookings;
    }
}