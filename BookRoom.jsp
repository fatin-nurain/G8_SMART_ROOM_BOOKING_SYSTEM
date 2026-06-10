<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Book Room</title>
    <style>
        body{ 
            background:#f1f5f9; 
            font-family:'Segoe UI', sans-serif; 
        }
        .container{ 
            width:600px; 
            margin:50px auto; 
            background:white; 
            padding:30px; 
            border-radius:12px; 
            box-shadow:0 4px 10px rgba(0,0,0,0.1); 
        }
        h2{ 
            text-align:center; 
            margin-bottom:25px; 
            color: #0f172a;
        }
        label{ 
            display:block; 
            margin-top:15px; 
            font-weight:bold; 
            color: #1e293b;
        }
        input, select{ 
            width:100%; 
            padding:10px; 
            margin-top:5px; 
            border:1px solid #cbd5e1; 
            border-radius:8px; 
            font-size: 14px;
            box-sizing: border-box;
        }
        .room-info{ 
            background:#eff6ff; 
            padding:15px; 
            border-radius:8px; 
            margin-bottom:20px; 
            display: none; 
            border-left: 4px solid #2563eb;
        }
        .btn{ 
            width:100%; 
            padding:12px; 
            border:none; 
            background:#2563eb; 
            color:white; 
            border-radius:8px; 
            margin-top:20px; 
            cursor:pointer; 
            font-weight: 600;
            font-size: 16px;
            transition: background 0.2s;
        }
        .btn:hover{ 
            background:#1d4ed8; 
        }
        .error-msg{ 
            color:#dc2626; 
            font-weight:bold; 
            text-align:center; 
            display:none; 
            background: #fee2e2;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<div class="container">
    <h2>Book Room</h2>
    
    <div id="errorBox" class="error-msg">
        <h3>Room Not Found or Service Unavailable</h3>
    </div>

    <div id="roomInfoBox" class="room-info">
        <b>Room Name :</b> <span id="lblRoomName">Loading...</span>
        <br><br>
        <b>Capacity :</b> <span id="lblCapacity">Loading...</span>
        <br><br>
        <b>Speciality :</b> <span id="lblSpeciality">Loading...</span>
    </div>

    <form id="bookingForm" action="BookingServlet" method="POST" style="display:none;">
        
        <input type="hidden" id="txtRoomId" name="roomId">

        <label>Student ID (Logged In)</label>
        <input type="text" id="txtStudentId" name="studentId" value="<%= session.getAttribute("user") %>" readonly style="background:#f1f5f9; color:#64748b; cursor:not-allowed;">

        <label>Booking Date</label>
        <input type="date" id="txtBookingDate" name="bookingDate" required>

        <label>Time Slot</label>
        <select id="ddlTimeSlot" name="timeSlot" required>
            <option value="">-- Sila Pilih Slot Masa --</option>
            <option value="08:00-10:00">08:00 AM - 10:00 AM</option>
            <option value="10:00-12:00">10:00 AM - 12:00 PM</option>
            <option value="12:00-14:00">12:00 PM - 02:00 PM</option>
            <option value="14:00-16:00">02:00 PM - 04:00 PM</option>
            <option value="16:00-18:00">04:00 PM - 06:00 PM</option>
        </select>

        <button type="submit" class="btn">Confirm Booking</button>
    </form>
</div>

<script>
const urlParams = new URLSearchParams(window.location.search);
const roomId = urlParams.get('id');

window.onload = function() {
    if (urlParams.has('error')) {
        if (urlParams.get('error') === 'SlotAlreadyTaken') {
            alert("Reservation Failed: Slot sudah diambil oleh pelajar lain pada tarikh dan masa tersebut!");
        } else {
            alert("Error: " + urlParams.get('error'));
        }
    }

    if (roomId) {
        loadRoomDataService(roomId);
    } else {
        showError();
    }
};

function loadRoomDataService(id) {
    fetch('BookingServlet') 
        .then(response => response.json())
        .then(data => {
            let room = null;
            
            if (data && data.status === "success" && data.rooms) {
                room = data.rooms.find(r => r.id == id);
            }

            if(room) {
                document.getElementById("txtRoomId").value = room.id;
                document.getElementById("lblRoomName").innerText = room.roomName;
                document.getElementById("lblCapacity").innerText = room.capacity;
                document.getElementById("lblSpeciality").innerText = room.speciality;
                
                document.getElementById("roomInfoBox").style.display = "block";
                document.getElementById("bookingForm").style.display = "block";
                document.getElementById("errorBox").style.display = "none";
            } else {
                showError();
            }
        })
        .catch(err => {
            console.error("Ralat komunikasi API:", err);
            showError();
        });
}

function showError() {
    document.getElementById("errorBox").style.display = "block";
    document.getElementById("roomInfoBox").style.display = "none";
    document.getElementById("bookingForm").style.display = "none";
}
</script>

</body>
</html>