<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.User" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");

    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart - My Profile</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;500;705&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Outfit', sans-serif;
            background: radial-gradient(circle at 50% 50%, #0d1117 0%, #07090e 100%);
        }
        .font-mono {
            font-family: 'JetBrains Mono', monospace;
        }
        .glass {
            background: rgba(17, 24, 39, 0.7);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
        }
        .profile-border {
            border: 1px solid rgba(255, 255, 255, 0.05);
            transition: all 0.3s ease;
        }
        .profile-border:hover {
            border-color: rgba(59, 130, 246, 0.25);
            box-shadow: 0 8px 30px rgba(59, 130, 246, 0.1);
        }
    </style>
</head>
<body class="text-gray-100 min-h-screen flex flex-col">

<!-- NAVBAR -->
<nav class="glass border-b border-gray-800/80 sticky top-0 z-50 px-8 py-4 flex justify-between items-center">
    <a href="home" class="text-2xl font-extrabold tracking-wider bg-gradient-to-r from-blue-400 via-purple-500 to-indigo-400 bg-clip-text text-transparent">
        TECH<span class="text-white">MART</span>
    </a>
    <div class="flex items-center space-x-6">
        <a href="home" class="text-gray-400 hover:text-white text-sm font-semibold transition">← Back to Shop</a>
        <div class="h-6 w-px bg-gray-800"></div>
        <span class="text-sm text-gray-300">Logged in as: <span class="text-blue-400 font-semibold"><%= currentUser.getName() %></span></span>
    </div>
</nav>

<!-- MAIN CONTAINER -->
<main class="flex-grow max-w-2xl w-full mx-auto px-6 py-12 flex flex-col gap-8">

    <div>
        <h2 class="text-3xl font-extrabold tracking-tight bg-gradient-to-r from-white to-gray-400 bg-clip-text text-transparent">
            My Account Settings
        </h2>
        <p class="text-gray-400 text-sm mt-1">Audit security roles, update password credentials, and change your display name.</p>
    </div>

    <!-- NOTIFICATION -->
    <%
        String status = request.getParameter("status");
        if ("success".equals(status)) {
    %>
    <div class="p-4 rounded-xl border bg-emerald-500/10 border-emerald-500/30 text-emerald-400 text-sm font-semibold">
        🎉 Profile updated successfully!
    </div>
    <% } else if ("error".equals(status)) { %>
    <div class="p-4 rounded-xl border bg-rose-500/10 border-rose-500/30 text-rose-400 text-sm font-semibold">
        🚨 Could not update account settings.
    </div>
    <% } %>

    <!-- PROFILE CARD -->
    <div class="glass profile-border rounded-3xl p-8 shadow-2xl flex flex-col gap-6 relative overflow-hidden">
        <div class="absolute w-64 h-64 bg-blue-500/5 rounded-full blur-3xl -top-24 -left-24"></div>
        
        <div class="flex items-center gap-4 border-b border-gray-850 pb-6 mb-2">
            <span class="text-5xl bg-blue-500/10 p-4 rounded-2xl border border-blue-500/20 text-blue-400">👤</span>
            <div class="flex flex-col">
                <h3 class="text-xl font-bold text-white"><%= currentUser.getName() %></h3>
                <span class="text-xs text-blue-400 font-mono tracking-wider"><%= currentUser.getRole() %> ACCOUNT</span>
            </div>
        </div>

        <form action="profile" method="POST" class="flex flex-col gap-5 relative z-10">
            <div>
                <label class="text-xs uppercase text-gray-450 font-semibold tracking-wider block mb-2">Email Address (Non-editable)</label>
                <input type="email" disabled value="<%= currentUser.getEmail() %>" 
                       class="w-full bg-gray-950/70 border border-gray-800/80 rounded-xl px-4 py-3 text-gray-500 font-mono text-sm cursor-not-allowed">
            </div>

            <div>
                <label class="text-xs uppercase text-gray-450 font-semibold tracking-wider block mb-2">Full Display Name</label>
                <input type="text" name="name" required value="<%= currentUser.getName() %>"
                       class="w-full bg-gray-900 border border-gray-800 rounded-xl px-4 py-3 text-white focus:outline-none focus:border-blue-500/50 transition duration-300 text-sm">
            </div>

            <div>
                <label class="text-xs uppercase text-gray-450 font-semibold tracking-wider block mb-2">New Password (Leave blank to keep current)</label>
                <input type="password" name="password" placeholder="••••••••"
                       class="w-full bg-gray-900 border border-gray-800 rounded-xl px-4 py-3 text-white focus:outline-none focus:border-blue-500/50 transition duration-300 text-sm">
            </div>

            <button type="submit" class="w-full mt-4 bg-gradient-to-r from-blue-600 to-indigo-750 hover:from-blue-500 hover:to-indigo-650 text-white font-bold py-3.5 rounded-xl shadow-lg hover:shadow-blue-500/15 transition duration-300 transform hover:-translate-y-0.5">
                Save Account Updates
            </button>
        </form>
    </div>

</main>

<!-- FOOTER -->
<footer class="mt-auto border-t border-gray-900 bg-gray-950/80 py-6 text-center text-xs text-gray-550">
    <div class="max-w-2xl mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online. All Enterprise Rights Reserved.</p>
        <span class="text-gray-450 font-mono">Process: ${serverExecutionTime} ms</span>
    </div>
</footer>

</body>
</html>
