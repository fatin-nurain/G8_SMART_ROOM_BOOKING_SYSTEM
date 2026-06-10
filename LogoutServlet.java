package com.srbs.controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

public class LogoutServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate(); // Hancurkan semua data sesi login (Ali, peranan, dll)
            System.out.println("DEBUG SOA: User logged out successfully.");
        }
        
        // Hantar pengguna balik ke skrin log masuk
        response.sendRedirect("login.jsp?message=LogoutSuccess");
    }
}