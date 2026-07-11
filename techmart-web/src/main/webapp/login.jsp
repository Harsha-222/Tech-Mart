<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart - Authenticate</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;850&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Outfit', sans-serif;
            background: radial-gradient(circle at 50% 50%, #0c0f16 0%, #05070a 100%);
        }
        .glass {
            background: rgba(17, 24, 39, 0.45);
            backdrop-filter: blur(24px);
            -webkit-backdrop-filter: blur(24px);
            border: 1px solid rgba(255, 255, 255, 0.05);
        }
        .glow-border:hover {
            border-color: rgba(59, 130, 246, 0.3);
            box-shadow: 0 0 30px rgba(59, 130, 246, 0.1);
        }
    </style>
</head>
<body class="text-gray-100 flex min-h-screen items-center justify-center p-6">

<div class="w-full max-w-md glass rounded-3xl shadow-2xl p-10 border border-gray-800/80 glow-border transition duration-500 relative overflow-hidden">
    <div class="absolute w-64 h-64 bg-blue-500/10 rounded-full blur-3xl -top-24 -left-24"></div>
    <div class="absolute w-64 h-64 bg-purple-500/10 rounded-full blur-3xl -bottom-24 -right-24"></div>

    <div class="text-center mb-8 relative z-10">
        <h1 class="text-4xl font-extrabold tracking-widest bg-gradient-to-r from-blue-400 via-purple-500 to-indigo-400 bg-clip-text text-transparent">
            TECHMART
        </h1>
        <p class="text-gray-400 text-sm mt-3 font-medium">Enterprise E-Commerce Platform Gateway</p>
    </div>

    <%
        String success = request.getParameter("success");
        String error = request.getParameter("error");

        if ("registered".equals(success)) {
    %>
    <div class="bg-emerald-500/10 border border-emerald-500/30 text-emerald-400 text-xs font-semibold p-3.5 rounded-xl mb-6 text-center">
        Registration successful! Access your account.
    </div>
    <%
    } else if ("invalid".equals(error)) {
    %>
    <div class="bg-rose-500/10 border border-rose-500/30 text-rose-400 text-xs font-semibold p-3.5 rounded-xl mb-6 text-center">
        Access Denied: Invalid credentials.
    </div>
    <%
    } else if ("server_error".equals(error)) {
    %>
    <div class="bg-rose-500/10 border border-rose-500/30 text-rose-400 text-xs font-semibold p-3.5 rounded-xl mb-6 text-center">
        A system database error has occurred.
    </div>
    <%
        }
    %>

    <form action="auth" method="POST" class="space-y-6 relative z-10">
        <input type="hidden" name="action" value="login">

        <div>
            <label class="block text-xs uppercase font-semibold text-gray-450 tracking-wider mb-2">Email Address</label>
            <input type="email" name="email" required placeholder="name@example.com"
                   class="w-full bg-gray-950/70 border border-gray-800 rounded-xl px-4 py-3 text-white focus:outline-none focus:border-blue-500/50 transition duration-300 text-sm">
        </div>

        <div>
            <label class="block text-xs uppercase font-semibold text-gray-455 tracking-wider mb-2">Password</label>
            <input type="password" name="password" required placeholder="••••••••"
                   class="w-full bg-gray-950/70 border border-gray-800 rounded-xl px-4 py-3 text-white focus:outline-none focus:border-blue-500/50 transition duration-300 text-sm">
        </div>

        <button type="submit"
                class="w-full bg-gradient-to-r from-blue-600 to-indigo-700 hover:from-blue-500 hover:to-indigo-650 text-white font-bold py-3.5 rounded-xl shadow-lg hover:shadow-blue-500/15 transition duration-300 transform hover:-translate-y-0.5 mt-4">
            Authenticate Session
        </button>
    </form>

    <p class="text-center text-xs text-gray-450 mt-8 relative z-10 font-medium">
        New to TechMart?
        <a href="register.jsp" class="text-blue-400 hover:text-blue-300 font-bold transition">Create Account</a>
    </p>
</div>

</body>
</html>