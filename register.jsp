<%-- 
    Document   : Sign Up - Smart Room Booking (SOA Presentation Layer)
    Created on : 9 Jun 2026
    Author     : User
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Sign Up - Smart Room Booking</title>
    <style>
        body { 
            background: #f1f5f9; 
            font-family: 'Segoe UI', sans-serif; 
            margin: 0; 
            display: flex; 
            align-items: center; 
            justify-content: center; 
            min-height: 100vh; 
        }
        .register-card { 
            width: 100%; 
            max-width: 450px; 
            background: white; 
            padding: 35px; 
            border-radius: 12px; 
            box-shadow: 0 4px 15px rgba(0,0,0,0.05); 
        }
        h2 { 
            color: #0f172a; 
            margin-top: 0; 
            margin-bottom: 8px; 
            font-size: 24px;
        }
        p {
            color: #64748b;
            font-size: 14px;
            margin-bottom: 25px;
        }
        .form-group { 
            margin-bottom: 18px; 
            display: flex; 
            flex-direction: column; 
            gap: 6px; 
        }
        label { 
            font-size: 13px; 
            font-weight: 600; 
            color: #334155; 
        }
        input, select { 
            padding: 10px 12px; 
            border: 1px solid #cbd5e1; 
            border-radius: 6px; 
            font-size: 14px; 
            color: #0f172a;
            outline: none;
        }
        input:focus, select:focus {
            border-color: #2563eb;
        }
        
        /* 🌟 GAYA TAMBAHAN: Struktur Kontainer Kata Laluan dan Ikon Mata */
        .password-container {
            position: relative;
            display: flex;
            align-items: center;
        }
        .password-container input {
            width: 100%;
            padding-right: 40px; /* Beri ruang di kanan supaya teks tidak bertindih dengan ikon */
            box-sizing: border-box;
        }
        .eye-toggle {
            position: absolute;
            right: 12px;
            cursor: pointer;
            font-size: 18px;
            user-select: none;
            color: #64748b;
        }
        
        .btn-register { 
            width: 100%; 
            background: #2563eb; 
            color: white; 
            padding: 12px; 
            border: none; 
            border-radius: 6px; 
            cursor: pointer; 
            font-weight: bold; 
            font-size: 14px; 
            margin-top: 10px;
        }
        .btn-register:hover { 
            background: #1d4ed8; 
        }
        .footer-text { 
            text-align: center; 
            margin-top: 20px; 
            font-size: 13px; 
            color: #64748b; 
        }
        .footer-text a { 
            color: #2563eb; 
            text-decoration: none; 
            font-weight: 600; 
        }
    </style>
    
    <script>
        // 🌟 FUNGSI BARU: Mengawal mod paparan kata laluan secara Client-Side (Halaman Register)
        function toggleRegisterPassword() {
            const passwordInput = document.getElementById("registerPassword");
            const eyeIcon = document.getElementById("registerEyeIcon");
            
            if (passwordInput.type === "password") {
                passwordInput.type = "text";
                eyeIcon.textContent = "👁️‍🗨️"; // Mod mata terbuka
            } else {
                passwordInput.type = "password";
                eyeIcon.textContent = "👁️";  // Mod mata tertutup
            }
        }

        // Mengendalikan pendaftaran menggunakan JSON async (SOA Style)
        function handleRegister(event) {
            event.preventDefault(); // Menyekat submit page cara lama
            
            const form = document.getElementById('registerForm');
            const formData = new URLSearchParams(new FormData(form));

            fetch('RegisterServlet', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.status === "success") {
                    alert(data.message);
                    window.location.href = "login.jsp"; // Hantar ke login kalau success
                } else {
                    alert("Pendaftaran Ditolak: " + data.message);
                }
            })
            .catch(err => {
                console.error("Error dispatching register transaction:", err);
                alert("Ralat sistem: Gagal menghubungi perkhidmatan RegisterServlet.");
            });
        }
    </script>
</head>
<body>

<div class="register-card">
    <h2>Create an Account</h2>
    <p>Sign up to start managing and booking your smart rooms.</p>
    
    <form id="registerForm" onsubmit="handleRegister(event)">
        
        <div class="form-group">
            <label>User ID / Name (Untuk Log Masuk)</label>
            <input type="text" name="userId" placeholder="e.g. Ali or AhmadAdmin" required>
        </div>
        
        <div class="form-group">
            <label>Full Name</label>
            <input type="text" name="fullName" placeholder="e.g. Ali Bin Abu" required>
        </div>
        
        <div class="form-group">
            <label>Password</label>
            <div class="password-container">
                <input type="password" id="registerPassword" name="password" placeholder="••••••••" required>
                <span id="registerEyeIcon" class="eye-toggle" onclick="toggleRegisterPassword()">👁️</span>
            </div>
        </div>
        
        <div class="form-group">
            <label>Account Type / Role</label>
            <select name="role" required>
                <option value="student">Student</option>
                <option value="admin">Admin</option>
            </select>
        </div>
        
        <button type="submit" class="btn-register">Sign Up</button>
    </form>
    
    <div class="footer-text">
        Already have an account? <a href="login.jsp">Log In</a>
    </div>
</div>

</body>
</html>