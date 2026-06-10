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

@WebServlet("/AuthServlet")
public class AuthServlet extends HttpServlet {
    
    // Initialize Gson object untuk pertukaran data JSON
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
        
        String userid = request.getParameter("userid");
        String pass = request.getParameter("password");
        String role = request.getParameter("role");
        HttpSession session = request.getSession();

        System.out.println("DEBUG SOA: Request diterima -> User: " + userid + " | Role: " + role);

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/smart_booking", "root", "admin");
            
            String sql;
            if ("admin".equals(role)) {
                sql = "SELECT * FROM admins WHERE username=? AND password=?";
            } else {
                sql = "SELECT * FROM students WHERE name=? AND password=?";
            }
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, userid);
            ps.setString(2, pass);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                System.out.println("DEBUG SOA: Authentication Success!");
                
                // Kekalkan session untuk simpan status login dalam servlet container
                session.setAttribute("user", userid);
                session.setAttribute("role", role);
                
                // 2. JANGAN REDIRECT SERVER-SIDE. Pulangkan status kejayaan dan data metadata.
                jsonResponse.put("status", "success");
                jsonResponse.put("message", "Authentication successful.");
                jsonResponse.put("role", role); 
                
            } else {
                System.out.println("DEBUG SOA: Authentication Failed!");
                
                // 3. JANGAN FORWARD KE JSP. Pulangkan status error dalam format JSON.
                jsonResponse.put("status", "error");
                jsonResponse.put("message", "Invalid User ID or Password for role: " + role);
            }
            conn.close();
            
        } catch (Exception e) {
            System.out.println("DEBUG SOA: Database Exception -> " + e.getMessage());
            jsonResponse.put("status", "fail");
            jsonResponse.put("message", "Database Service Error: " + e.getMessage());
        }

        // 4. GENERATE OUTPUT: Tukar map menjadi String JSON dan hantar ke Frontend Service
        out.print(this.gson.toJson(jsonResponse));
        out.flush();
    }
}