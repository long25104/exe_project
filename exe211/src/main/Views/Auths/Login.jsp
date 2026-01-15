<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập | Mây </title>

    <style>
        body {
            font-family: Arial, sans-serif;
            height: 100vh;
            background: linear-gradient(135deg, #f3efe6, #e6dfcf);
            display: flex;
            justify-content: center;
            align-items: center;
        }
        .login-box {
            width: 360px;
            background: white;
            padding: 30px;
            border-radius: 10px;
            border: 1px solid #d8cfc0;
            box-shadow: 0 6px 20px rgba(0,0,0,0.12);
        }
        h2 {
            text-align: center;
            color: #6b4f2c;
        }
        .form-group {
            margin-bottom: 16px;
        }
        input {
            width: 100%;
            padding: 10px;
        }
        button {
            width: 100%;
            padding: 12px;
            background: #9c7a3f;
            color: white;
            border: none;
        }
        .error {
            color: red;
            text-align: center;
            margin-bottom: 10px;
        }
    </style>
</head>

<body>

<div class="login-box">
    <h2>MÂY VIỆT</h2>

    <!-- Hiển thị lỗi nếu login sai -->
    <%
        String error = (String) request.getAttribute("error");
        if (error != null) {
    %>
        <div class="error"><%= error %></div>
    <%
        }
    %>

    <form action="login" method="post">
        <div class="form-group">
            <input type="text" name="username" placeholder="Username" required>
        </div>

        <div class="form-group">
            <input type="password" name="password" placeholder="Password" required>
        </div>

        <button type="submit">Đăng nhập</button>
    </form>
</div>

</body>
</html>
