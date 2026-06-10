package com.srbs.model;

/**
 * Entity Model: Room
 * Bertindak sebagai blueprint data inventori bilik yang dipetakan 
 * terus ke format JSON Payload dalam seni bina SOA.
 */
public class Room {
    private int id;
    private String roomName;
    private int capacity;
    private String availability;
    private String speciality;

    // Constructor Kosong (Wajib ada untuk deserialization objek oleh enjin JSON/GSON)
    public Room() {}

    // Constructor Penuh untuk memudahkan pemulaan data pantas di peringkat DAO/Servlet
    public Room(int id, String roomName, int capacity, String availability, String speciality) {
        this.id = id;
        this.roomName = roomName;
        this.capacity = capacity;
        this.availability = availability;
        this.speciality = speciality;
    }

    // ===== GETTER AND SETTER STANDARD =====

    public int getId() { 
        return id; 
    }
    
    public void setId(int id) { 
        this.id = id; 
    }

    public String getRoomName() { 
        return roomName; 
    }
    
    public void setRoomName(String roomName) { 
        this.roomName = roomName; 
    }

    public int getCapacity() { 
        return capacity; 
    }
    
    public void setCapacity(int capacity) { 
        this.capacity = capacity; 
    }

    public String getAvailability() { 
        return availability; 
    }
    
    public void setAvailability(String availability) { 
        this.availability = availability; 
    }

    public String getSpeciality() { 
        return speciality; 
    }
    
    public void setSpeciality(String speciality) { 
        this.speciality = speciality; 
    }
}