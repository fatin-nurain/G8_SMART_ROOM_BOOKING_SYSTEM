<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Protection: Pastikan pengguna sudah log masuk sebelum melihat resit
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Ambil data JSON String yang dihantar oleh BookingServlet versi SOA dari session
    String latestBookingJson = (String) session.getAttribute("latestBookingJson");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Booking Confirmation</title>
    <style>
        .card { width: 450px; margin: 50px auto; background: white; padding: 30px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.1); border-top: 10px solid #2563eb; font-family: sans-serif; }
        .row { display: flex; justify-content: space-between; padding: 12px 0; border-bottom: 1px solid #f1f5f9; }
        .label { font-weight: bold; color: #64748b; }
        .btn-back { display: block; text-align: center; margin-top: 25px; padding: 10px; background: #2563eb; color: white; border-radius: 8px; text-decoration: none; }
        .error-msg { text-align: center; color: #ef4444; font-weight: bold; }
    </style>
    
    <script>
        // Membaca data JSON stream dari sesi server ke peranti klien secara selamat
        const rawJsonData = `<%= latestBookingJson != null ? latestBookingJson : "" %>`;

        window.onload = function() {
            if (rawJsonData.trim() !== "") {
                try {
                    // Nyah-bersiri (Deserialize) data JSON resit di sebelah client
                    const transaction = JSON.parse(rawJsonData);
                    renderReceipt(transaction);
                } catch (e) {
                    console.error("Ralat memproses data resit:", e);
                    showError();
                }
            } else {
                // Jika tiada rekod dalam sesi (contoh: user terus akses url tanpa booking)
                // Kita panggil BookingServlet (GET) untuk semak transaksi terakhir secara tak langsung
                fetchLatestTransactionService();
            }
        };

        // 1. CONSUME SERVICE (Alternatif): Tarik data transaksi terakhir jika tiada dalam sesi
        function fetchLatestTransactionService() {
            fetch('BookingServlet')
                .then(response => response.json())
                .then(data => {
                    if (data.status === "success" && data.bookings && data.bookings.length > 0) {
                        // Ambil transaksi paling terakhir milik pelajar ini
                        const studentId = "<%= session.getAttribute("user") %>";
                        const myBookings = data.bookings.filter(b => b.studentId === studentId);
                        
                        if(myBookings.length > 0) {
                            // Ambil elemen terakhir dalam array (tempahan terbaharu)
                            const latestBooking = myBookings[myBookings.length - 1];
                            
                            // Cari nama bilik yang sepadan dari data perkhidmatan bilik
                            const matchingRoom = data.rooms.find(r => r.id === latestBooking.roomId);
                            
                            // Gabungkan menjadi objek komposit resit
                            const transaction = {
                                roomName: matchingRoom ? matchingRoom.roomName : `Room ID: \${latestBooking.roomId}`,
                                speciality: matchingRoom ? matchingRoom.speciality : '-',
                                bookingDate: latestBooking.bookingDate,
                                timeSlot: latestBooking.timeSlot,
                                studentId: latestBooking.studentId
                            };
                            
                            renderReceipt(transaction);
                        } else {
                            showError();
                        }
                    } else {
                        showError();
                    }
                })
                .catch(err => {
                    console.error("Gagal berhubung dengan Reservation Service:", err);
                    showError();
                });
        }

        // 2. RENDER ENGINE: Masukkan data mentah ke dalam komponen HTML UI
        function renderReceipt(data) {
            document.getElementById('lblRoomName').innerText = data.roomName || 'N/A';
            document.getElementById('lblSpeciality').innerText = data.speciality || '-';
            document.getElementById('lblBookingDate').innerText = data.bookingDate || 'N/A';
            document.getElementById('lblTimeSlot').innerText = data.timeSlot || 'N/A';
            document.getElementById('lblStudentId').innerText = data.studentId || 'N/A';
            
            // Paparkan kontena kad resit setelah data siap diisi
            document.getElementById('receiptContent').style.display = 'block';
            document.getElementById('errorBox').style.display = 'none';
        }

        function showError() {
            document.getElementById('receiptContent').style.display = 'none';
            document.getElementById('errorBox').style.display = 'block';
        }
    </script>
</head>
<body style="background:#f1f5f9;">

<div class="card">
    <h2 style="text-align:center; margin-top:0;">Booking Confirmation</h2>
    
    <div id="errorBox" class="error-msg" style="display:none;">
        <p>No recent booking transaction found!</p>
        <a href="ViewBookings.jsp" class="btn-back">Return to Dashboard</a>
    </div>

    <div id="receiptContent" style="display:none;">
        <p style="text-align:center; color:#16a34a; font-weight:bold;">Status: SUCCESSFULLY CONFIRMED</p>
        <hr>
        
        <div class="row">
            <span class="label">Room Name:</span>
            <span id="lblRoomName">Loading...</span>
        </div>
        <div class="row">
            <span class="label">Speciality:</span>
            <span id="lblSpeciality">Loading...</span>
        </div>
        <div class="row">
            <span class="label">Booking Date:</span>
            <span id="lblBookingDate">Loading...</span>
        </div>
        <div class="row">
            <span class="label">Time Slot:</span>
            <span id="lblTimeSlot">Loading...</span>
        </div>
        <div class="row">
            <span class="label">Student ID:</span>
            <span id="lblStudentId">Loading...</span>
        </div>

        <a href="ViewBookings.jsp" class="btn-back">Back to Dashboard</a>
        <button onclick="window.print()" style="width:100%; margin-top:10px; padding:8px; cursor:pointer; background:none; border:1px solid #ccc; border-radius:8px;">Print Receipt</button>
    </div>
</div>

</body>
</html>