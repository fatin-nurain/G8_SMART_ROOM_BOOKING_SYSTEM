package com.srbs.dao;

import com.srbs.model.Room;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RoomDAO {

    private String jdbcURL = "jdbc:mysql://localhost:3306/smart_booking";
    private String jdbcUsername = "root";
    private String jdbcPassword = "admin";

    private static final String INSERT_ROOM =
            "INSERT INTO rooms(room_name,capacity,availability,speciality) VALUES(?,?,?,?)";

    private static final String SELECT_ALL =
            "SELECT * FROM rooms";

    private static final String SELECT_BY_ID =
            "SELECT * FROM rooms WHERE id=?";

    private static final String UPDATE_ROOM =
            "UPDATE rooms SET room_name=?,capacity=?,availability=?,speciality=? WHERE id=?";

    private static final String DELETE_ROOM =
            "DELETE FROM rooms WHERE id=?";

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

    // 🌟 SOA UPGRADE: Mengembalikan nilai boolean untuk pengesahan transaksi API
    public boolean insertRoom(Room room) {
        boolean rowInserted = false;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT_ROOM)) {

            ps.setString(1, room.getRoomName());
            ps.setInt(2, room.getCapacity());
            ps.setString(3, room.getAvailability());
            ps.setString(4, room.getSpeciality());

            rowInserted = ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }
        return rowInserted;
    }

    public List<Room> selectAllRooms() {
        List<Room> rooms = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_ALL);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Room room = new Room();
                room.setId(rs.getInt("id"));
                room.setRoomName(rs.getString("room_name"));
                room.setCapacity(rs.getInt("capacity"));
                room.setAvailability(rs.getString("availability"));
                room.setSpeciality(rs.getString("speciality"));
                rooms.add(room);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return rooms;
    }

    public Room selectRoom(int id) {
        Room room = null;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_ID)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    room = new Room();
                    room.setId(rs.getInt("id"));
                    room.setRoomName(rs.getString("room_name"));
                    room.setCapacity(rs.getInt("capacity"));
                    room.setAvailability(rs.getString("availability"));
                    room.setSpeciality(rs.getString("speciality"));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return room;
    }

    // 🌟 SOA UPGRADE: Memulangkan boolean supaya Servlet tahu sama ada data berjaya dimutasi
    public boolean updateRoom(Room room) {
        boolean rowUpdated = false;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_ROOM)) {

            ps.setString(1, room.getRoomName());
            ps.setInt(2, room.getCapacity());
            ps.setString(3, room.getAvailability());
            ps.setString(4, room.getSpeciality());
            ps.setInt(5, room.getId());

            rowUpdated = ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }
        return rowUpdated;
    }

    // 🌟 SOA UPGRADE: Memulangkan status pemadaman untuk kawalan maklum balas klien
    public boolean deleteRoom(int id) {
        boolean rowDeleted = false;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(DELETE_ROOM)) {

            ps.setInt(1, id);
            rowDeleted = ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }
        return rowDeleted;
    }
}