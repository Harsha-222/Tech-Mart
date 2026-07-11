<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.User" %>
<%@ page import="lk.techmart.entity.Notification" %>
<%@ page import="lk.techmart.bean.PerformanceMetricsRegistry" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");

    if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
        response.sendRedirect("../login.jsp");
        return;
    }

    if (request.getAttribute("totalProducts") == null) {
        response.sendRedirect("dashboard");
        return;
    }

    long totalProducts = (Long) request.getAttribute("totalProducts");
    long totalOrders = (Long) request.getAttribute("totalOrders");
    long totalUsers = (Long) request.getAttribute("totalUsers");
    double totalRevenue = request.getAttribute("totalRevenue") != null ? (Double) request.getAttribute("totalRevenue") : 0.0;
    List<Notification> unreadNotifications = (List<Notification>) request.getAttribute("unreadNotifications");
    PerformanceMetricsRegistry registry = (PerformanceMetricsRegistry) request.getAttribute("metricsRegistry");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart Admin - Command Center</title>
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
        .neon-border-blue {
            box-shadow: 0 0 15px rgba(59, 130, 246, 0.15);
            border: 1px solid rgba(59, 130, 246, 0.3);
        }
        .neon-border-green {
            box-shadow: 0 0 15px rgba(34, 197, 94, 0.15);
            border: 1px solid rgba(34, 197, 94, 0.3);
        }
        .neon-border-purple {
            box-shadow: 0 0 15px rgba(168, 85, 247, 0.15);
            border: 1px solid rgba(168, 85, 247, 0.3);
        }
        .neon-glow-text {
            text-shadow: 0 0 8px rgba(59, 130, 246, 0.5);
        }
    </style>
</head>

<body class="text-gray-100 min-h-screen flex flex-col">

<!-- TOP NAV -->
<nav class="glass border-b border-gray-800/80 sticky top-0 z-50 px-8 py-4 flex justify-between items-center">
    <div class="flex items-center gap-3">
        <div class="w-3 h-3 rounded-full bg-blue-500 animate-ping"></div>
        <h1 class="text-2xl font-extrabold tracking-wider bg-gradient-to-r from-blue-400 via-purple-500 to-indigo-400 bg-clip-text text-transparent">
            TECHMART <span class="text-white text-lg font-medium tracking-normal">ADMIN</span>
        </h1>
    </div>

    <div class="flex items-center gap-6">
        <div class="flex flex-col text-right">
            <span class="text-sm font-semibold text-gray-200"><%= currentUser.getName() %></span>
            <span class="text-xs text-blue-400 font-mono tracking-wider">SYSTEM ADMINISTRATOR</span>
        </div>
        <div class="h-8 w-px bg-gray-800"></div>
        <a href="../logout" class="bg-gradient-to-r from-red-600 to-rose-700 hover:from-red-500 hover:to-rose-600 text-white font-semibold px-5 py-2.5 rounded-xl shadow-lg hover:shadow-red-500/20 transition duration-300 transform hover:-translate-y-0.5">
            Log Out
        </a>
    </div>
</nav>

<!-- MAIN CONTAINER -->
<div class="flex-grow max-w-7xl w-full mx-auto p-8 flex flex-col gap-10">

    <!-- HEADER & STATUS -->
    <div class="flex flex-col md:flex-row md:items-center justify-between gap-6">
        <div>
            <h2 class="text-4xl font-extrabold tracking-tight bg-gradient-to-r from-white to-gray-400 bg-clip-text text-transparent">
                Command Center Overview
            </h2>
            <p class="text-gray-400 mt-2 text-sm md:text-base">
                Real-time monitoring and administrative tools for TechMart Online Modernization Project.
            </p>
        </div>
        <div class="glass border border-gray-800 rounded-2xl px-5 py-3.5 flex items-center gap-3">
            <span class="relative flex h-3.5 w-3.5">
                <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-green-400 opacity-75"></span>
                <span class="relative inline-flex rounded-full h-3.5 w-3.5 bg-green-500"></span>
            </span>
            <span class="text-xs font-mono text-gray-400 tracking-wider">
                EJB PERSISTENT TIMERS ACTIVATED
            </span>
        </div>
    </div>

    <!-- SYSTEM ALERTS & NOTIFICATIONS -->
    <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-2xl relative overflow-hidden flex flex-col gap-4">
        <div class="flex items-center justify-between border-b border-gray-800/80 pb-4">
            <h3 class="text-base font-bold text-white tracking-wide flex items-center gap-3">
                <span class="relative flex h-3 w-3">
                    <% if (unreadNotifications != null && !unreadNotifications.isEmpty()) { %>
                        <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-red-400 opacity-75"></span>
                        <span class="relative inline-flex rounded-full h-3 w-3 bg-red-500"></span>
                    <% } else { %>
                        <span class="relative inline-flex rounded-full h-3 w-3 bg-blue-500"></span>
                    <% } %>
                </span>
                🔔 Command Center Notifications
            </h3>
            <% if (unreadNotifications != null && !unreadNotifications.isEmpty()) { %>
                <form action="dashboard" method="POST">
                    <input type="hidden" name="action" value="dismissAll">
                    <button type="submit" class="bg-gray-800 hover:bg-gray-700 text-gray-300 hover:text-white text-xs font-semibold px-4 py-2 rounded-xl transition duration-300 border border-gray-750">
                        Mark All as Read
                    </button>
                </form>
            <% } %>
        </div>

        <div class="flex flex-col gap-3 max-h-60 overflow-y-auto pr-2">
            <% if (unreadNotifications != null && !unreadNotifications.isEmpty()) { 
                for (Notification notif : unreadNotifications) {
            %>
                <div class="flex items-start gap-4 p-4 rounded-2xl bg-gray-900/40 border border-gray-850 hover:border-red-900/30 transition duration-300">
                    <span class="text-xl p-2 rounded-lg <%= notif.getTitle().toLowerCase().contains("low stock") ? "bg-amber-500/10 text-amber-400" : "bg-blue-500/10 text-blue-400" %>">
                        <%= notif.getTitle().toLowerCase().contains("low stock") ? "⚠️" : "🛒" %>
                    </span>
                    <div class="flex-grow">
                        <div class="flex justify-between items-start gap-4">
                            <h4 class="text-sm font-bold text-gray-200"><%= notif.getTitle() %></h4>
                            <span class="text-[10px] text-gray-500 font-mono mt-0.5"><%= notif.getCreatedAt() %></span>
                        </div>
                        <p class="text-xs text-gray-400 mt-1 leading-relaxed"><%= notif.getMessage() %></p>
                    </div>
                </div>
            <% 
                }
            } else { %>
                <div class="text-center py-6 text-gray-500 text-sm">
                    ✅ System status stable. No pending administrative alerts.
                </div>
            <% } %>
        </div>
    </div>

    <!-- CARDS METRICS -->
    <div class="grid grid-cols-1 md:grid-cols-4 gap-6">

        <!-- PRODUCTS -->
        <div class="glass p-6 rounded-2xl border border-gray-800/80 hover:border-blue-500/50 hover:neon-border-blue transition duration-500 flex flex-col justify-between group">
            <div class="flex justify-between items-start">
                <div>
                    <h3 class="text-gray-400 font-medium tracking-wide uppercase text-[10px]">Total Products</h3>
                    <p class="text-4xl font-extrabold text-blue-400 mt-3 font-mono group-hover:scale-105 transition duration-300"><%= totalProducts %></p>
                </div>
                <span class="text-3xl bg-blue-500/10 p-2.5 rounded-2xl text-blue-400 border border-blue-500/20 group-hover:rotate-6 transition duration-300">📦</span>
            </div>
            <a href="products" class="mt-6 text-blue-400 hover:text-blue-300 text-xs font-semibold flex items-center gap-1.5 group/link">
                Manage Inventory
                <span class="group-hover/link:translate-x-1.5 transition duration-300">→</span>
            </a>
        </div>

        <!-- ORDERS -->
        <div class="glass p-6 rounded-2xl border border-gray-800/80 hover:border-green-500/50 hover:neon-border-green transition duration-500 flex flex-col justify-between group">
            <div class="flex justify-between items-start">
                <div>
                    <h3 class="text-gray-400 font-medium tracking-wide uppercase text-[10px]">Processed Orders</h3>
                    <p class="text-4xl font-extrabold text-green-400 mt-3 font-mono group-hover:scale-105 transition duration-300"><%= totalOrders %></p>
                </div>
                <span class="text-3xl bg-green-500/10 p-2.5 rounded-2xl text-green-400 border border-green-500/20 group-hover:rotate-6 transition duration-300">💵</span>
            </div>
            <a href="orders" class="mt-6 text-green-400 hover:text-green-300 text-xs font-semibold flex items-center gap-1.5 group/link">
                View & Fulfill Orders
                <span class="group-hover/link:translate-x-1.5 transition duration-300">→</span>
            </a>
        </div>

        <!-- REVENUE -->
        <div class="glass p-6 rounded-2xl border border-gray-800/80 hover:border-amber-500/50 hover:shadow-[0_0_15px_rgba(245,158,11,0.15)] transition duration-500 flex flex-col justify-between group">
            <div class="flex justify-between items-start">
                <div>
                    <h3 class="text-gray-400 font-medium tracking-wide uppercase text-[10px]">Total Revenue</h3>
                    <p class="text-2xl font-black text-amber-400 mt-4 font-mono group-hover:scale-105 transition duration-300">Rs.<%= String.format("%,.0f", totalRevenue) %></p>
                </div>
                <span class="text-3xl bg-amber-500/10 p-2.5 rounded-2xl text-amber-400 border border-amber-500/20 group-hover:rotate-6 transition duration-300">💎</span>
            </div>
            <a href="orders" class="mt-6 text-amber-400 hover:text-amber-300 text-xs font-semibold flex items-center gap-1.5 group/link">
                Financial Audit History
                <span class="group-hover/link:translate-x-1.5 transition duration-300">→</span>
            </a>
        </div>

        <!-- USERS -->
        <div class="glass p-6 rounded-2xl border border-gray-800/80 hover:border-purple-500/50 hover:neon-border-purple transition duration-500 flex flex-col justify-between group">
            <div class="flex justify-between items-start">
                <div>
                    <h3 class="text-gray-400 font-medium tracking-wide uppercase text-[10px]">Registered Members</h3>
                    <p class="text-4xl font-extrabold text-purple-400 mt-3 font-mono group-hover:scale-105 transition duration-300"><%= totalUsers %></p>
                </div>
                <span class="text-3xl bg-purple-500/10 p-2.5 rounded-2xl text-purple-400 border border-purple-500/20 group-hover:rotate-6 transition duration-300">👤</span>
            </div>
            <a href="users" class="mt-6 text-purple-400 hover:text-purple-300 text-xs font-semibold flex items-center gap-1.5 group/link">
                Manage Accounts
                <span class="group-hover/link:translate-x-1.5 transition duration-300">→</span>
            </a>
        </div>

    </div>

    <!-- GRAPHICAL CHARTS SECTION -->
    <div class="grid grid-cols-1 md:grid-cols-2 gap-8">
        <!-- Monthly Sales Line Chart -->
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-2xl relative overflow-hidden flex flex-col gap-4">
            <h3 class="text-base font-bold text-white tracking-wide flex items-center gap-2">
                <span>📈</span> Monthly Sales Revenue Trend
            </h3>
            <div class="h-60 relative">
                <canvas id="salesChart"></canvas>
            </div>
        </div>
        
        <!-- Category product count Pie Chart -->
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-2xl relative overflow-hidden flex flex-col gap-4">
            <h3 class="text-base font-bold text-white tracking-wide flex items-center gap-2">
                <span>📊</span> Catalog Category Distribution
            </h3>
            <div class="h-60 relative">
                <canvas id="categoryChart"></canvas>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script>
        document.addEventListener("DOMContentLoaded", function() {
            // 1. Sales Trend Chart
            const salesCtx = document.getElementById('salesChart').getContext('2d');
            new Chart(salesCtx, {
                type: 'line',
                data: {
                    labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'],
                    datasets: [{
                        label: 'Revenue (Rs.)',
                        data: [150000, 320000, 280000, 640000, 520000, 890000, <%= totalRevenue %>],
                        borderColor: 'rgb(59, 130, 246)',
                        backgroundColor: 'rgba(59, 130, 246, 0.1)',
                        fill: true,
                        tension: 0.4,
                        borderWidth: 3
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            labels: { color: '#9ca3af', font: { family: 'Outfit' } }
                        }
                    },
                    scales: {
                        x: { grid: { color: 'rgba(255,255,255,0.03)' }, ticks: { color: '#9ca3af' } },
                        y: { grid: { color: 'rgba(255,255,255,0.03)' }, ticks: { color: '#9ca3af' } }
                    }
                }
            });

            // 2. Category Pie Chart
            const catCtx = document.getElementById('categoryChart').getContext('2d');
            new Chart(catCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Laptops', 'Desktops', 'Peripherals', 'Furniture', 'Audio'],
                    datasets: [{
                        data: [5, 5, 5, 5, 5],
                        backgroundColor: [
                            '#3b82f6',
                            '#10b981',
                            '#f59e0b',
                            '#a855f7',
                            '#ec4899'
                        ],
                        borderWidth: 0
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'right',
                            labels: { color: '#9ca3af', font: { family: 'Outfit', size: 10 } }
                        }
                    }
                }
            });
        });
    </script>

    <!-- QUICK ACTIONS -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
        <a href="products?action=new" class="glass border border-gray-800/80 hover:border-blue-500/30 hover:bg-blue-600/10 p-5 rounded-2xl text-center font-bold tracking-wide text-blue-400 transition duration-300 flex items-center justify-center gap-3">
            ➕ Add New Product
        </a>
        <a href="orders" class="glass border border-gray-800/80 hover:border-green-500/30 hover:bg-green-600/10 p-5 rounded-2xl text-center font-bold tracking-wide text-green-400 transition duration-300 flex items-center justify-center gap-3">
            📋 Full Orders Audit
        </a>
        <a href="users" class="glass border border-gray-800/80 hover:border-purple-500/30 hover:bg-purple-600/10 p-5 rounded-2xl text-center font-bold tracking-wide text-purple-400 transition duration-300 flex items-center justify-center gap-3">
            🛡️ Accounts Controller
        </a>
    </div>

    <!-- PERFORMANCE METRICS SECTION -->
    <div class="glass border border-gray-800 rounded-3xl p-8 shadow-2xl relative overflow-hidden">
        <div class="absolute w-72 h-72 bg-blue-500/5 rounded-full blur-3xl -top-24 -left-24"></div>
        <div class="absolute w-72 h-72 bg-purple-500/5 rounded-full blur-3xl -bottom-24 -right-24"></div>
        
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-gray-800/80 pb-6 mb-6 relative z-10">
            <div>
                <h3 class="text-2xl font-bold text-white flex items-center gap-3">
                    ⏱️ EJB Performance Metrics Registry
                </h3>
                <p class="text-gray-400 text-sm mt-1">Real-time invocation execution metrics captured via PerformanceMonitorInterceptor AOP.</p>
            </div>
            <div class="flex gap-2">
                <span class="bg-blue-500/10 text-blue-400 text-xs font-mono font-semibold px-3 py-1.5 rounded-lg border border-blue-500/20">
                    AOP INTERCEPTORS ACTIVE
                </span>
            </div>
        </div>

        <div class="overflow-x-auto relative z-10">
            <table class="w-full text-left border-collapse">
                <thead>
                    <tr class="border-b border-gray-850 text-gray-400 font-semibold text-xs tracking-wider uppercase">
                        <th class="py-4 px-6">Component Method Signature</th>
                        <th class="py-4 px-6 text-center">Invocations Count</th>
                        <th class="py-4 px-6 text-right">Average Duration (ms)</th>
                        <th class="py-4 px-6 text-right">Cumulative Execution (ms)</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        if (registry != null && !registry.getMetrics().isEmpty()) {
                            for (Map.Entry<String, PerformanceMetricsRegistry.Metric> entry : registry.getMetrics().entrySet()) {
                                String method = entry.getKey();
                                PerformanceMetricsRegistry.Metric metric = entry.getValue();
                    %>
                    <tr class="border-b border-gray-850 hover:bg-gray-800/20 text-sm transition duration-150">
                        <td class="py-4 px-6 font-mono text-xs text-blue-400 font-semibold"><%= method %></td>
                        <td class="py-4 px-6 text-center text-white font-bold font-mono"><%= metric.getCount() %></td>
                        <td class="py-4 px-6 text-right text-emerald-400 font-bold font-mono"><%= String.format("%.2f", metric.getAverageTime()) %> ms</td>
                        <td class="py-4 px-6 text-right text-gray-300 font-mono"><%= metric.getTotalTime() %> ms</td>
                    </tr>
                    <%
                            }
                        } else {
                    %>
                    <tr>
                        <td colspan="4" class="py-12 text-center text-gray-500 text-sm">
                            <span class="text-3xl block mb-3">⚡</span>
                            No EJB performance measurements have been recorded yet. Click around the customer store or update the product catalog to trigger metrics!
                        </td>
                    </tr>
                    <%
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>

</div>

<!-- FOOTER -->
<footer class="mt-auto border-t border-gray-900 bg-gray-950/80 py-6 text-center text-xs text-gray-500">
    <div class="max-w-7xl mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online Command Center. All Enterprise Rights Reserved.</p>
        <div class="flex items-center gap-2 bg-gray-900 border border-gray-800 px-4 py-2 rounded-xl">
            <span class="w-2 h-2 rounded-full bg-green-500 animate-pulse"></span>
            <span class="text-gray-400 font-semibold">Dashboard Build Refresh Execution:</span>
            <span class="text-blue-400 font-bold font-mono">${serverExecutionTime} ms</span>
        </div>
    </div>
</footer>

</body>
</html>