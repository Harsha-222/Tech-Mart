package lk.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.techmart.entity.Order;
import lk.techmart.entity.OrderItem;
import lk.techmart.entity.Product;
import lk.techmart.entity.User;
import lk.techmart.service.OrderService;
import lk.techmart.service.ProductService;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "OrderHistoryServlet", urlPatterns = {"/orders"})
public class OrderHistoryServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @EJB
    private OrderService orderService;

    @EJB
    private ProductService productService;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        long startTime = System.currentTimeMillis();

        List<Order> orders = orderService.getOrdersByUserId(currentUser.getId());
        List<Product> products = productService.getAllProducts();

        // If specific order details are requested
        String action = request.getParameter("action");
        if ("details".equals(action)) {
            try {
                int orderId = Integer.parseInt(request.getParameter("id"));
                List<OrderItem> items = orderService.getOrderItemsByOrderId(orderId);
                request.setAttribute("orderItems", items);
                request.setAttribute("selectedOrderId", orderId);
            } catch (Exception e) {
                System.err.println("Error fetching order details: " + e.getMessage());
            }
        }

        request.setAttribute("orders", orders);
        request.setAttribute("products", products);

        long endTime = System.currentTimeMillis();
        request.setAttribute("serverExecutionTime", (endTime - startTime));

        request.getRequestDispatcher("orders.jsp").forward(request, response);
    }
}
