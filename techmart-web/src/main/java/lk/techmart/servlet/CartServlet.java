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
import lk.techmart.entity.User;
import lk.techmart.service.CartService;

import javax.naming.InitialContext;
import java.io.IOException;

@WebServlet(name = "CartServlet", urlPatterns = {"/cart"})
public class CartServlet extends HttpServlet {

    @EJB
    private CartService cartService;

    @Inject
    private ShoppingCartBean statefulCart;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null){
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        String productIdParam = request.getParameter("productId");

        System.out.println("🛒 CartAction: " + action + " | Product ID: " + productIdParam + " | User: " + currentUser.getName());

        try{
            if ("add".equalsIgnoreCase(action) && productIdParam != null){
                int productId = Integer.parseInt(productIdParam);
                int userId = currentUser.getId();
                
                int quantity = 1;
                String quantityParam = request.getParameter("quantity");
                if (quantityParam != null && !quantityParam.trim().isEmpty()){
                    quantity = Integer.parseInt(quantityParam);
                }

                statefulCart.addItem(userId , productId, quantity);

                cartService.addToCart(userId, productId, quantity);

                System.out.println("✅ Item added to Cart successfully!");
                response.sendRedirect("home?status=success");

            }else if ("remove".equalsIgnoreCase(action)){
                String cartIdParam = request.getParameter("cartId");
                if (cartIdParam != null){
                    int cartId = Integer.parseInt(cartIdParam);

                    cartService.removeFromCart(cartId);

                    statefulCart.clearTemporaryCart();

                    System.out.println("✅ Item removed from Cart successfully!");
                    response.sendRedirect("cart-view");
                    return;

                }
            }

        } catch (Exception e) {
            System.err.println("🚨 CART SERVLET ERROR: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("home?status=error");
        }

    }
}
