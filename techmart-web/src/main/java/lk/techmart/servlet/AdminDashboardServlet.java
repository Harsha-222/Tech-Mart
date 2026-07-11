package lk.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.techmart.bean.PerformanceMetricsRegistry;
import lk.techmart.entity.User;
import lk.techmart.entity.Notification;
import lk.techmart.service.OrderService;
import lk.techmart.service.ProductService;
import lk.techmart.service.UserService;
import lk.techmart.service.NotificationService;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard"})
public class AdminDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @EJB
    private PerformanceMetricsRegistry metricsRegistry;

    @EJB
    private ProductService productService;

    @EJB
    private OrderService orderService;

    @EJB
    private UserService userService;

    @EJB
    private NotificationService notificationService;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect("../login.jsp");
            return;
        }

        long startTime = System.currentTimeMillis();

        // Retrieve statistics
        long totalProducts = 0;
        try {
            totalProducts = productService.getAllProducts().size();
        } catch (Exception e) {
            System.err.println("Error fetching product count: " + e.getMessage());
        }

        long totalOrders = 0;
        try {
            totalOrders = orderService.getOrderCount();
        } catch (Exception e) {
            System.err.println("Error fetching order count: " + e.getMessage());
        }

        long totalUsers = 0;
        try {
            totalUsers = userService.getUserCount();
        } catch (Exception e) {
            System.err.println("Error fetching user count: " + e.getMessage());
        }

        double totalRevenue = 0.0;
        try {
            totalRevenue = orderService.getTotalRevenue();
        } catch (Exception e) {
            System.err.println("Error fetching total revenue: " + e.getMessage());
        }

        List<Notification> unreadNotifications = null;
        try {
            unreadNotifications = notificationService.getUnreadNotifications();
        } catch (Exception e) {
            System.err.println("Error fetching unread notifications: " + e.getMessage());
        }

        request.setAttribute("totalProducts", totalProducts);
        request.setAttribute("totalOrders", totalOrders);
        request.setAttribute("totalUsers", totalUsers);
        request.setAttribute("totalRevenue", totalRevenue);
        request.setAttribute("unreadNotifications", unreadNotifications);
        request.setAttribute("metricsRegistry", metricsRegistry);

        long endTime = System.currentTimeMillis();
        request.setAttribute("serverExecutionTime", (endTime - startTime));

        // Forward to the JSP
        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = request.getParameter("action");
        if ("dismissAll".equalsIgnoreCase(action)) {
            try {
                notificationService.markAllAsRead();
            } catch (Exception e) {
                System.err.println("Error marking all notifications as read: " + e.getMessage());
            }
        }
        response.sendRedirect("dashboard");
    }
}
