<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.User" %>
<%@ page import="lk.techmart.entity.Product" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");

    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Product> wishlistItems = (List<Product>) request.getAttribute("wishlistItems");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart - My Wishlist</title>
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
        .wishlist-card {
            background: rgba(17, 24, 39, 0.5);
            border: 1px solid rgba(255, 255, 255, 0.04);
            transition: all 0.3s ease;
        }
        .wishlist-card:hover {
            border-color: rgba(59, 130, 246, 0.2);
            box-shadow: 0 8px 30px rgba(59, 130, 246, 0.08);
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
<main class="flex-grow w-full max-w-[100%] px-8 md:px-12 py-12 flex flex-col gap-8">

    <div>
        <h2 class="text-3xl font-extrabold tracking-tight bg-gradient-to-r from-white to-gray-400 bg-clip-text text-transparent">
            My Hardware Wishlist
        </h2>
        <p class="text-gray-400 text-sm mt-1">Keep track of premium products you want to purchase later. Add them to your basket instantly.</p>
    </div>

    <!-- NOTIFICATION -->
    <%
        String status = request.getParameter("wishlistStatus");
        if ("removed".equals(status)) {
    %>
    <div class="p-4 rounded-xl border bg-amber-500/10 border-amber-500/30 text-amber-400 text-sm font-semibold">
        🗑️ Product removed from your wishlist.
    </div>
    <% } %>

    <!-- WISHLIST ITEMS -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <%
            if (wishlistItems != null && !wishlistItems.isEmpty()) {
                for (Product product : wishlistItems) {
                    String imgUrl = product.getImageUrl();
                    if (imgUrl == null || imgUrl.trim().isEmpty()) {
                        imgUrl = "https://images.unsplash.com/photo-1531297484001-80022131f5a1?w=500";
                    }
        %>
        <div class="wishlist-card rounded-3xl p-5 flex flex-col justify-between shadow-lg relative group">
            <div>
                <!-- Image Wrapper -->
                <div class="w-full h-44 bg-gray-950 rounded-2xl overflow-hidden mb-4 border border-gray-800/80">
                    <img src="<%= imgUrl %>" alt="<%= product.getTitle() %>" class="w-full h-full object-cover">
                </div>

                <div class="flex items-center justify-between mb-2">
                    <span class="bg-blue-500/10 text-blue-400 text-[9px] font-bold tracking-wider uppercase px-2 py-0.5 rounded border border-blue-500/15">
                        <%= product.getCategory() %>
                    </span>
                    <span class="text-[9px] text-gray-500 font-bold font-mono">
                        #TM-<%= product.getId() %>
                    </span>
                </div>

                <h3 class="text-lg font-bold text-white mb-2 truncate"><%= product.getTitle() %></h3>
                <p class="text-gray-400 text-xs line-clamp-2 mb-4"><%= product.getDescription() %></p>
            </div>

            <div>
                <div class="flex justify-between items-center mb-4 border-t border-gray-900 pt-3">
                    <div class="flex flex-col">
                        <span class="text-[9px] uppercase text-gray-500 font-bold tracking-wider">Price</span>
                        <span class="text-base font-extrabold text-blue-400 font-mono">Rs.<%= String.format("%.2f", product.getPrice()) %></span>
                    </div>
                    <div class="flex flex-col text-right">
                        <span class="text-[9px] uppercase text-gray-500 font-bold tracking-wider">Stock</span>
                        <span class="text-xs font-bold font-mono <%= product.getStockQuantity() <= 5 ? "text-red-400" : "text-emerald-400" %>">
                            <%= product.getStockQuantity() %> Units
                        </span>
                    </div>
                </div>

                <div class="flex flex-col gap-2">
                    <!-- ADD TO CART -->
                    <% if (product.getStockQuantity() > 0) { %>
                    <form action="cart" method="POST" class="flex gap-2">
                        <input type="hidden" name="productId" value="<%= product.getId() %>">
                        <input type="hidden" name="action" value="add">
                        <input type="number" name="quantity" value="1" min="1" max="<%= product.getStockQuantity() %>"
                               class="w-14 bg-gray-900 border border-gray-800 rounded-lg px-2 py-1.5 text-xs text-center text-white focus:outline-none focus:border-blue-500 font-mono">
                        <button type="submit" class="flex-grow bg-blue-600 hover:bg-blue-500 text-white text-xs font-bold py-2 rounded-xl transition duration-300 transform active:scale-95">
                            Add to Cart
                        </button>
                    </form>
                    <% } else { %>
                    <button disabled class="w-full bg-gray-900 border border-gray-800 text-gray-600 text-xs font-bold py-2 rounded-xl cursor-not-allowed">
                        Out of Stock
                    </button>
                    <% } %>

                    <!-- REMOVE FROM WISHLIST -->
                    <form action="wishlist" method="POST" class="w-full">
                        <input type="hidden" name="productId" value="<%= product.getId() %>">
                        <input type="hidden" name="action" value="remove">
                        <button type="submit" class="w-full bg-gray-900/60 hover:bg-rose-950/20 border border-gray-850 hover:border-rose-900/50 text-gray-400 hover:text-rose-450 text-xs font-bold py-2 rounded-xl transition duration-300">
                            Remove Wish
                        </button>
                    </form>
                </div>
            </div>
        </div>
        <%
                }
            } else {
        %>
        <div class="col-span-4 text-center py-24 text-gray-500 glass rounded-3xl border border-gray-800/80">
            <span class="text-5xl block mb-3">⭐</span>
            Your wishlist is empty. Add items from the shop catalog.
        </div>
        <%
            }
        %>
    </div>

</main>

<!-- FOOTER -->
<footer class="mt-auto border-t border-gray-900 bg-gray-950/80 py-6 text-center text-xs text-gray-550">
    <div class="max-w-6xl mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online. All Enterprise Rights Reserved.</p>
        <span class="text-gray-450 font-mono">Process: ${serverExecutionTime} ms</span>
    </div>
</footer>

</body>
</html>
