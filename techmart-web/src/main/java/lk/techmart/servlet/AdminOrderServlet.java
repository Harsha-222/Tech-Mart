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
import lk.techmart.service.UserService;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "AdminOrderServlet", urlPatterns = {"/admin/orders"})
public class AdminOrderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @EJB
    private OrderService orderService;

    @EJB
    private UserService userService;

    @EJB
    private ProductService productService;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect("../login.jsp");
            return;
        }

        long startTime = System.currentTimeMillis();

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

        List<Order> orders = orderService.getAllOrders();
        List<User> users = userService.getAllUsers();
        List<Product> products = productService.getAllProducts();

        request.setAttribute("orders", orders);
        request.setAttribute("users", users);
        request.setAttribute("products", products);

        long endTime = System.currentTimeMillis();
        request.setAttribute("serverExecutionTime", (endTime - startTime));

        request.getRequestDispatcher("orders.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect("../login.jsp");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("updateStatus".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                String status = request.getParameter("status");
                orderService.updateOrderStatus(id, status);
                response.sendRedirect("orders?status=updated");
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown action");
            }
        } catch (Exception e) {
            System.err.println("Error processing order POST: " + e.getMessage());
            response.sendRedirect("orders?status=error");
        }
    }
}
