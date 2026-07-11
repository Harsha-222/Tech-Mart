<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.User" %>
<%@ page import="lk.techmart.entity.Order" %>
<%@ page import="lk.techmart.entity.OrderItem" %>
<%@ page import="lk.techmart.entity.Product" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");

    if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
        response.sendRedirect("../login.jsp");
        return;
    }

    if (request.getAttribute("orders") == null) {
        response.sendRedirect("orders");
        return;
    }

    List<Order> orders = (List<Order>) request.getAttribute("orders");
    List<User> users = (List<User>) request.getAttribute("users");
    List<Product> products = (List<Product>) request.getAttribute("products");

    List<OrderItem> selectedItems = (List<OrderItem>) request.getAttribute("orderItems");
    Integer selectedOrderId = (Integer) request.getAttribute("selectedOrderId");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart Admin - Order Audit</title>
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
        .neon-glow-green {
            box-shadow: 0 0 20px rgba(34, 197, 94, 0.1);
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
            Processed Customer Orders
        </h2>
        <p class="text-gray-400 text-sm mt-1">Audit customer invoices, oversee checkout logs, and manage shipping transitions.</p>
    </div>

    <!-- NOTIFICATION -->
    <%
        String status = request.getParameter("status");
        if (status != null) {
            String msg = "";
            if ("updated".equals(status)) msg = "Order state transitioned successfully!";
            else if ("error".equals(status)) msg = "Could not transition order state.";
    %>
    <div class="p-4 rounded-xl border bg-emerald-500/10 border-emerald-500/30 text-emerald-400 text-sm font-semibold">
        <%= msg %>
    </div>
    <% } %>

    <!-- GRID FOR ORDERS AND DETAILS -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">

        <!-- ORDERS LIST -->
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-xl <%= selectedOrderId != null ? "lg:col-span-7" : "lg:col-span-12" %> transition-all duration-300">
            <h3 class="text-xl font-bold text-white mb-6">Customer Transactions Audit Log</h3>

            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                    <thead>
                        <tr class="border-b border-gray-850 text-gray-400 font-semibold text-xs tracking-wider uppercase">
                            <th class="py-3 px-4">Order ID</th>
                            <th class="py-3 px-4">Date</th>
                            <th class="py-3 px-4">Customer</th>
                            <th class="py-3 px-4 text-right">Grand Total</th>
                            <th class="py-3 px-4 text-center">Status</th>
                            <th class="py-3 px-4 text-center">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (orders != null && !orders.isEmpty()) {
                            for (Order o : orders) {
                                String userEmail = "Unknown User";
                                if (users != null) {
                                    for (User u : users) {
                                        if (u.getId() == o.getUserId()) {
                                            userEmail = u.getEmail();
                                            break;
                                        }
                                    }
                                }
                        %>
                        <tr class="border-b border-gray-850 hover:bg-gray-850/20 text-sm transition duration-150 <%= selectedOrderId != null && selectedOrderId == o.getId() ? "bg-blue-500/5 border-l-2 border-l-blue-500" : "" %>">
                            <td class="py-4 px-4 font-mono font-bold text-xs text-blue-400">
                                #TM-<%= o.getId() %>
                            </td>
                            <td class="py-4 px-4 text-gray-400 text-xs">
                                <%= o.getOrderDate() %>
                            </td>
                            <td class="py-4 px-4 font-semibold text-white truncate max-w-[150px]">
                                <%= userEmail %>
                            </td>
                            <td class="py-4 px-4 text-right font-extrabold text-white font-mono">
                                Rs.<%= String.format("%.2f", o.getTotalAmount()) %>
                            </td>
                            <td class="py-4 px-4 text-center">
                                <%
                                    String st = o.getStatus();
                                    String badgeStyle = "bg-yellow-500/10 border-yellow-500/20 text-yellow-400";
                                    if ("SHIPPED".equals(st)) badgeStyle = "bg-blue-500/10 border-blue-500/20 text-blue-400";
                                    else if ("COMPLETED".equals(st)) badgeStyle = "bg-green-500/10 border-green-500/20 text-green-400";
                                %>
                                <span class="px-2.5 py-1 rounded text-xs font-bold <%= badgeStyle %> border">
                                    <%= st %>
                                </span>
                            </td>
                            <td class="py-4 px-4 text-center">
                                <div class="flex items-center justify-center gap-2">
                                    <a href="orders?action=details&id=<%= o.getId() %>" class="text-xs font-semibold bg-gray-900 border border-gray-800 text-gray-300 hover:text-white px-3 py-1.5 rounded-lg transition">
                                        View Details
                                    </a>

                                    <form action="orders" method="POST" style="display:inline;">
                                        <input type="hidden" name="action" value="updateStatus">
                                        <input type="hidden" name="id" value="<%= o.getId() %>">
                                        
                                        <select name="status" onchange="this.form.submit();" class="text-xs font-semibold bg-gray-900 border border-gray-800 text-gray-400 rounded-lg px-2 py-1.5 focus:outline-none focus:border-blue-500 transition cursor-pointer">
                                            <option value="">Transition Status</option>
                                            <option value="PENDING" <%= "PENDING".equals(st) ? "disabled" : "" %>>PENDING</option>
                                            <option value="SHIPPED" <%= "SHIPPED".equals(st) ? "disabled" : "" %>>SHIPPED</option>
                                            <option value="COMPLETED" <%= "COMPLETED".equals(st) ? "disabled" : "" %>>COMPLETED</option>
                                        </select>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <% }
                        } else { %>
                        <tr>
                            <td colspan="6" class="py-8 text-center text-gray-500">No customer transactions logged.</td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- DETAILS MODAL/PANEL -->
        <% if (selectedOrderId != null && selectedItems != null) { %>
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-2xl lg:col-span-5 neon-glow-green">
            <div class="flex justify-between items-center border-b border-gray-800/80 pb-4 mb-6">
                <h3 class="text-xl font-bold bg-gradient-to-r from-green-400 to-emerald-400 bg-clip-text text-transparent">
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
                            <span class="font-bold text-white text-sm max-w-[160px] truncate"><%= pTitle %></span>
                            <span class="text-xs text-gray-400">Qty: <%= item.getQuantity() %> @ Rs.<%= String.format("%.2f", item.getPrice()) %></span>
                        </div>
                    </div>
                    <span class="font-bold font-mono text-sm text-gray-200">
                        Rs.<%= String.format("%.2f", subTotal) %>
                    </span>
                </div>
                <% } %>

                <div class="flex justify-between items-center mt-4 pt-3 border-t border-gray-800/80">
                    <span class="text-sm font-semibold text-gray-400">Calculated Invoice Total</span>
                    <span class="text-xl font-extrabold text-emerald-400 font-mono">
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
    <div class="max-w-7xl mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online Command Center. All Enterprise Rights Reserved.</p>
        <span class="text-gray-400 font-mono">Execution Context: ${serverExecutionTime} ms</span>
    </div>
</footer>

</body>
</html>
