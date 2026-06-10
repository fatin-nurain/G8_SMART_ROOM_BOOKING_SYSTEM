<%-- 
    Document   : Room Management (SOA Optimized with Cancellation Handling)
    Created on : 3 Jun 2026
    Author     : User
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Protection Layer (Client-Side Gatekeeping via Session)
    String role = (String) session.getAttribute("role");
    if (session.getAttribute("user") == null || !"admin".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Room Management</title>
    <link rel="stylesheet" type="text/css" href="style.css">
    
    <style>
        /* 🌟 GAYA TAMBAHAN: Menyusun Atur Pengepala Utama & Butang Logout Admin */
        .header-bar { 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
            margin-bottom: 30px; 
            border-bottom: 2px solid #e2e8f0; 
            padding-bottom: 15px; 
        }
        .btn-logout { 
            background: #dc2626; 
            color: white; 
            padding: 8px 16px; 
            border-radius: 6px; 
            text-decoration: none; 
            font-weight: 600; 
            font-size: 14px; 
            display: inline-block;
            font-family: 'Segoe UI', sans-serif;
            transition: background 0.2s; 
            border: none;
            cursor: pointer;
        }
        .btn-logout:hover { 
            background: #b91c1c; 
        }
    </style>
    
    <script>
        // Automatik panggil Facility Inventory Service & Booking Service apabila skrin dimuatkan
        window.onload = function() {
            fetchRoomInventoryService();
            fetchMasterBookingLogService(); // 🌟 Panggil log tempahan pelajar sekali
        };

        // 1. CONSUME SERVICE (GET): Ambil data inventori bilik berformat JSON
        function fetchRoomInventoryService() {
            fetch('RoomServlet')
                .then(response => response.json())
                .then(data => {
                    if (data.status === "success") {
                        renderRoomTable(data.rooms);
                    } else {
                        alert("Error consuming service data: " + data.message);
                    }
                })
                .catch(err => console.error("Failed to connect to Facility Service:", err));
        }

        // 2. RENDER ENGINE: Membina baris jadual HTML secara dinamik berasaskan JSON payload
        function renderRoomTable(rooms) {
            const tbody = document.getElementById('roomTableBody');
            tbody.innerHTML = ''; // Kosongkan placeholder asal

            if (!rooms || rooms.length === 0) {
                tbody.innerHTML = '<tr><td colspan="6" style="text-align: center; color: #64748b;">No records found.</td></tr>';
                return;
            }

            rooms.forEach(r => {
                let currentStatus = r.availability;
                let statusClass = "Available";
                
                // Menetapkan kelas CSS untuk pewarnaan status dinamik mengikut reka bentuk asal
                if (currentStatus.toLowerCase() === "under maintenance" || currentStatus.toLowerCase() === "unavailable") {
                    statusClass = "Unavailable";
                } else if (currentStatus.toLowerCase() === "occupied" || currentStatus.toLowerCase() === "booked") {
                    statusClass = "Booked";
                }

                let cleanSpeciality = r.speciality ? r.speciality.replace(/'/g, "\\'") : "";
                let displaySpeciality = r.speciality ? r.speciality : "-";

                // Membina komponen baris DOM
                let row = `<tr>
                    <td style="color: #64748b;">\${r.id}</td>
                    <td style="font-weight: 600; color: #0f172a;">\${r.roomName}</td>
                    <td>\${r.capacity}</td>
                    <td>
                        <span class="\${statusClass}">● \${currentStatus}</span>
                    </td>
                    <td style="color: #64748b;">\${displaySpeciality}</td>
                    <td>
                        <div class="action-container">
                            <button type="button" class="btn-action btn-edit" 
                                onclick="openEditModal('\${r.id}', '\${r.roomName}', '\${r.capacity}', '\${cleanSpeciality}', '\${currentStatus}')">
                                Update
                            </button>
                            
                            \${currentStatus.toLowerCase() === 'available' ? `
                                <button type="button" class="btn-action" style="background-color: #475569; color: white;" onclick="toggleMaintenanceService('setMaintenance', \${r.id}, '\${r.roomName}')">Set Maintenance</button>
                            ` : `
                                <button type="button" class="btn-action btn-available" style="background-color: #059669; color: white;" onclick="toggleMaintenanceService('setAvailable', \${r.id}, '\${r.roomName}')">Set Available</button>
                            `}
                        </div>
                    </td>
                </tr>`;
                tbody.innerHTML += row;
            });
        }

        // 3. CONSUME SERVICE (GET - STATE UPDATE): Pengurusan Toggle Status Penyelenggaraan via API
        function toggleMaintenanceService(action, id, roomName) {
            if (confirm(`Set \${roomName} to \${action === 'setMaintenance' ? 'MAINTENANCE' : 'AVAILABLE'}?`)) {
                fetch(`RoomServlet?action=\${action}&id=\${id}`)
                    .then(response => response.json())
                    .then(data => {
                        if (data.status === "success") {
                            renderRoomTable(data.rooms); // Kemas kini UI terus menggunakan data respons terbaharu
                            window.location.reload(); // Paksa reload skrin supaya state memori dan DB kekal sinkroni
                        } else {
                            alert("State change failed: " + data.message);
                        }
                    })
                    .catch(err => console.error("Error mutating resource state:", err));
            }
        }

        // 🌟 FUNGSI BARU: Ambil data pembooking dari BookingServlet untuk dipaparkan di bawah
        function fetchMasterBookingLogService() {
            fetch('BookingServlet')
                .then(response => response.json())
                .then(data => {
                    if (data && data.status === "success") {
                        renderMasterBookingLog(data.bookings);
                    }
                })
                .catch(err => console.error("Ralat memuatkan log master admin:", err));
        }

        // 🌟 FUNGSI DIKEMASKINI: Menyokong aliran kerja kelulusan pembatalan secara langsung
        function renderMasterBookingLog(bookings) {
            const tbody = document.getElementById('adminBookingsLogTbody');
            tbody.innerHTML = '';

            if (!bookings || bookings.length === 0) {
                tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; color:#64748b; padding: 15px;">Tiada rekod tempahan aktif dalam sistem.</td></tr>';
                return;
            }

            // Susun dari ID paling besar/terbaharu ke bawah
            bookings.sort((a, b) => b.id - a.id);

            bookings.forEach(b => {
                // Tetapan warna teks dinamik mengikut status log transaksi
                let statusColor = "#10b981"; 
                if (b.status === "Confirmed") statusColor = "#059669";
                if (b.status === "Cancellation Pending") statusColor = "#d97706"; // Jingga
                if (b.status === "Cancelled") statusColor = "#dc2626"; // Merah mawar

                // Menjana butang kelulusan jika status memerlukan intervensi admin
                let actionButton = `<span style="color: #94a3b8; font-size: 13px;">No Action Required</span>`;
                if (b.status === "Cancellation Pending") {
                    actionButton = `<button type="button" class="btn-logout" style="background:#dc2626; padding: 4px 10px; font-size: 12px; border-radius:4px;" onclick="approveCancellation(\${b.id})">
                                        Approve Cancel 🔓
                                    </button>`;
                }
                
                let row = `<tr>
                    <td>#\${b.id}</td>
                    <td><span style="background:#eff6ff; padding:4px 8px; border-radius:4px; font-weight:600; color:#1e40af;">Bilik ID: \${b.roomId}</span></td>
                    <td><b style="color:#0f172a;">\${b.studentId}</b></td>
                    <td>\${b.bookingDate}</td>
                    <td><span style="background:#f1f5f9; padding:4px 6px; border-radius:4px; font-family:monospace;">\${b.timeSlot}</span></td>
                    <td><b style="color:\${statusColor};">\${b.status}</b></td>
                    <td style="text-align: center;">\${actionButton}</td>
                </tr>`;
                tbody.innerHTML += row;
            });
        }

        // 🌟 FUNGSI BARU: Hantar data parameter tindakan pembatalan ke CancelBookingServlet
        function approveCancellation(id) {
            if (confirm(`Luluskan permohonan pembatalan bagi Tempahan ID: #\${id}?`)) {
                fetch('CancelBookingServlet', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: 'bookingId=' + id + '&action=approve_cancel'
                })
                .then(response => response.json())
                .then(data => {
                    if (data.status === "success") {
                        alert(data.message);
                        fetchMasterBookingLogService(); // Kemas kini log tanpa pusingan reload penuh
                    } else {
                        alert("Gagal memproses permohonan: " + data.message);
                    }
                })
                .catch(err => console.error("Ralat komunikasi pelayan:", err));
            }
        }

        // 4. CONSUME SERVICE (POST - DATA MUTATION): Menguruskan penghantaran borang Insert & Update
        function submitRoomForm(event, formId) {
            event.preventDefault(); // Menyekat tingkah laku reload halaman tradisional
            const form = document.getElementById(formId);
            const formData = new URLSearchParams(new FormData(form));

            fetch('RoomServlet', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.status === "success") {
                    alert(data.message);
                    form.reset();
                    closeEditModal();
                    fetchRoomInventoryService(); // Meminta senarai data baharu untuk disinkronkan ke paparan
                } else {
                    alert("Transaction refused: " + data.message);
                }
            })
            .catch(err => console.error("Error dispatching form multi-part data:", err));
        }

        // KAWALAN MODAL POP-UP (Kekal dijalankan pada Client-Side)
        function openEditModal(id, name, capacity, speciality, availability) {
            document.getElementById('update_id').value = id;
            document.getElementById('update_name').value = name;
            document.getElementById('update_capacity').value = capacity;
            document.getElementById('update_speciality').value = speciality;
            document.getElementById('update_availability').value = availability;
            
            document.getElementById('roomEditModal').style.display = 'flex';
        }

        // close modal
        function closeEditModal() {
            document.getElementById('roomEditModal').style.display = 'none';
        }

        window.onclick = function(event) {
            var modal = document.getElementById('roomEditModal');
            if (event.target == modal) { modal.style.display = 'none'; }
        }
    </script>
</head>
<body>

<div class="container">
    
    <div class="header-bar">
        <h1 style="margin: 0;">Room Management</h1>
        <a href="LogoutServlet" class="btn-logout">Logout 🚪</a>
    </div>
    
    <table>
        <thead>
            <tr>
                <th style="width: 5%;">ID</th>
                <th style="width: 25%;">Room Details</th>
                <th style="width: 8%;">Cap.</th>
                <th style="width: 18%;">Current Status</th>
                <th style="width: 29%;">Speciality</th>
                <th style="width: 15%;">Action</th> 
            </tr>
        </thead>
        <tbody id="roomTableBody">
            <tr><td colspan="6" style="text-align: center; color: #64748b;">Awaiting payload from Facility Inventory Service...</td></tr>
        </tbody>
    </table>

    <%-- FORM: Add New Room --%>
    <div class="form-section">
        <h3>Add New Room</h3>
        <form id="addRoomForm" class="form-inline" onsubmit="submitRoomForm(event, 'addRoomForm')">
            <input type="hidden" name="action" value="insert">
            <div class="form-group">
                <label>Room Name</label>
                <input type="text" name="roomName" placeholder="e.g. Small Pod D" required>
            </div>
            <div class="form-group">
                <label>Capacity</label>
                <input type="number" name="capacity" placeholder="e.g. 4" required>
            </div>
            <div class="form-group" style="flex: 2;">
                <label>Speciality</label>
                <input type="text" name="speciality" placeholder="e.g. Smart TV, Whiteboard" required>
            </div>
            <button type="submit" class="btn-submit">Add Room</button>
        </form>
    </div>

    <hr style="border:0; border-top:1px solid #cbd5e1; margin-top:40px; margin-bottom: 20px;">

    <h3 style="color:#1e3a8a; display:flex; align-items:center; gap:8px;">
        📋 Live Reservation Log 
    </h3>
    <table style="width:100%; border-collapse: collapse; margin-top:15px; border:1px solid #e2e8f0;">
        <thead>
            <tr>
                <th style="background:#1e3a8a; color: white;">Booking ID</th>
                <th style="background:#1e3a8a; color: white;">Target Room</th>
                <th style="background:#1e3a8a; color: white;">Student ID</th>
                <th style="background:#1e3a8a; color: white;">Reserved Date</th>
                <th style="background:#1e3a8a; color: white;">Time Slot Window</th>
                <th style="background:#1e3a8a; color: white;">Transaction Status</th>
                <th style="background:#1e3a8a; color: white; width: 15%;">Action</th> </tr>
        </thead>
        <tbody id="adminBookingsLogTbody">
            <tr><td colspan="7" style="text-align:center; color:#64748b; padding: 15px;">Memuatkan data log transaksi pelajar...</td></tr>
        </tbody>
    </table>
</div>

<%-- MODAL POP-UP EDIT --%>
<div id="roomEditModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h3>Update Room Details</h3>
            <span class="close-btn" onclick="closeEditModal()">&times;</span>
        </div>
        <form id="editRoomForm" onsubmit="submitRoomForm(event, 'editRoomForm')">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="id" id="update_id">
            <input type="hidden" name="availability" id="update_availability">
            
            <div class="form-group">
                <label>Room Name</label>
                <input type="text" name="roomName" id="update_name" readonly style="background-color: #f1f5f9; color: #64748b;">
            </div>
            <div class="form-group">
                <label>Capacity</label>
                <input type="number" name="capacity" id="update_capacity" required>
            </div>
            <div class="form-group">
                <label>Speciality</label>
                <input type="text" name="speciality" id="update_speciality" required>
            </div>
            
            <div style="text-align: right; margin-top: 20px; display: flex; justify-content: flex-end; gap: 10px;">
                <button type="button" class="btn-action" onclick="closeEditModal()">Cancel</button>
                <button type="submit" class="btn-submit">Save Changes</button>
            </div>
        </form>
    </div>
</div>

</body>
</html>