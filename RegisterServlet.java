package com.srbs.controller;

import com.google.gson.Gson; // Menggunakan library Gson yang sedia ada dalam NetBeans kau
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

public class RegisterServlet extends HttpServlet {
    
    // Initialize Gson object untuk pertukaran data JSON seperti AuthServlet
    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. SET RESPOND HEADER KEPADA JSON (Wajib untuk standard SOA / Web Service)
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // Map untuk memegang struktur data JSON yang bakal dihantar balik
        Map<String, Object> jsonResponse = new HashMap<>();
        
        // Menangkap data daripada form pendaftaran
        String userid = request.getParameter("userId");
        String fullname = request.getParameter("fullName");
        String pass = request.getParameter("password");
        String role = request.getParameter("role");

        System.out.println("DEBUG SOA: Request Register -> UserID: " + userid + " | Name: " + fullname + " | Role: " + role);

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/smart_booking", "root", "admin");
            
            // Check sama ada user sudah wujud atau belum untuk mengelakkan duplication
            String checkSql;
            if ("admin".equals(role)) {
                checkSql = "SELECT * FROM admins WHERE username=?";
            } else {
                checkSql = "SELECT * FROM students WHERE name=?";
            }
            
            PreparedStatement checkPs = conn.prepareStatement(checkSql);
            checkPs.setString(1, userid);
            ResultSet checkRs = checkPs.executeQuery();
            
            if (checkRs.next()) {
                // Jika user ID dah digunakan dalam sistem
                jsonResponse.put("status", "error");
                jsonResponse.put("message", "User ID / Name '" + userid + "' sudah wujud dalam sistem bagi role: " + role);
            } else {
                // Proses memasukkan (INSERT) data pendaftaran baru jika belum wujud
                String insertSql;
                if ("admin".equals(role)) {
                    // Suaikan dengan nama kolum table admins kau (contoh di bawah mendaftar username & password)
                    insertSql = "INSERT INTO admins (username, password) VALUES (?, ?)";
                } else {
                    // Suaikan dengan nama kolum table students kau (contoh di bawah mendaftar name & password)
                    insertSql = "INSERT INTO students (name, password) VALUES (?, ?)";
                }
                
                PreparedStatement insertPs = conn.prepareStatement(insertSql);
                insertPs.setString(1, userid);
                insertPs.setString(2, pass);
                
                int rowsInserted = insertPs.executeUpdate();
                
                if (rowsInserted > 0) {
                    System.out.println("DEBUG SOA: Registration Success!");
                    jsonResponse.put("status", "success");
                    jsonResponse.put("message", "Pendaftaran akaun berjaya! Anda boleh log masuk sekarang.");
                } else {
                    jsonResponse.put("status", "error");
                    jsonResponse.put("message", "Gagal mendaftarkan akaun. Sila cuba lagi.");
                }
            }
            
            conn.close();
            
        } catch (Exception e) {
            System.out.println("DEBUG SOA: Register Database Exception -> " + e.getMessage());
            jsonResponse.put("status", "fail");
            jsonResponse.put("message", "Database Service Error: " + e.getMessage());
        }

        // 2. GENERATE OUTPUT: Tukar map menjadi String JSON dan hantar ke Frontend Service
        out.print(this.gson.toJson(jsonResponse));
        out.flush();
    }
}