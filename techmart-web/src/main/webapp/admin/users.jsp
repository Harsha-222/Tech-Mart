<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.User" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");

    if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
        response.sendRedirect("../login.jsp");
        return;
    }

    if (request.getAttribute("users") == null) {
        response.sendRedirect("users");
        return;
    }

    List<User> usersList = (List<User>) request.getAttribute("users");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart Admin - Security Accounts</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;500;700&display=swap" rel="stylesheet">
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
        .neon-glow-purple {
            box-shadow: 0 0 20px rgba(168, 85, 247, 0.1);
        }
    </style>
</head>

<body class="text-gray-100 min-h-screen flex flex-col">

<!-- TOP NAV -->
<nav class="glass border-b border-gray-800/80 sticky top-0 z-50 px-8 py-4 flex justify-between items-center">
    <div class="flex items-center gap-3">
        <a href="dashboard" class="text-2xl font-extrabold tracking-wider bg-gradient-to-r from-blue-400 via-purple-500 to-indigo-400 bg-clip-text text-transparent">
            TECHMART <span class="text-white text-lg font-medium tracking-normal">ADMIN</span>
        </a>
    </div>

    <div class="flex items-center gap-6">
        <a href="dashboard" class="text-gray-400 hover:text-white text-sm font-semibold transition">← Dashboard</a>
        <div class="h-8 w-px bg-gray-800"></div>
        <div class="flex flex-col text-right">
            <span class="text-sm font-semibold text-gray-200"><%= currentUser.getName() %></span>
            <span class="text-xs text-blue-400 font-mono tracking-wider">SYSTEM ADMINISTRATOR</span>
        </div>
    </div>
</nav>

<!-- MAIN CONTAINER -->
<div class="flex-grow max-w-7xl w-full mx-auto p-8 flex flex-col gap-8">

    <!-- HEADER -->
    <div>
        <h2 class="text-3xl font-extrabold tracking-tight bg-gradient-to-r from-white to-gray-400 bg-clip-text text-transparent">
            Security Accounts Management
        </h2>
        <p class="text-gray-400 text-sm mt-1">Oversee registered system users, audit security roles, and terminate accounts.</p>
    </div>

    <!-- NOTIFICATION -->
    <%
        String status = request.getParameter("status");
        if (status != null) {
            String msg = "";
            if ("deleted".equals(status)) msg = "User account terminated successfully!";
            else if ("error".equals(status)) msg = "Could not delete user account.";
    %>
    <div class="p-4 rounded-xl border bg-purple-500/10 border-purple-500/30 text-purple-400 text-sm font-semibold">
        <%= msg %>
    </div>
    <% } %>

    <!-- USERS LIST -->
    <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-xl neon-glow-purple">
        <h3 class="text-xl font-bold text-white mb-6 font-sans">Registered System Accounts</h3>

        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse">
                <thead>
                    <tr class="border-b border-gray-850 text-gray-400 font-semibold text-xs tracking-wider uppercase">
                        <th class="py-3 px-4">User ID</th>
                        <th class="py-3 px-4">Full Name</th>
                        <th class="py-3 px-4">Email Address</th>
                        <th class="py-3 px-4 text-center">Assigned Role</th>
                        <th class="py-3 px-4 text-center font-semibold">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (usersList != null && !usersList.isEmpty()) {
                        for (User u : usersList) {
                    %>
                    <tr class="border-b border-gray-850 hover:bg-gray-850/20 text-sm transition duration-150">
                        <td class="py-4 px-4 font-mono font-bold text-xs text-purple-400">
                            #USR-<%= u.getId() %>
                        </td>
                        <td class="py-4 px-4 font-bold text-white">
                            <%= u.getName() %>
                        </td>
                        <td class="py-4 px-4 font-mono text-xs text-gray-400">
                            <%= u.getEmail() %>
                        </td>
                        <td class="py-4 px-4 text-center">
                            <%
                                String r = u.getRole();
                                String badgeStyle = "bg-blue-500/10 border-blue-500/20 text-blue-400";
                                if ("ADMIN".equals(r)) badgeStyle = "bg-purple-500/10 border-purple-500/20 text-purple-400";
                            %>
                            <span class="px-2.5 py-1 rounded text-xs font-bold <%= badgeStyle %> border">
                                <%= r %>
                            </span>
                        </td>
                        <td class="py-4 px-4 text-center">
                            <% if (u.getId() != currentUser.getId()) { %>
                            <form action="users" method="POST" onsubmit="return confirm('Are you sure you want to terminate this user account?');" style="display:inline;">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="<%= u.getId() %>">
                                <button type="submit" class="text-xs font-semibold bg-red-500/10 hover:bg-red-500/20 border border-red-500/30 text-red-400 px-3 py-1.5 rounded-lg transition">
                                    Terminate Account
                                </button>
                            </form>
                            <% } else { %>
                            <span class="text-xs text-gray-500 italic">Self (Active)</span>
                            <% } %>
                        </td>
                    </tr>
                    <% }
                    } else { %>
                    <tr>
                        <td colspan="5" class="py-8 text-center text-gray-500">No system accounts detected.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

</div>

<!-- FOOTER -->
<footer class="mt-auto border-t border-gray-900 bg-gray-950/80 py-6 text-center text-xs text-gray-500">
    <div class="max-w-7xl mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online Command Center. All Enterprise Rights Reserved.</p>
        <span class="text-gray-400 font-mono">Thread context: ${serverExecutionTime} ms</span>
    </div>
</footer>

</body>
</html>
