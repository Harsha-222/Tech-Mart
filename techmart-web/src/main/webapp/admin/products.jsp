<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.User" %>
<%@ page import="lk.techmart.entity.Product" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");

    if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
        response.sendRedirect("../login.jsp");
        return;
    }

    if (request.getAttribute("products") == null) {
        response.sendRedirect("products");
        return;
    }

    List<Product> productsList = (List<Product>) request.getAttribute("products");
    String formAction = (String) request.getAttribute("formAction"); // "add" or "update"
    Product editingProduct = (Product) request.getAttribute("product");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart Admin - Product Catalog</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;500;750&display=swap" rel="stylesheet">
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
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h2 class="text-3xl font-extrabold tracking-tight bg-gradient-to-r from-white to-gray-400 bg-clip-text text-transparent">
                Product Catalog Management
            </h2>
            <p class="text-gray-400 text-sm mt-1">Manage system stock, write-up specifications, and update pricing tiers.</p>
        </div>
        <div>
            <% if (formAction == null) { %>
            <a href="products?action=new" class="bg-blue-600 hover:bg-blue-500 text-white font-bold px-6 py-3 rounded-xl shadow-lg hover:shadow-blue-500/20 transition duration-300 transform hover:-translate-y-0.5 inline-flex items-center gap-2">
                <span>➕</span> Add New Product
            </a>
            <% } %>
        </div>
    </div>

    <!-- NOTIFICATIONS STATUS -->
    <%
        String status = request.getParameter("status");
        if (status != null) {
            String msg = "";
            String color = "blue";
            if ("added".equals(status)) { msg = "Product added successfully!"; color = "green"; }
            else if ("updated".equals(status)) { msg = "Product updated successfully!"; color = "green"; }
            else if ("deleted".equals(status)) { msg = "Product deleted successfully!"; color = "rose"; }
            else if ("error".equals(status)) { msg = "An error occurred. Check server logs."; color = "red"; }
    %>
    <div class="p-4 rounded-xl border <%= "green".equals(color) ? "bg-green-500/10 border-green-500/30 text-green-400" : "rose".equals(color) || "red".equals(color) ? "bg-rose-500/10 border-rose-500/30 text-rose-400" : "bg-blue-500/10 border-blue-500/30 text-blue-400" %> text-sm font-semibold">
        <%= msg %>
    </div>
    <% } %>

    <!-- WORKSPACE SPLIT (GRID FOR FORM AND TABLE) -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">

        <!-- PRODUCT LIST TABLE -->
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-xl <%= formAction != null ? "lg:col-span-7" : "lg:col-span-12" %> transition-all duration-350">
            <h3 class="text-xl font-bold text-white mb-6">Stock Inventory Catalog</h3>
            
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                    <thead>
                        <tr class="border-b border-gray-850 text-gray-400 font-semibold text-xs tracking-wider uppercase">
                            <th class="py-3 px-4">Info</th>
                            <th class="py-3 px-4">Category</th>
                            <th class="py-3 px-4 text-right">Price</th>
                            <th class="py-3 px-4 text-center">Stock</th>
                            <th class="py-3 px-4 text-center">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (productsList != null && !productsList.isEmpty()) {
                            for (Product p : productsList) { %>
                        <tr class="border-b border-gray-850 hover:bg-gray-850/20 text-sm transition duration-150">
                            <td class="py-4 px-4 flex items-center gap-3">
                                <img src="<%= p.getImageUrl() != null && !p.getImageUrl().trim().isEmpty() ? p.getImageUrl() : "https://via.placeholder.com/60" %>" 
                                     alt="<%= p.getTitle() %>" 
                                     class="w-12 h-12 object-cover rounded-lg border border-gray-800">
                                <div class="flex flex-col">
                                    <span class="font-bold text-white max-w-[180px] truncate block"><%= p.getTitle() %></span>
                                    <span class="text-xs text-gray-400 line-clamp-1 max-w-[180px]"><%= p.getDescription() %></span>
                                </div>
                            </td>
                            <td class="py-4 px-4">
                                <span class="bg-gray-900 border border-gray-800 text-gray-300 text-xs px-2.5 py-1 rounded-md">
                                    <%= p.getCategory() %>
                                </span>
                            </td>
                            <td class="py-4 px-4 text-right font-bold text-blue-400 font-mono">
                                Rs.<%= String.format("%.2f", p.getPrice()) %>
                            </td>
                            <td class="py-4 px-4 text-center">
                                <span class="px-2.5 py-1 rounded text-xs font-bold font-mono <%= p.getStockQuantity() <= 5 ? "bg-red-500/10 border border-red-500/30 text-red-400" : "bg-emerald-500/10 border border-emerald-500/30 text-emerald-400" %>">
                                    <%= p.getStockQuantity() %>
                                </span>
                            </td>
                            <td class="py-4 px-4 text-center">
                                <div class="flex justify-center gap-2">
                                    <a href="products?action=edit&id=<%= p.getId() %>" class="text-xs font-semibold bg-blue-500/10 hover:bg-blue-500/20 border border-blue-500/30 text-blue-400 px-3 py-1.5 rounded-lg transition">
                                        Edit
                                    </a>
                                    <form action="products" method="POST" onsubmit="return confirm('Are you sure you want to delete this product?');" style="display:inline;">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="<%= p.getId() %>">
                                        <button type="submit" class="text-xs font-semibold bg-red-500/10 hover:bg-red-500/20 border border-red-500/30 text-red-400 px-3 py-1.5 rounded-lg transition">
                                            Delete
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <% }
                        } else { %>
                        <tr>
                            <td colspan="5" class="py-8 text-center text-gray-500">No products inside the catalog database.</td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- PRODUCT EDITOR PANEL FORM -->
        <% if (formAction != null) { %>
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-2xl lg:col-span-5 neon-glow-blue">
            <div class="flex justify-between items-center border-b border-gray-800/80 pb-4 mb-6">
                <h3 class="text-xl font-bold bg-gradient-to-r from-blue-400 to-indigo-400 bg-clip-text text-transparent">
                    <%= "add".equals(formAction) ? "Add New Catalog Entry" : "Update Specifications" %>
                </h3>
                <a href="products" class="text-gray-400 hover:text-white text-sm font-semibold">✕ Close</a>
            </div>

            <form action="products" method="POST" class="flex flex-col gap-4">
                <input type="hidden" name="action" value="<%= formAction %>">
                <% if ("update".equals(formAction) && editingProduct != null) { %>
                <input type="hidden" name="id" value="<%= editingProduct.getId() %>">
                <% } %>

                <div>
                    <label class="text-xs uppercase text-gray-400 font-semibold tracking-wider block mb-1">Product Title</label>
                    <input type="text" name="title" required placeholder="e.g. ASUS ROG Flow X13" 
                           value="<%= editingProduct != null ? editingProduct.getTitle() : "" %>"
                           class="w-full bg-gray-900 border border-gray-800 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:border-blue-500/50 text-white transition">
                </div>

                <div>
                    <label class="text-xs uppercase text-gray-400 font-semibold tracking-wider block mb-1">Category</label>
                    <input type="text" name="category" required placeholder="e.g. Laptops" 
                           value="<%= editingProduct != null ? editingProduct.getCategory() : "" %>"
                           class="w-full bg-gray-900 border border-gray-800 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:border-blue-500/50 text-white transition">
                </div>

                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="text-xs uppercase text-gray-400 font-semibold tracking-wider block mb-1">Price (Rs.)</label>
                        <input type="number" step="0.01" name="price" required placeholder="0.00" 
                               value="<%= editingProduct != null ? editingProduct.getPrice() : "" %>"
                               class="w-full bg-gray-900 border border-gray-800 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:border-blue-500/50 text-white transition font-mono">
                    </div>
                    <div>
                        <label class="text-xs uppercase text-gray-400 font-semibold tracking-wider block mb-1">Stock Quantity</label>
                        <input type="number" name="stockQuantity" required placeholder="0" 
                               value="<%= editingProduct != null ? editingProduct.getStockQuantity() : "" %>"
                               class="w-full bg-gray-900 border border-gray-800 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:border-blue-500/50 text-white transition font-mono">
                    </div>
                </div>

                <div>
                    <label class="text-xs uppercase text-gray-400 font-semibold tracking-wider block mb-1">Product Image URL</label>
                    <input type="url" name="imageUrl" placeholder="https://images.unsplash.com/..." 
                           value="<%= editingProduct != null ? editingProduct.getImageUrl() : "" %>"
                           class="w-full bg-gray-900 border border-gray-800 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:border-blue-500/50 text-white transition font-mono text-xs">
                </div>

                <div>
                    <label class="text-xs uppercase text-gray-400 font-semibold tracking-wider block mb-1">Description</label>
                    <textarea name="description" required placeholder="Detailed specifications..." rows="4"
                              class="w-full bg-gray-900 border border-gray-800 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:border-blue-500/50 text-white transition"><%= editingProduct != null ? editingProduct.getDescription() : "" %></textarea>
                </div>

                <button type="submit" class="w-full mt-2 bg-gradient-to-r from-blue-600 to-indigo-700 hover:from-blue-500 hover:to-indigo-600 text-white font-bold py-3 rounded-xl transition duration-300 shadow-lg hover:shadow-blue-500/15">
                    <%= "add".equals(formAction) ? "Publish Product" : "Apply Modifications" %>
                </button>
            </form>
        </div>
        <% } %>

    </div>

</div>

<!-- FOOTER -->
<footer class="mt-auto border-t border-gray-900 bg-gray-950/80 py-6 text-center text-xs text-gray-500">
    <div class="max-w-7xl mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online Command Center. All Enterprise Rights Reserved.</p>
        <span class="text-gray-400 font-mono">Build Refresh: ${serverExecutionTime} ms</span>
    </div>
</footer>

</body>
</html>
