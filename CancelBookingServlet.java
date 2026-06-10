package com.srbs.controller;

import com.google.gson.Gson;
import com.srbs.dao.BookingDAO;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

public class CancelBookingServlet extends HttpServlet {
    
    private BookingDAO bookingDAO = new BookingDAO();
    private Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> jsonResponse = new HashMap<>();

        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            String action = request.getParameter("action"); // "request_cancel" atau "approve_cancel"
            
            boolean success = false;
            String message = "";

            if ("request_cancel".equals(action)) {
                // 1. Pelajar mohon batal
                success = bookingDAO.updateBookingStatus(bookingId, "Cancellation Pending");
                message = "Permohonan pembatalan dihantar. Menunggu kelulusan Admin.";
            } else if ("approve_cancel".equals(action)) {
                // 2. Admin luluskan pembatalan
                success = bookingDAO.updateBookingStatus(bookingId, "Cancelled");
                message = "Tempahan telah berjaya dibatalkan.";
            }

            if (success) {
                jsonResponse.put("status", "success");
                jsonResponse.put("message", message);
            } else {
                jsonResponse.put("status", "error");
                jsonResponse.put("message", "Gagal mengemas kini status tempahan.");
            }
            
        } catch (Exception e) {
            jsonResponse.put("status", "error");
            jsonResponse.put("message", "Ralat Sistem: " + e.getMessage());
        }

        out.print(gson.toJson(jsonResponse));
        out.flush();
    }
}