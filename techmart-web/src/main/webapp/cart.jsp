<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.User" %>
<%@ page import="lk.techmart.entity.Cart" %>
<%@ page import="lk.techmart.entity.Product" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    List<Cart> userCart = (List<Cart>) request.getAttribute("userCart");
    List<Product> allProducts = (List<Product>) request.getAttribute("allProducts");
    double grandTotal = 0.0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart - Shopping Cart</title>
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
        .cart-card {
            background: rgba(17, 24, 39, 0.5);
            border: 1px solid rgba(255, 255, 255, 0.04);
            transition: all 0.3s ease;
        }
        .cart-card:hover {
            border-color: rgba(59, 130, 246, 0.25);
            box-shadow: 0 8px 24px rgba(59, 130, 246, 0.05);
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
        <a href="home" class="text-gray-400 hover:text-white text-sm font-semibold transition flex items-center gap-1.5">
            ← Continue Shopping
        </a>
        <div class="h-6 w-px bg-gray-800"></div>
        <span class="text-sm text-gray-300">Welcome, <span class="text-blue-400 font-semibold"><%= currentUser.getName() %></span></span>
    </div>
</nav>

<!-- MAIN CONTAINER -->
<main class="flex-grow max-w-5xl w-full mx-auto px-6 py-12 flex flex-col gap-8">
    
    <div>
        <h2 class="text-3xl font-extrabold tracking-tight bg-gradient-to-r from-white to-gray-400 bg-clip-text text-transparent">
            Your Shopping Basket
        </h2>
        <p class="text-gray-400 text-sm mt-1">Review items, adjust quantities, and finalize order transaction.</p>
    </div>

    <!-- WORKSPACE SPLIT -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">

        <!-- ITEMS LIST -->
        <div class="lg:col-span-8 space-y-4">
            <%
                if (userCart != null && !userCart.isEmpty() && allProducts != null) {
                    for (Cart cartItem : userCart) {
                        Product currentProduct = null;

                        for (Product p : allProducts) {
                            if (p.getId() == cartItem.getProductId()) {
                                currentProduct = p;
                                break;
                            }
                        }

                        if (currentProduct != null) {
                            double itemTotal = currentProduct.getPrice() * cartItem.getQuantity();
                            grandTotal += itemTotal;
            %>
            <div class="cart-card rounded-2xl p-5 flex flex-col sm:flex-row items-center justify-between gap-4 border border-gray-800">
                <div class="flex items-center gap-4 w-full sm:w-auto">
                    <img src="<%= currentProduct.getImageUrl() != null && !currentProduct.getImageUrl().trim().isEmpty() ? currentProduct.getImageUrl() : "https://via.placeholder.com/80" %>" 
                         alt="<%= currentProduct.getTitle() %>" 
                         class="w-20 h-20 object-cover rounded-xl border border-gray-800">

                    <div class="flex flex-col">
                        <span class="bg-blue-500/10 text-blue-400 text-[9px] font-bold tracking-wider uppercase px-2 py-0.5 rounded w-max mb-1 border border-blue-500/10">
                            <%= currentProduct.getCategory() %>
                        </span>
                        <h3 class="text-lg font-bold text-white leading-snug"><%= currentProduct.getTitle() %></h3>
                        <span class="text-xs text-gray-500 mt-0.5 font-mono">Price: Rs.<%= String.format("%.2f", currentProduct.getPrice()) %></span>
                    </div>
                </div>

                <div class="flex items-center justify-between sm:justify-end gap-8 w-full sm:w-auto border-t sm:border-t-0 border-gray-800 pt-3 sm:pt-0">
                    <div class="flex flex-col text-center">
                        <span class="text-[9px] uppercase text-gray-500 font-bold tracking-wider mb-1">Quantity</span>
                        <span class="bg-gray-950 border border-gray-800 px-3.5 py-1.5 rounded-lg text-xs font-bold font-mono"><%= cartItem.getQuantity() %></span>
                    </div>

                    <div class="flex flex-col text-right min-w-[100px]">
                        <span class="text-[9px] uppercase text-gray-500 font-bold tracking-wider mb-1">Subtotal</span>
                        <span class="text-white font-extrabold font-mono">Rs.<%= String.format("%.2f", itemTotal) %></span>
                    </div>

                    <form action="cart" method="POST">
                        <input type="hidden" name="action" value="remove">
                        <input type="hidden" name="cartId" value="<%= cartItem.getId() %>">
                        <button type="submit" class="text-red-500 hover:text-red-400 text-sm p-3 bg-red-500/10 hover:bg-red-500/20 border border-red-500/10 rounded-xl transition duration-300">
                            🗑️
                        </button>
                    </form>
                </div>
            </div>
            <%
                        }
                    }
                } else {
            %>
            <div class="glass border border-gray-800/80 rounded-3xl p-16 text-center text-gray-500 shadow-lg">
                <span class="text-5xl block mb-3">🛒</span>
                Your shopping cart is empty.<br>
                <a href="home" class="text-blue-450 hover:underline font-bold mt-2 inline-block">Go shop premium tech!</a>
            </div>
            <%
                }
            %>
        </div>

        <!-- SUMMARY CARD -->
        <div class="glass border border-gray-800/80 rounded-3xl p-6 shadow-2xl lg:col-span-4 h-fit flex flex-col gap-6">
            <h3 class="text-xl font-bold border-b border-gray-850 pb-4 text-white">Order Summary</h3>

            <div class="flex flex-col gap-3 text-sm">
                <div class="flex justify-between text-gray-400">
                    <span>Basket Subtotal</span>
                    <span class="font-mono">Rs.<%= String.format("%.2f", grandTotal) %></span>
                </div>
                <div class="flex justify-between text-gray-400">
                    <span>Shipping Charges</span>
                    <span class="text-emerald-400 font-bold font-mono">FREE</span>
                </div>
                <div class="h-px bg-gray-850 my-2"></div>
                <div class="flex justify-between text-base font-extrabold text-white">
                    <span>Total Amount</span>
                    <span class="text-blue-400 font-mono text-lg">Rs.<%= String.format("%.2f", grandTotal) %></span>
                </div>
            </div>

            <% if (grandTotal > 0) { %>
            <form action="checkout" method="POST">
                <input type="hidden" name="totalAmount" value="<%= grandTotal %>">
                <button type="submit" class="w-full bg-gradient-to-r from-blue-600 to-indigo-750 hover:from-blue-500 hover:to-indigo-650 text-white font-bold py-3.5 rounded-xl shadow-lg hover:shadow-blue-500/15 transition duration-300 transform active:scale-98">
                    Proceed to Checkout
                </button>
            </form>
            <% } else { %>
            <button disabled class="w-full bg-gray-900 border border-gray-800 text-gray-600 font-bold py-3.5 rounded-xl cursor-not-allowed text-xs">
                BASKET IS EMPTY
            </button>
            <% } %>
        </div>

    </div>
</main>

<!-- FOOTER -->
<footer class="mt-auto border-t border-gray-900 bg-gray-950/80 py-6 text-center text-xs text-gray-500">
    <div class="max-w-5xl mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online Modernization Project. All Enterprise Rights Reserved.</p>
        <span class="text-gray-405 font-mono">Execution time: ${serverExecutionTime} ms</span>
    </div>
</footer>

</body>
</html>