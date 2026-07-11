package lk.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.techmart.bean.ShoppingCartBean;
import lk.techmart.controller.ProductController;
import lk.techmart.entity.Cart;
import lk.techmart.entity.User;
import lk.techmart.service.CartService;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "CartViewServlet", urlPatterns = {"/cart-view"})
public class CartViewServlet extends HttpServlet {

    @EJB
    private CartService cartService; // @Stateless DB Service

    @Inject
    private ShoppingCartBean statefulCart; // @SessionScoped RAM Cart

    @Inject
    private ProductController productController; // @RequestScoped Product Controller

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        long startTime = System.currentTimeMillis();

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        List<Cart> userCart = statefulCart.getTemporaryCart();

        if (userCart == null || userCart.isEmpty()) {
            userCart = cartService.getCartByUserId(currentUser.getId());
        }

        request.setAttribute("userCart", userCart);
        request.setAttribute("allProducts", productController.getProductList());

        long endTime = System.currentTimeMillis();
        request.setAttribute("serverExecutionTime", (endTime - startTime));

        System.out.println("🛒 [CartViewServlet] Cart items fetched and forwarding to cart.jsp");

        request.getRequestDispatcher("cart.jsp").forward(request, response);
    }
}