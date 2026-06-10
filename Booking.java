package com.srbs.model;

/**
 * Entity Model: Booking
 * Bertindak sebagai objek pembawa data (Data Payload) dalam ekosistem SOA.
 */
public class Booking {

    private int id;
    private int roomId;
    private String studentId;
    private String bookingDate;
    private String timeSlot;
    private String status;

    // Constructor Kosong (Wajib kekal untuk kegunaan pustaka JSON Parsing/Reflection)
    public Booking() {}

    // 🌟 SOA UPGRADE: Overloaded Constructor untuk mempermudah pembinaan objek pantas di Servlet
    public Booking(int roomId, String studentId, String bookingDate, String timeSlot, String status) {
        this.roomId = roomId;
        this.studentId = studentId;
        this.bookingDate = bookingDate;
        this.timeSlot = timeSlot;
        this.status = status;
    }

    // ===== GETTER AND SETTER STANDARD =====

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getRoomId() {
        return roomId;
    }

    public void setRoomId(int roomId) {
        this.roomId = roomId;
    }

    public String getStudentId() {
        return studentId;
    }

    public void setStudentId(String studentId) {
        this.studentId = studentId;
    }

    public String getBookingDate() {
        return bookingDate;
    }

    public void setBookingDate(String bookingDate) {
        this.bookingDate = bookingDate;
    }

    public String getTimeSlot() {
        return timeSlot;
    }

    public void setTimeSlot(String timeSlot) {
        this.timeSlot = timeSlot;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}