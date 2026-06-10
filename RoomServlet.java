package com.srbs.controller;

import com.google.gson.Gson;
import com.srbs.dao.RoomDAO;
import com.srbs.model.Room;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/RoomServlet")
public class RoomServlet extends HttpServlet {
    private RoomDAO roomDAO;
    private final Gson gson = new Gson();

    @Override
    public void init() { 
        roomDAO = new RoomDAO(); 
    }

    // 1. GET METHOD: Menguruskan pembekalan data senarai bilik & operasi kemas kini status ringkas
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> jsonResponse = new HashMap<>();

        String action = request.getParameter("action");
        String idStr = request.getParameter("id");

        try {
            if (action != null && idStr != null) {
                int id = Integer.parseInt(idStr);
                if ("delete".equals(action)) {
                    roomDAO.deleteRoom(id);
                    jsonResponse.put("operation", "delete_success");
                } else if ("setMaintenance".equals(action)) {
                    Room r = roomDAO.selectRoom(id);
                    if (r != null) {
                        r.setAvailability("Under Maintenance");
                        roomDAO.updateRoom(r);
                        jsonResponse.put("operation", "maintenance_success");
                    }
                } else if ("setAvailable".equals(action)) {
                    Room r = roomDAO.selectRoom(id);
                    if (r != null) {
                        r.setAvailability("Available");
                        roomDAO.updateRoom(r);
                        jsonResponse.put("operation", "activate_success");
                    }
                }
            }
            
            // Dapatkan senarai bilik yang paling dikemas kini
            List<Room> rooms = roomDAO.selectAllRooms();
            jsonResponse.put("status", "success");
            jsonResponse.put("rooms", rooms);

        } catch (Exception e) { 
            e.printStackTrace(); 
            jsonResponse.put("status", "error");
            jsonResponse.put("message", "Service Error (GET): " + e.getMessage());
        } finally {
            // JANGAN FORWARD KE JSP. Pulangkan semua data bilik & status operasi dalam bentuk JSON.
            out.print(this.gson.toJson(jsonResponse));
            out.flush();
        }
    }

    // 2. POST METHOD: Menguruskan penambahan (Insert) dan pengemaskinian (Update) maklumat bilik
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> jsonResponse = new HashMap<>();

        String action = request.getParameter("action");
        
        try {
            if ("insert".equals(action)) {
                Room room = new Room();
                room.setRoomName(request.getParameter("roomName"));
                room.setCapacity(Integer.parseInt(request.getParameter("capacity")));
                room.setSpeciality(request.getParameter("speciality"));
                room.setAvailability("Available");
                roomDAO.insertRoom(room);
                
                jsonResponse.put("status", "success");
                jsonResponse.put("message", "Room successfully registered into inventory.");
                
            } else if ("update".equals(action)) {
                Room room = new Room();
                room.setId(Integer.parseInt(request.getParameter("id")));
                room.setRoomName(request.getParameter("roomName"));
                room.setCapacity(Integer.parseInt(request.getParameter("capacity")));
                room.setSpeciality(request.getParameter("speciality"));
                room.setAvailability(request.getParameter("availability"));
                roomDAO.updateRoom(room);
                
                jsonResponse.put("status", "success");
                jsonResponse.put("message", "Room details updated successfully.");
            } else {
                jsonResponse.put("status", "error");
                jsonResponse.put("message", "Unknown inventory action.");
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
            jsonResponse.put("status", "fail");
            jsonResponse.put("message", "Inventory Transaction Failed: " + e.getMessage());
        } finally {
            // JANGAN SEND REDIRECT. Biarkan Frontend yang minta senarai data baharu secara asynchronous.
            out.print(this.gson.toJson(jsonResponse));
            out.flush();
        }
    }
}