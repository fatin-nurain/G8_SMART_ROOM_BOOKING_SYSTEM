<%-- 
    Document   : Student Dashboard (ViewBookings.jsp)
    Created on : 3 Jun 2026
    Author     : User
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Layer Keselamatan: Cek Sesi Pengguna
    String currentUser = (String) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Student Dashboard</title>
        <style>
            body { background: #f1f5f9; font-family: 'Segoe UI', sans-serif; margin: 0; padding: 20px; }
            .container { max-width: 1200px; margin: 0 auto; background: white; padding: 30px; border-radius: 12px; box-shadow: 0 4px 10px rgba(0,0,0,0.05); }
            h1, h2, h3 { color: #0f172a; margin: 0; }
            table { width: 100%; border-collapse: collapse; margin-bottom: 30px; border-radius: 8px; overflow: hidden; border: 1px solid #e2e8f0; }
            th { padding: 12px 15px; text-align: left; font-weight: 600; }
            td { padding: 12px 15px; border-bottom: 1px solid #e2e8f0; color: #334155; }
            tr:hover { background-color: #f8fafc; }
            .btn-submit { background: #2563eb; color: white; padding: 8px 16px; border-radius: 6px; text-decoration: none; font-weight: 500; display: inline-block; font-size: 14px; border: none; cursor: pointer; }
            .btn-disabled { background: #cbd5e1; color: #64748b; cursor: not-allowed; padding: 8px 16px; border-radius: 6px; border: none; font-size: 14px; }
            .btn-cancel { background: #d97706; color: white; padding: 6px 12px; border-radius: 4px; text-decoration: none; font-weight: 600; font-size: 13px; border: none; cursor: pointer; transition: background 0.2s; }
            .btn-cancel:hover { background: #b45309; }
            .badge-success { color: #059669; font-weight: 600; }
            .badge-warning { color: #d97706; font-weight: 600; }
            .badge-danger { color: #dc2626; font-weight: 600; }
            .nav-btn { color: white; padding: 10px 18px; border-radius: 8px; text-decoration: none; font-size: 14px; font-weight: bold; display: inline-block; }
            
            /* Gaya Tambahan Untuk Struktur Pengepala */
            .header-bar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; border-bottom: 2px solid #e2e8f0; padding-bottom: 15px; }
            .btn-logout { background: #dc2626; color: white; padding: 8px 16px; border-radius: 6px; text-decoration: none; font-weight: 600; font-size: 14px; transition: background 0.2s; }
            .btn-logout:hover { background: #b91c1c; }
        </style>
        
        <script>
            // Ambil session user dari JSP scriptlet
            var sessionUser = "<%= currentUser %>";

            window.onload = function() {
                fetchStudentDashboardData();
                
                var urlParams = new URLSearchParams(window.location.search);
                if (urlParams.has('error')) {
                    alert("Sistem Amaran: " + urlParams.get('error'));
                }
            };

            // 1. AMBIL DATA DARI SERVLET (COMPOSITE JSON)
            function fetchStudentDashboardData() {
                fetch('BookingServlet')
                    .then(function(response) { return response.json(); })
                    .then(function(data) {
                        if (data && data.status === "success") {
                            document.getElementById('gsonRoomsOutput').innerText = JSON.stringify(data, null, 2);
                            renderAvailableRooms(data.rooms);
                            renderStudentBookings(data.bookings);
                        } else {
                            alert("Gagal membaca struktur data pelayan.");
                        }
                    })
                    .catch(function(err) {
                        console.error("Ralat Rangkaian:", err);
                        renderAvailableRooms([]);
                        renderStudentBookings([]);
                    });
            }

            // 2. RENDER JADUAL BILIK
            function renderAvailableRooms(rooms) {
                var tbody = document.getElementById('roomsTbody');
                tbody.innerHTML = '';

                if (!rooms || rooms.length === 0) {
                    tbody.innerHTML = '<tr><td colspan="4" style="text-align:center; color:#64748b;">Tiada bilik didaftarkan.</td></tr>';
                    return;
                }

                rooms.forEach(function(r) {
                    var statusBadge = '<span class="badge-success">Available</span>';
                    var actionButton = '<a href="BookRoom.jsp?id=' + r.id + '" class="btn-submit">Book Now</a>';
                    
                    if (r.availability === "Under Maintenance") {
                        statusBadge = '<span class="badge-danger">Under Maintenance</span>';
                        actionButton = '<button class="btn-disabled" disabled>Unavailable</button>';
                    }

                    var row = '<tr>' +
                        '<td><b>' + r.roomName + '</b></td>' +
                        '<td>' + r.capacity + ' Pax</td>' +
                        '<td>' + statusBadge + '</td>' +
                        '<td>' + actionButton + '</td>' +
                        '</tr>';
                    
                    tbody.innerHTML += row;
                });
            }

            // 3. RENDER JADUAL TEMPAHAN (Sistem Filter Pintar & Aliran Pembatalan)
            function renderStudentBookings(bookings) {
                var tbody = document.getElementById('bookingsTbody');
                tbody.innerHTML = '';

                if (!bookings || bookings.length === 0) {
                    tbody.innerHTML = '<tr><td colspan="6" style="text-align:center; color:#64748b;">Tiada rekod tempahan dalam sistem.</td></tr>';
                    return;
                }

                // Tapis data tempahan: lowercase + trim untuk elak ralat typo huruf besar/kecil dalam DB
                var myFilteredBookings = bookings.filter(function(b) {
                    if (!b.studentId || !sessionUser) return false;
                    return b.studentId.toString().toLowerCase().trim() === sessionUser.toString().toLowerCase().trim();
                });

                var dataToRender = myFilteredBookings;
                if (myFilteredBookings.length === 0) {
                    console.warn("DEBUG: Filter spesifik kosong. Memaparkan senarai master log sebagai fallback.");
                    dataToRender = bookings; 
                }

                dataToRender.forEach(function(b) {
                    var studentDisplay = b.studentId ? b.studentId : "Umum";
                    
                    // 🎨 Pengurusan Warna Status Dinamik & Butang Aksi Batal
                    var currentStatus = b.status ? b.status : "Confirmed";
                    var statusStyle = 'class="badge-success"';
                    var actionButton = '';

                    if (currentStatus === "Confirmed") {
                        statusStyle = 'class="badge-success"';
                        // Hanya status Confirmed dibenarkan mohon pembatalan
                        actionButton = `<button type="button" class="btn-cancel" onclick="requestCancellation(\${b.id})">Cancel</button>`;
                    } else if (currentStatus === "Cancellation Pending") {
                        statusStyle = 'class="badge-warning"';
                        actionButton = '<span style="color:#94a3b8; font-size:13px;">Awaiting Admin...</span>';
                    } else if (currentStatus === "Cancelled") {
                        statusStyle = 'class="badge-danger"';
                        actionButton = '<span style="color:#cbd5e1; font-size:13px;">Archived</span>';
                    }
                    
                    var row = '<tr>' +
                        '<td>#' + b.id + '</td>' +
                        '<td><b>Bilik ID: ' + b.roomId + '</b> <small style="color:#64748b;">(' + studentDisplay + ')</small></td>' +
                        '<td>' + b.bookingDate + '</td>' +
                        '<td>' + b.timeSlot + '</td>' +
                        '<td><b ' + statusStyle + '>' + currentStatus + '</b></td>' +
                        '<td style="text-align:center;">' + actionButton + '</td>' +
                        '</tr>';
                    
                    tbody.innerHTML += row;
                });
            }

            // 🌟 FUNGSI BARU: Hantar permohonan pembatalan kepada CancelBookingServlet via API
            function requestCancellation(bookingId) {
                if (confirm("Are you sure you want to cancel this reservation? A cancellation request will be submitted to the Admin for approval..")) {
                    fetch('CancelBookingServlet', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: 'bookingId=' + bookingId + '&action=request_cancel'
                    })
                    .then(function(response) { return response.json(); })
                    .then(function(data) {
                        if (data.status === "success") {
                            alert(data.message);
                            fetchStudentDashboardData(); // Kemas kini paparan tanpa reload penuh
                        } else {
                            alert("Gagal memproses pembatalan: " + data.message);
                        }
                    })
                    .catch(function(err) {
                        console.error("Ralat memproses pembatalan:", err);
                        alert("Ralat sambungan pelayan ketika menghantar borang pembatalan.");
                    });
                }
            }

            function toggleDebugView() {
                var container = document.getElementById('gsonContainer');
                container.style.display = (container.style.display === 'none') ? 'block' : 'none';
            }
        </script>
    </head>
    <body>
        <div class="container">
            
            <div class="header-bar">
                <h1>Student Dashboard</h1>
                <a href="LogoutServlet" class="btn-logout">Logout 🚪</a>
            </div>

            <h3 style="margin-bottom: 15px;">Available Rooms (via Room Inventory Service)</h3>
            <table>
                <thead style="background: #059669; color: white;">
                    <tr>
                        <th>Room Name</th>
                        <th>Capacity</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody id="roomsTbody">
                    <tr><td colspan="4" style="text-align:center; padding:20px; color:#64748b;">Memuatkan data bilik...</td></tr>
                </tbody>
            </table>

            <div style="display:flex; justify-content:space-between; align-items:center; margin-top: 40px; margin-bottom:20px;">
                <h2 style="margin: 0;">My Bookings</h2>
                <div>
                    <a href="booking-success.jsp" class="nav-btn" style="background:#059669;">📄 View Latest Confirmation</a>
                    <a href="ViewBookings.jsp" class="nav-btn" style="background:#2563eb; margin-left:10px;">🔄 Refresh Dashboard</a>
                </div>
            </div>
            
            <table>
                <thead style="background: #1e293b; color: white;">
                    <tr>
                        <th style="width: 10%;">Booking ID</th>
                        <th style="width: 30%;">Room Info</th>
                        <th style="width: 15%;">Date</th>
                        <th style="width: 15%;">Time Slot</th>
                        <th style="width: 15%;">Status</th>
                        <th style="width: 15%; text-align: center;">Action</th> </tr>
                </thead>
                <tbody id="bookingsTbody">
                    <tr><td colspan="6" style="text-align:center; padding:20px; color:#64748b;">Memuatkan log transaksi tempahan...</td></tr>
                </tbody>
            </table>

            <div id="gsonContainer" style="display:none; background: #f1f5f9; padding: 15px; margin-top: 30px; border-radius: 8px; border: 1px dashed #cbd5e1;">
                <h4 style="margin-top:0; color:#475569;">GSON Native Data Stream:</h4>
                <pre id="gsonRoomsOutput" style="white-space: pre-wrap; font-family: monospace; font-size: 13px; color:#0f172a Haus;"></pre>
            </div>

            <div style="margin-top: 40px; text-align: center;">
                <button type="button" onclick="toggleDebugView()" style="background:none; border:none; color:#94a3b8; cursor:pointer; font-size:12px; text-decoration:underline;">
                    [Semak JSON API]
                </button>
            </div>
        </div>
    </body>
</html>