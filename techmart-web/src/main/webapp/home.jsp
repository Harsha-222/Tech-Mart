<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="lk.techmart.entity.Product" %>
<%@ page import="java.util.List" %>
<%@ page import="lk.techmart.entity.User" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    List<Product> productList = (List<Product>) request.getAttribute("products");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechMart - Premium Hardware Hub</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;500;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Outfit', sans-serif;
            background: radial-gradient(circle at 50% 50%, #0d1117 0%, #07090e 100%);
            overflow-x: hidden;
        }
        .font-mono {
            font-family: 'JetBrains Mono', monospace;
        }
        .glass {
            background: rgba(17, 24, 39, 0.65);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
        }
        .product-card {
            background: rgba(17, 24, 39, 0.55);
            border: 1px solid rgba(255, 255, 255, 0.04);
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .product-card:hover {
            transform: translateY(-6px);
            border-color: rgba(59, 130, 246, 0.35);
            box-shadow: 0 12px 30px rgba(59, 130, 246, 0.12);
        }
        .category-card {
            border: 1px solid rgba(255, 255, 255, 0.04);
            transition: all 0.3s ease;
        }
        .category-card:hover, .category-card.active {
            border-color: rgba(59, 130, 246, 0.4);
            background: rgba(59, 130, 246, 0.06);
            box-shadow: 0 4px 20px rgba(59, 130, 246, 0.1);
        }
        .glow-button {
            box-shadow: 0 4px 15px rgba(59, 130, 246, 0.2);
        }
        .glow-button:hover {
            box-shadow: 0 4px 25px rgba(59, 130, 246, 0.45);
        }
        /* Top Promo Bar Ticker */
        @keyframes marquee {
            0% { transform: translateX(100%); }
            100% { transform: translateX(-100%); }
        }
        .ticker-wrap {
            overflow: hidden;
            white-space: nowrap;
        }
        .ticker {
            display: inline-block;
            animation: marquee 25s linear infinite;
        }
    </style>
</head>
<body class="text-gray-100 min-h-screen flex flex-col">

<!-- 1. TOP PROMO BAR TICKER -->
<div class="bg-gradient-to-r from-blue-700 via-indigo-900 to-blue-700 py-2 border-b border-blue-800/40 ticker-wrap text-center text-xs font-bold tracking-widest uppercase text-blue-200">
    <div class="ticker">
        ⚡ Flat 30% Sale Going On Selected Tech Products. VIEW PRODUCTS NOW. &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; 🚀 Free Express Delivery on orders over Rs. 100,000.
    </div>
</div>

<!-- NAVBAR -->
<nav class="glass border-b border-gray-800/80 sticky top-0 z-50 px-8 py-4 flex justify-between items-center">
    <div class="flex items-center gap-3">
        <h1 class="text-2xl font-extrabold tracking-wider bg-gradient-to-r from-blue-400 via-purple-500 to-indigo-400 bg-clip-text text-transparent">
            TECH<span class="text-white">MART</span>
        </h1>
    </div>

    <div class="flex items-center space-x-6">
        <span class="text-sm text-gray-300">Welcome, <span class="text-blue-400 font-semibold"><%= (currentUser != null) ? currentUser.getName() : "Guest" %></span></span>
        
        <div class="h-6 w-px bg-gray-800"></div>

        <a href="orders" class="text-gray-400 hover:text-white text-sm font-semibold transition flex items-center gap-1.5">
            📦 <span class="hover:underline">My Orders</span>
        </a>

        <a href="wishlist" class="text-gray-400 hover:text-white text-sm font-semibold transition flex items-center gap-1.5">
            ⭐ <span class="hover:underline">Wishlist</span>
        </a>

        <a href="profile" class="text-gray-400 hover:text-white text-sm font-semibold transition flex items-center gap-1.5">
            👤 <span class="hover:underline">Profile</span>
        </a>

        <a href="cart-view" class="relative text-gray-350 hover:text-white transition flex items-center gap-1.5 bg-gray-900/60 border border-gray-800 px-3.5 py-1.5 rounded-xl">
            <span>🛒</span>
            <span class="text-xs font-semibold">Cart</span>
            <span class="bg-blue-500 text-[10px] w-5 h-5 rounded-full flex items-center justify-center text-white font-bold">${cartCount}</span>
        </a>

        <a href="logout" class="bg-gradient-to-r from-red-600 to-rose-700 hover:from-red-500 hover:to-rose-600 text-white text-xs font-bold px-4 py-2.5 rounded-xl transition duration-300 shadow-md">
            Log Out
        </a>
    </div>
</nav>

<!-- MAIN APP CONTENT -->
<main class="flex-grow w-full max-w-[100%] px-8 md:px-12 py-10 flex flex-col gap-12">

    <!-- 2. HERO FEATURED SHOWCASE BANNER -->
    <div class="glass border border-gray-800/80 rounded-3xl p-8 md:p-12 relative overflow-hidden flex flex-col md:flex-row items-center gap-10 shadow-2xl">
        <div class="absolute w-80 h-80 bg-blue-500/10 rounded-full blur-3xl -top-20 -right-20"></div>
        <div class="absolute w-64 h-64 bg-purple-500/5 rounded-full blur-3xl -bottom-10 -left-20"></div>
        
        <div class="flex-1 flex flex-col gap-4 relative z-10">
            <span class="text-xs font-extrabold uppercase tracking-widest text-blue-400 bg-blue-500/10 border border-blue-500/20 px-3 py-1.5 rounded-lg w-max">
                🔥 Hot Deal of the Month
            </span>
            <h2 class="text-4xl md:text-5xl font-extrabold tracking-tight text-white leading-tight">
                Stereo Headphone Max
            </h2>
            <div class="flex items-center gap-1.5 text-amber-400 text-sm">
                ⭐⭐⭐⭐⭐ <span class="text-gray-400 text-xs ml-2">(48 Customer Reviews)</span>
            </div>
            <p class="text-gray-400 text-sm leading-relaxed max-w-md mt-2">
                Experience high-fidelity wireless audio, hybrid active noise cancellation, and a battery life of up to 40 hours with dynamic spatial sound mapping.
            </p>
            <div class="flex items-center gap-6 mt-4">
                <div class="flex flex-col">
                    <span class="text-[10px] uppercase text-gray-500 font-bold tracking-wider">Sale Price</span>
                    <span class="text-2xl font-black text-white font-mono">Rs. 95,000.00</span>
                </div>
                <div class="flex flex-col">
                    <span class="text-[10px] uppercase text-gray-500 font-bold tracking-wider">Stock Status</span>
                    <span class="text-xs font-bold text-emerald-450 font-mono">STOCK AVAILABLE</span>
                </div>
            </div>
        </div>

        <div class="flex-1 w-full flex justify-center relative z-10">
            <img src="https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500" 
                 alt="Stereo Headphone Max" 
                 class="w-80 h-80 object-cover rounded-3xl border border-gray-800 shadow-2xl hover:scale-105 transition duration-500">
        </div>
    </div>

    <!-- 3. INTERACTIVE CATEGORIES SELECTION GRID -->
    <div>
        <h3 class="text-lg font-bold text-white mb-6 tracking-wide flex items-center gap-2">
            <span>📂</span> Browse Hardware by Category
        </h3>
        <div class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-6 gap-4">
            <div id="cat-all" class="category-card active glass rounded-2xl p-4 text-center cursor-pointer flex flex-col items-center justify-center gap-2" onclick="filterCategory('All', 'cat-all')">
                <span class="text-2xl">🌐</span>
                <span class="text-xs font-bold tracking-wider text-gray-300">All Tech</span>
            </div>
            <div id="cat-laptops" class="category-card glass rounded-2xl p-4 text-center cursor-pointer flex flex-col items-center justify-center gap-2" onclick="filterCategory('Laptops', 'cat-laptops')">
                <span class="text-2xl">💻</span>
                <span class="text-xs font-bold tracking-wider text-gray-300">Laptops</span>
            </div>
            <div id="cat-desktops" class="category-card glass rounded-2xl p-4 text-center cursor-pointer flex flex-col items-center justify-center gap-2" onclick="filterCategory('Desktops', 'cat-desktops')">
                <span class="text-2xl">🖥️</span>
                <span class="text-xs font-bold tracking-wider text-gray-300">Desktops</span>
            </div>
            <div id="cat-periph" class="category-card glass rounded-2xl p-4 text-center cursor-pointer flex flex-col items-center justify-center gap-2" onclick="filterCategory('Peripherals', 'cat-periph')">
                <span class="text-2xl">⌨️</span>
                <span class="text-xs font-bold tracking-wider text-gray-300">Peripherals</span>
            </div>
            <div id="cat-furniture" class="category-card glass rounded-2xl p-4 text-center cursor-pointer flex flex-col items-center justify-center gap-2" onclick="filterCategory('Furniture', 'cat-furniture')">
                <span class="text-2xl">🪑</span>
                <span class="text-xs font-bold tracking-wider text-gray-300">Furniture</span>
            </div>
            <div id="cat-audio" class="category-card glass rounded-2xl p-4 text-center cursor-pointer flex flex-col items-center justify-center gap-2" onclick="filterCategory('Audio', 'cat-audio')">
                <span class="text-2xl">🎧</span>
                <span class="text-xs font-bold tracking-wider text-gray-300">Audio Tech</span>
            </div>
        </div>
    </div>

    <!-- 4. FILTER CONTROLLER PANEL -->
    <div class="glass border border-gray-800/80 rounded-2xl p-6 flex flex-col md:flex-row gap-4 items-center justify-between shadow-lg">
        <!-- Search Field -->
        <div class="w-full md:w-1/3 relative">
            <span class="absolute left-3.5 top-3.5 text-gray-500 text-xs">🔍</span>
            <input type="text" id="searchInput" oninput="applyFilters()" placeholder="Search hardware, brands, specs..." 
                   class="w-full bg-gray-900 border border-gray-800 rounded-xl pl-10 pr-4 py-2.5 text-xs text-white focus:outline-none focus:border-blue-500/50 transition">
        </div>
        
        <!-- Price Filter -->
        <div class="w-full md:w-1/2 flex items-center justify-end gap-3">
            <span class="text-[10px] uppercase text-gray-500 font-bold tracking-wider">Price Range:</span>
            <input type="number" id="minPrice" oninput="applyFilters()" placeholder="Min Rs." 
                   class="w-28 bg-gray-900 border border-gray-800 rounded-xl px-3 py-2 text-xs text-white focus:outline-none focus:border-blue-500/50 transition font-mono">
            <span class="text-gray-700">—</span>
            <input type="number" id="maxPrice" oninput="applyFilters()" placeholder="Max Rs." 
                   class="w-28 bg-gray-900 border border-gray-800 rounded-xl px-3 py-2 text-xs text-white focus:outline-none focus:border-blue-500/50 transition font-mono">
            <button onclick="clearPriceFilters()" class="text-xs text-blue-400 hover:text-blue-300 font-bold ml-2">Clear</button>
        </div>
    </div>

    <!-- NOTIFICATION ON CHECKOUT -->
    <% if ("placed".equals(request.getParameter("orderStatus"))) { %>
    <div class="p-5 rounded-2xl border bg-emerald-500/10 border-emerald-500/30 text-emerald-450 text-sm font-bold shadow-xl animate-bounce">
        🎉 Order placed successfully! The asynchronous MDB Message-Driven Bean is executing fulfillment.
    </div>
    <% } %>

    <!-- 4. PRODUCT CATALOG GRID -->
    <div class="flex flex-col gap-6">
        <h3 class="text-lg font-bold text-white tracking-wide flex items-center gap-2">
            <span>📦</span> Premium Catalog Products
        </h3>
        
        <div class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6" id="product-grid">
            <%
                if (productList != null && !productList.isEmpty()) {
                    for (Product product : productList) {
            %>
            <div class="product-card product-item rounded-3xl p-5 flex flex-col justify-between shadow-lg relative group" 
                 data-category="<%= product.getCategory() %>">
                
                <div>
                    <%
                        String imgUrl = product.getImageUrl();
                        if (imgUrl == null || imgUrl.trim().isEmpty()) {
                            imgUrl = "https://images.unsplash.com/photo-1531297484001-80022131f5a1?w=500";
                        }
                    %>
                    <!-- IMAGE WRAPPER -->
                    <div class="w-full h-40 bg-gray-950 rounded-2xl overflow-hidden mb-4 border border-gray-800/80 relative cursor-pointer"
                         onclick="openProductModal('<%= product.getTitle().replace("'", "\\'") %>', '<%= product.getCategory() %>', '<%= imgUrl %>', 'Rs.<%= String.format("%.2f", product.getPrice()) %>', '<%= product.getStockQuantity() %>', '<%= product.getDescription().replace("'", "\\'").replace("\n", " ").replace("\r", " ") %>')">
                        <img src="<%= imgUrl %>" alt="<%= product.getTitle() %>"
                             class="w-full h-full object-cover group-hover:scale-105 transition duration-500">
                    </div>

                    <div class="flex items-center justify-between mb-3">
                        <span class="bg-blue-500/10 text-blue-400 text-[10px] font-bold tracking-wider uppercase px-2.5 py-1 rounded-md border border-blue-500/15">
                            <%= product.getCategory() %>
                        </span>
                        
                        <span class="text-[10px] text-gray-500 font-bold font-mono">
                            SKU: #TM-<%= product.getId() %>
                        </span>
                    </div>

                    <h3 class="text-xl font-bold text-white mb-2 truncate group-hover:text-blue-400 transition"><%= product.getTitle() %></h3>
                    
                    <!-- Rating Stars -->
                    <div class="flex items-center gap-1 text-amber-400 text-xs mb-3">
                        ⭐⭐⭐⭐⭐
                    </div>
                    
                    <p class="text-gray-400 text-xs line-clamp-2 mb-5 font-normal leading-relaxed"><%= product.getDescription() %></p>
                </div>

                <div>
                    <!-- PRICE & STOCK -->
                    <div class="flex justify-between items-center mb-4">
                        <div class="flex flex-col">
                            <span class="text-[10px] uppercase text-gray-500 font-bold tracking-wider">Price</span>
                            <span class="text-xl font-extrabold text-blue-450 font-mono">Rs.<%= String.format("%.2f", product.getPrice()) %></span>
                        </div>

                        <div class="flex flex-col text-right">
                            <span class="text-[10px] uppercase text-gray-500 font-bold tracking-wider">Availability</span>
                            <span class="text-xs font-bold font-mono <%= product.getStockQuantity() <= 5 ? "text-red-400" : "text-emerald-450" %>">
                                <%= product.getStockQuantity() %> Units
                            </span>
                        </div>
                    </div>

                    <!-- ADD TO CART -->
                    <% if (product.getStockQuantity() > 0) { %>
                    <form action="cart" method="POST" class="flex flex-col gap-3">
                        <input type="hidden" name="productId" value="<%= product.getId() %>">
                        <input type="hidden" name="action" value="add">
                        <div class="flex items-center gap-2">
                            <label class="text-[10px] uppercase text-gray-500 font-bold tracking-wider">Qty:</label>
                            <input type="number" name="quantity" value="1" min="1" max="<%= product.getStockQuantity() %>" 
                                   class="w-16 bg-gray-900 border border-gray-850 rounded-lg px-2 py-1.5 text-xs text-center text-white focus:outline-none focus:border-blue-500 font-mono">
                            <button type="submit" class="flex-grow bg-blue-600 hover:bg-blue-500 text-white text-xs font-extrabold py-2.5 rounded-xl transition duration-300 glow-button transform active:scale-95">
                                ADD TO BASKET
                            </button>
                        </div>
                    </form>
                    <% } else { %>
                    <button disabled class="w-full bg-gray-900 border border-gray-800 text-gray-600 text-xs font-bold py-3 rounded-xl cursor-not-allowed">
                        OUT OF STOCK
                    </button>
                    <% } %>
                    
                    <!-- WISHLIST -->
                    <div class="flex flex-col gap-2 mt-3">
                        <form action="wishlist" method="POST" class="w-full">
                            <input type="hidden" name="productId" value="<%= product.getId() %>">
                            <input type="hidden" name="action" value="add">
                            <button type="submit" class="w-full bg-gray-900/40 hover:bg-blue-950/20 border border-gray-850 hover:border-blue-900/50 text-gray-400 hover:text-blue-400 text-[10px] font-extrabold py-2 rounded-xl transition duration-300">
                                ⭐ ADD TO WISHLIST
                            </button>
                        </form>
                    </div>
                </div>
            </div>
            <%
                    }
                } else {
            %>
            <div class="col-span-3 text-center py-20 text-gray-500 glass rounded-3xl border border-gray-800">
                <span class="text-4xl block mb-2">⚡</span>
                No catalog hardware found inside database.
            </div>
            <%
                }
            %>
        </div>
    </div>
</main>

<!-- FOOTER -->
<footer class="mt-20 border-t border-gray-900 bg-gray-950/80 py-6 text-center text-xs text-gray-550">
    <div class="max-w-6xl mx-auto px-6 flex flex-col md:flex-row justify-between items-center gap-4">
        <p>&copy; 2026 TechMart Online Modernization Project. All Enterprise Rights Reserved.</p>

        <div class="flex items-center gap-2 bg-gray-900 border border-gray-800 px-4 py-2 rounded-xl">
            <span class="w-2 h-2 rounded-full bg-green-500 animate-pulse"></span>
            <span class="text-gray-400 font-semibold">Server Response Time:</span>
            <span class="text-blue-400 font-bold font-mono">${serverExecutionTime} ms</span>
        </div>
    </div>
</footer>

<!-- PRODUCT DETAILS MODAL -->
<div id="productModal" class="fixed inset-0 bg-black/80 backdrop-blur-md hidden items-center justify-center z-50 p-6 transition duration-300">
    <div class="glass border border-gray-800 rounded-3xl max-w-lg w-full p-8 relative flex flex-col gap-5">
        <button onclick="closeProductModal()" class="absolute top-4 right-4 text-gray-450 hover:text-white font-bold text-lg">✕</button>
        <img id="modalImg" src="" alt="" class="w-full h-56 object-cover rounded-2xl border border-gray-850">
        <div>
            <span id="modalCategory" class="bg-blue-500/10 text-blue-400 text-[10px] font-bold tracking-wider uppercase px-2.5 py-1 rounded-md border border-blue-500/15"></span>
            <h3 id="modalTitle" class="text-2xl font-bold text-white mt-3"></h3>
            <p id="modalDesc" class="text-gray-400 text-sm mt-3 leading-relaxed font-normal"></p>
        </div>
        <div class="flex justify-between items-center mt-2 border-t border-gray-850 pt-4">
            <div class="flex flex-col">
                <span class="text-[9px] uppercase text-gray-500 font-bold tracking-wider">Price</span>
                <span id="modalPrice" class="text-xl font-extrabold text-blue-400 font-mono"></span>
            </div>
            <div class="flex flex-col text-right">
                <span class="text-[9px] uppercase text-gray-500 font-bold tracking-wider">Stock Status</span>
                <span id="modalStock" class="text-xs font-bold font-mono"></span>
            </div>
        </div>
    </div>
</div>

<script>
    function openProductModal(title, category, img, price, stock, desc) {
        document.getElementById('modalTitle').innerText = title;
        document.getElementById('modalCategory').innerText = category;
        document.getElementById('modalImg').src = img;
        document.getElementById('modalImg').alt = title;
        document.getElementById('modalPrice').innerText = price;
        document.getElementById('modalStock').innerText = stock + " Units Available";
        document.getElementById('modalStock').className = "text-xs font-bold font-mono " + (parseInt(stock) <= 5 ? "text-red-400" : "text-emerald-450");
        document.getElementById('modalDesc').innerText = desc;
        
        var modal = document.getElementById('productModal');
        modal.classList.remove('hidden');
        modal.classList.add('flex');
    }
    
    function closeProductModal() {
        var modal = document.getElementById('productModal');
        modal.classList.add('hidden');
        modal.classList.remove('flex');
    }

    let currentCategory = 'All';

    function filterCategory(category, elementId) {
        // Highlight active category tab
        const cards = document.querySelectorAll('.category-card');
        cards.forEach(card => card.classList.remove('active'));
        document.getElementById(elementId).classList.add('active');

        currentCategory = category;
        applyFilters();
    }

    function applyFilters() {
        const searchVal = document.getElementById('searchInput').value.toLowerCase().trim();
        const minPriceVal = parseFloat(document.getElementById('minPrice').value) || 0;
        const maxPriceVal = parseFloat(document.getElementById('maxPrice').value) || Infinity;

        const items = document.querySelectorAll('.product-item');
        let visibleCount = 0;

        items.forEach(item => {
            const itemCat = item.getAttribute('data-category');
            const itemTitle = item.querySelector('h3').innerText.toLowerCase();
            const itemDesc = item.querySelector('p.line-clamp-2').innerText.toLowerCase();
            
            // Extract numeric price from string "Rs.123,456.00" -> 123456.00
            const priceStr = item.querySelector('.text-blue-450').innerText.replace(/[^\d.]/g, '');
            const itemPrice = parseFloat(priceStr) || 0;

            // Check conditions
            const matchesCategory = (currentCategory === 'All' || itemCat.toLowerCase() === currentCategory.toLowerCase());
            const matchesSearch = (itemTitle.includes(searchVal) || itemDesc.includes(searchVal));
            const matchesPrice = (itemPrice >= minPriceVal && itemPrice <= maxPriceVal);

            if (matchesCategory && matchesSearch && matchesPrice) {
                item.style.display = 'flex';
                visibleCount++;
            } else {
                item.style.display = 'none';
            }
        });

        // Handle empty state if zero items match
        const emptyState = document.getElementById('empty-state');
        if (visibleCount === 0) {
            if (!emptyState) {
                const grid = document.getElementById('product-grid');
                const placeholder = document.createElement('div');
                placeholder.id = 'empty-state';
                placeholder.className = 'col-span-full text-center py-20 text-gray-500 glass rounded-3xl border border-gray-800 w-full';
                placeholder.innerHTML = '<span class="text-4xl block mb-2">⚡</span> No hardware matches the active search/filter settings.';
                grid.appendChild(placeholder);
            }
        } else {
            if (emptyState) {
                emptyState.remove();
            }
        }
    }

    function clearPriceFilters() {
        document.getElementById('minPrice').value = '';
        document.getElementById('maxPrice').value = '';
        applyFilters();
    }
</script>

</body>
</html>