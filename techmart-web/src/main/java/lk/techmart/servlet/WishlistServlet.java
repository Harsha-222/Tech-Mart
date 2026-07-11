package lk.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.techmart.entity.Product;
import lk.techmart.entity.User;
import lk.techmart.service.ProductService;
import lk.techmart.service.WishlistService;

import java.io.IOException;

@WebServlet(name = "WishlistServlet", urlPatterns = {"/wishlist"})
public class WishlistServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @EJB
    private ProductService productService;

    @Inject
    private WishlistService wishlistBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        long startTime = System.currentTimeMillis();
        request.setAttribute("wishlistItems", wishlistBean.getWishlistItems());
        
        long endTime = System.currentTimeMillis();
        request.setAttribute("serverExecutionTime", (endTime - startTime));

        request.getRequestDispatcher("wishlist.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        String productIdParam = request.getParameter("productId");

        try {
            if (productIdParam != null) {
                int productId = Integer.parseInt(productIdParam);
                
                if ("add".equalsIgnoreCase(action)) {
                    Product product = productService.getProductById(productId);
                    if (product != null) {
                        wishlistBean.addProduct(product);
                    }
                    response.sendRedirect("home?wishlistStatus=added");
                    return;
                } else if ("remove".equalsIgnoreCase(action)) {
                    wishlistBean.removeProduct(productId);
                    response.sendRedirect("wishlist?wishlistStatus=removed");
                    return;
                }
            }
        } catch (Exception e) {
            System.err.println("🚨 Error in WishlistServlet: " + e.getMessage());
        }
        response.sendRedirect("wishlist");
    }
}
