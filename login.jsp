<%-- 
    Document   : SRBS Login (SOA Presentation Layer)
    Created on : 9 Jun 2026
    Author     : User
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>SRBS Login</title>
    <link rel="stylesheet" type="text/css" href="style.css">
    <style>
        .login-box { max-width: 400px; margin: 100px auto; padding: 30px; background: white; border-radius: 12px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); }
        .btn-login { width: 100%; background: #1e40af; color: white; padding: 12px; border: none; border-radius: 8px; cursor: pointer; margin-top: 20px; }
        .error-msg { color: red; text-align: center; margin-top: 15px; font-weight: 500; display: none; }
        
        /* 🌟 GAYA TAMBAHAN: Memastikan reka bentuk input password dan ikon mata kelihatan selari */
        .password-container {
            position: relative;
            display: flex;
            align-items: center;
        }
        .password-container input {
            width: 100%;
            padding-right: 40px; /* Beri ruang di kanan supaya teks password tidak bertindih dengan ikon mata */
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
    </style>
    
    <script>
        // 🌟 FUNGSI BARU: Mengawal mod paparan kata laluan secara Client-Side
        function toggleLoginPassword() {
            const passwordInput = document.getElementById("loginPassword");
            const eyeIcon = document.getElementById("loginEyeIcon");
            
            if (passwordInput.type === "password") {
                passwordInput.type = "text";
                eyeIcon.textContent = "👁️‍🗨️"; // Mod mata terbuka
            } else {
                passwordInput.type = "password";
                eyeIcon.textContent = "👁️";  // Mod mata tertutup
            }
        }

        // CONSUME AUTH SERVICE (POST): Menguruskan log masuk secara asinkronus via API JSON
        function submitLoginForm(event) {
            event.preventDefault(); // Sekat muat semula skrin (No page reload)
            
            const form = document.getElementById('loginForm');
            const errorElement = document.getElementById('errorBox');
            
            // Sembunyikan kotak ralat lama sekiranya ada cubaan log masuk baharu
            errorElement.style.display = 'none';
            errorElement.innerText = '';

            // Tukar data borang kepada format URL-encoded standard untuk dihantar ke Servlet
            const formData = new URLSearchParams(new FormData(form));

            fetch('AuthServlet', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.status === "success") {
                    // Keputusan hala tuju (Routing Business Logic) diuruskan secara dinamik di sebelah klien
                    if (data.role === "admin") {
                        window.location.href = "Room.jsp";
                    } else {
                        window.location.href = "ViewBookings.jsp"; // Student Dashboard
                    }
                } else {
                    // Paparkan ralat secara real-time tanpa memadam data input pengguna
                    errorElement.innerText = data.message || "Invalid credentials. Please try again.";
                    errorElement.style.display = 'block';
                }
            })
            .catch(err => {
                console.error("Identity Service communication error:", err);
                errorElement.innerText = "Error connecting to Authentication Service.";
                errorElement.style.display = 'block';
            });
        }
    </script>
</head>
<body>
    <div class="login-box">
        <h2 style="text-align: center;">SRBS Login</h2>
        
        <form id="loginForm" onsubmit="submitLoginForm(event)">
            <div class="form-group">
                <label>User ID / Username</label>
                <input type="text" name="userid" required>
            </div>
            
            <div class="form-group">
                <label>Password</label>
                <div class="password-container">
                    <input type="password" id="loginPassword" name="password" required>
                    <span id="loginEyeIcon" class="eye-toggle" onclick="toggleLoginPassword()">👁️</span>
                </div>
            </div>
            
            <div class="form-group">
                <label>Login As</label>
                <select name="role">
                    <option value="student">Student</option>
                    <option value="admin">Admin</option>
                </select>
            </div>
            <button type="submit" class="btn-login">Login</button>
            
            <div id="errorBox" class="error-msg"></div>
        </form>

        <div style="text-align: center; margin-top: 20px; font-size: 13.5px; color: #64748b;">
            Don't have an account? <a href="register.jsp" style="color: #1e40af; text-decoration: none; font-weight: 600;">Sign Up</a>
        </div>
    </div>
</body>
</html>