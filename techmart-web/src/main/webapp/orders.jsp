<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.User" %>
<%@ page import="lk.techmart.entity.Order" %>
<%@ page import="lk.techmart.entity.OrderItem" %>
<%@ page import="lk.techmart.entity.Product" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");

    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (request.getAttribute("orders") == null) {
        response.sendRedirect("orders");
        return;
    }

    List<Order> orders = (List<Order>) request.getAttribute("orders");
    List<Product> products = (List<Product>) request.getAttribute("products");

    List<OrderItem> selectedItems = (List<OrderItem>) request.getAttribute("orderItems");
    Integer selectedOrderId = (Integer) request.getAttribute("selectedOrderId");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart - My Purchase History</title>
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
        .neon-glow-blue {
            box-shadow: 0 0 20px rgba(59, 130, 246, 0.1);
        }
        .neon-glow-green {
            box-shadow: 0 0 20px rgba(34, 197, 94, 0.1);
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
        <a href="wishlist" class="text-gray-400 hover:text-white text-sm font-semibold transition flex items-center gap-1.5">
            ⭐ <span class="hover:underline">Wishlist</span>
        </a>
        <a href="profile" class="text-gray-400 hover:text-white text-sm font-semibold transition flex items-center gap-1.5">
            👤 <span class="hover:underline">Profile</span>
        </a>
        <div class="h-6 w-px bg-gray-800"></div>
        <span class="text-gray-300">Welcome, <span class="text-blue-400 font-semibold"><%= currentUser.getName() %></span></span>
    </div>
</nav>

<!-- MAIN CONTAINER -->
<div class="flex-grow max-w-5xl w-full mx-auto p-8 flex flex-col gap-8">

    <div>
        <h2 class="text-3xl font-extrabold tracking-tight bg-gradient-to-r from-white to-gray-400 bg-clip-text text-transparent">
            My Purchase History
        </h2>
        <p class="text-gray-400 text-sm mt-1">Review your invoices, track shipping states, and check transaction dates.</p>
    </div>

    <!-- NOTIFICATION ON SUCCESS -->
    <% if ("placed".equals(request.getParameter("orderStatus"))) { %>
    <div class="p-4 rounded-xl border bg-emerald-500/10 border-emerald-500/30 text-emerald-400 text-sm font-semibold animate-pulse">
        🎉 Order placed successfully! Check your email for the invoice details.
    </div>
    <% } %>

    <!-- GRID FOR ORDERS AND DETAILS -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">

        <!-- ORDERS LIST -->
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-xl <%= selectedOrderId != null ? "lg:col-span-7" : "lg:col-span-12" %> transition-all duration-300">
            <h3 class="text-lg font-bold text-white mb-6">Recent Transactions</h3>

            <div class="space-y-4">
                <% if (orders != null && !orders.isEmpty()) {
                    for (Order o : orders) {
                        String st = o.getStatus();
                        String badgeStyle = "bg-yellow-500/10 border-yellow-500/20 text-yellow-400";
                        if ("SHIPPED".equals(st)) badgeStyle = "bg-blue-500/10 border-blue-500/20 text-blue-400";
                        else if ("COMPLETED".equals(st)) badgeStyle = "bg-green-500/10 border-green-500/20 text-green-400";
                %>
                <div class="bg-gray-900/50 border border-gray-800 rounded-2xl p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4 hover:border-gray-700/80 transition duration-300 <%= selectedOrderId != null && selectedOrderId == o.getId() ? "border-blue-500/50 neon-glow-blue" : "" %>">
                    <div class="flex flex-col gap-1.5">
                        <div class="flex items-center gap-3">
                            <span class="font-mono font-bold text-xs text-blue-400">#TM-<%= o.getId() %></span>
                            <span class="px-2 py-0.5 rounded text-[10px] font-bold border <%= badgeStyle %>">
                                <%= st %>
                            </span>
                        </div>
                        <span class="text-xs text-gray-500"><%= o.getOrderDate() %></span>
                        <span class="text-base font-extrabold text-white font-mono mt-1">Rs.<%= String.format("%.2f", o.getTotalAmount()) %></span>
                    </div>

                    <a href="orders?action=details&id=<%= o.getId() %>" class="bg-gray-900 border border-gray-800 text-gray-300 hover:text-white font-bold text-xs px-4 py-2.5 rounded-xl transition text-center shadow-md">
                        View Items Summary
                    </a>
                </div>
                <% }
                } else { %>
                <div class="py-12 text-center text-gray-500">
                    <span class="text-4xl block mb-2">🛒</span>
                    You haven't placed any orders yet. Go shop some amazing items!
                </div>
                <% } %>
            </div>
        </div>

        <!-- DETAILS SIDE PANEL -->
        <% if (selectedOrderId != null && selectedItems != null) { %>
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-2xl lg:col-span-5 neon-glow-green">
            <div class="flex justify-between items-center border-b border-gray-800/80 pb-4 mb-6">
                <h3 class="text-lg font-bold bg-gradient-to-r from-green-400 to-emerald-400 bg-clip-text text-transparent">
                    Invoice Details: #TM-<%= selectedOrderId %>
                </h3>
                <a href="orders" class="text-gray-400 hover:text-white text-sm font-semibold">✕ Close</a>
            </div>

            <div class="flex flex-col gap-4">
                <%
                    double detailsSum = 0;
                    for (OrderItem item : selectedItems) {
                        String pTitle = "Unknown Product";
                        String pImg = "https://via.placeholder.com/50";
                        if (products != null) {
                            for (Product p : products) {
                                if (p.getId() == item.getProductId()) {
                                    pTitle = p.getTitle();
                                    pImg = p.getImageUrl();
                                    break;
                                }
                            }
                        }
                        double subTotal = item.getPrice() * item.getQuantity();
                        detailsSum += subTotal;
                %>
                <div class="flex items-center justify-between border-b border-gray-850 pb-3">
                    <div class="flex items-center gap-3">
                        <img src="<%= pImg != null && !pImg.trim().isEmpty() ? pImg : "https://via.placeholder.com/50" %>" 
                             alt="<%= pTitle %>" 
                             class="w-10 h-10 object-cover rounded-md border border-gray-800">
                        <div class="flex flex-col">
                            <span class="font-bold text-white text-sm max-w-[155px] truncate"><%= pTitle %></span>
                            <span class="text-xs text-gray-400">Qty: <%= item.getQuantity() %> @ Rs.<%= String.format("%.2f", item.getPrice()) %></span>
                        </div>
                    </div>
                    <span class="font-bold font-mono text-sm text-gray-200">
                        Rs.<%= String.format("%.2f", subTotal) %>
                    </span>
                </div>
                <% } %>

                <div class="flex justify-between items-center mt-4 pt-3 border-t border-gray-800/80">
                    <span class="text-xs font-semibold text-gray-400">Grand Total</span>
                    <span class="text-lg font-extrabold text-emerald-400 font-mono">
                        Rs.<%= String.format("%.2f", detailsSum) %>
                    </span>
                </div>
            </div>
        </div>
        <% } %>

    </div>

</div>

<!-- FOOTER -->
<footer class="mt-auto border-t border-gray-900 bg-gray-950/80 py-6 text-center text-xs text-gray-500">
    <div class="max-w-5xl mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online Modernization Project. All Enterprise Rights Reserved.</p>
        <span class="text-gray-400 font-mono">Render: ${serverExecutionTime} ms</span>
    </div>
</footer>

</body>
</html>
