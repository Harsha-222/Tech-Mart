package lk.techmart.servlet;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.techmart.bean.ShoppingCartBean;
import lk.techmart.controller.ProductController;
import lk.techmart.entity.User;
import lk.techmart.service.CartService;
import jakarta.ejb.EJB;

import java.io.IOException;

@WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
public class HomeServlet extends HttpServlet {

    @Inject
    private ProductController productController; // ⚡ @RequestScoped Optimization

    @Inject
    private ShoppingCartBean statefulCart; // ⚡ @SessionScoped Optimization

    @EJB
    private CartService cartService;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        long startTime = System.currentTimeMillis();

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        request.setAttribute("products", productController.getProductList());

        int cartCount = statefulCart.getTemporaryCart().size();
        if (cartCount == 0) {
            try {
                cartCount = cartService.getCartByUserId(currentUser.getId()).size();
            } catch (Exception e) {
                cartCount = 0;
            }
        }
        request.setAttribute("cartCount", cartCount);

        long endTime = System.currentTimeMillis();
        request.setAttribute("serverExecutionTime", (endTime - startTime));

        request.getRequestDispatcher("home.jsp").forward(request, response);
    }
}