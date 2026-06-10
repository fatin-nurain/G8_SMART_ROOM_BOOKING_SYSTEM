package com.srbs.controller;

import com.google.gson.Gson;
import com.srbs.dao.BookingDAO;
import com.srbs.dao.RoomDAO;
import com.srbs.model.Booking;
import com.srbs.model.Room;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/BookingServlet")
public class BookingServlet extends HttpServlet {

    private BookingDAO bookingDAO;
    private RoomDAO roomDAO;
    private final Gson gson = new Gson();

    @Override
    public void init() {
        bookingDAO = new BookingDAO();
        roomDAO = new RoomDAO();
    }

    // ==========================================================================================
    // 1. GET METHOD: Memulangkan data gabungan untuk Dashboard Student & Admin Log
    // ==========================================================================================
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        try {
            List<Room> listRooms = roomDAO.selectAllRooms();
            List<Booking> listBookings = bookingDAO.getAllBookings();

            // 🌟 LOGIK DINAMIK: Selesaikan masalah "Booked" pukal
            for (Room room : listRooms) {
                if (!"Under Maintenance".equalsIgnoreCase(room.getAvailability())) {
                    room.setAvailability("Available");
                }
            }

            // Menyatukan model inventori ke dalam satu kontena payload (Composite Object)
            Map<String, Object> responseData = new HashMap<>();
            responseData.put("status", "success");
            responseData.put("rooms", listRooms);
            responseData.put("bookings", listBookings); 

            // Menghantar data berformat JSON tulen terus ke klien
            out.print(this.gson.toJson(responseData));
            
        } catch (Exception e) {
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("status", "error");
            errorResponse.put("message", "Gagal mendapatkan data: " + e.getMessage());
            out.print(this.gson.toJson(errorResponse));
        } finally {
            out.flush();
        }
    }

    // ==========================================================================================
    // 2. POST METHOD: Transaction Service (Urus Tempahan Berdasarkan Tarikh & Masa)
    // ==========================================================================================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        HttpSession session = request.getSession();

        try {
            String roomIdRaw = request.getParameter("roomId");
            if (roomIdRaw == null || roomIdRaw.trim().isEmpty()) {
                response.sendRedirect("ViewBookings.jsp?error=MissingRoomID");
                return;
            }

            int roomId;
            try {
                roomId = Integer.parseInt(roomIdRaw.trim());
            } catch (NumberFormatException nfe) {
                response.sendRedirect("ViewBookings.jsp?error=InvalidRoomFormat");
                return;
            }

            // 🌟 PEMBETULAN IMPOR: Ambil sesi pengguna dengan selamat
            String sessionUser = (String) session.getAttribute("user");
            if (sessionUser == null) {
                response.sendRedirect("login.jsp?error=SessionExpired");
                return;
            }

            String bookingDate = request.getParameter("bookingDate");
            String timeSlot = request.getParameter("timeSlot");

            // 🌟 VALIDASI PERNIAGAAN: Semak jika slot masa + tarikh spesifik telah bertindih
            if (bookingDAO.isSlotBooked(roomId, bookingDate, timeSlot)) {
                response.sendRedirect("BookRoom.jsp?id=" + roomId + "&error=SlotAlreadyTaken");
                return;
            }

            // Membina entiti model transaksi baharu
            Booking booking = new Booking();
            booking.setRoomId(roomId);
            
            // Masukkan String nama pengguna ("Ali") secara eksplisit sebagai pengenalan identiti
            booking.setStudentId(sessionUser); 
            booking.setBookingDate(bookingDate);
            booking.setTimeSlot(timeSlot);
            booking.setStatus("Confirmed");
            
            // Masukkan rekod tempahan ke dalam DB melalui DAO
            booking = bookingDAO.insertBooking(booking);

            // Dapatkan data bilik semata-mata untuk cetakan resit kejayaan
            Room room = roomDAO.selectRoom(roomId);

            // Sediakan Model Komposit Resit dalam Sesi (Bentuk JSON String)
            Map<String, Object> receiptMap = new HashMap<>();
            receiptMap.put("roomName", room != null ? room.getRoomName() : "Room ID: " + roomId);
            receiptMap.put("speciality", room != null ? room.getSpeciality() : "-");
            receiptMap.put("bookingDate", booking.getBookingDate());
            receiptMap.put("timeSlot", booking.getTimeSlot());
            receiptMap.put("studentId", sessionUser); // Memastikan nama 'Ali' kekal konsisten pada resit JSON

            session.setAttribute("latestBookingJson", this.gson.toJson(receiptMap));
            session.setAttribute("latestBooking", booking);
            session.setAttribute("latestRoom", room);

            response.sendRedirect("booking-success.jsp");
            return;

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("ViewBookings.jsp?error=InternalTransactionError");
        }
    }
}