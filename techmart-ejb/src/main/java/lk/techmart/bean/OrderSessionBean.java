package lk.techmart.bean;

import jakarta.ejb.Stateless;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import lk.techmart.entity.Order;
import lk.techmart.entity.OrderItem;
import lk.techmart.interceptor.PerformanceMonitorInterceptor;
import lk.techmart.service.OrderService;

import java.util.List;

@Stateless
@Interceptors(PerformanceMonitorInterceptor.class)
public class OrderSessionBean implements OrderService {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager entityManager;

    @jakarta.ejb.EJB
    private lk.techmart.service.NotificationService notificationService;

    @Override
    public List<Order> getOrdersByUserId(int userId) {
        try {
            String jpql = "SELECT o FROM Order o WHERE o.userId = :userId ORDER BY o.orderDate DESC";
            TypedQuery<Order> query = entityManager.createQuery(jpql, Order.class);
            query.setParameter("userId", userId);
            return query.getResultList();
        } catch (Exception e) {
            System.err.println("🚨 Failed to get orders by user ID: " + e.getMessage());
            return null;
        }
    }

    @Override
    public List<Order> getAllOrders() {
        try {
            String jpql = "SELECT o FROM Order o ORDER BY o.orderDate DESC";
            TypedQuery<Order> query = entityManager.createQuery(jpql, Order.class);
            return query.getResultList();
        } catch (Exception e) {
            System.err.println("🚨 Failed to fetch all orders: " + e.getMessage());
            return null;
        }
    }

    @Override
    public List<OrderItem> getOrderItemsByOrderId(int orderId) {
        try {
            String jpql = "SELECT oi FROM OrderItem oi WHERE oi.orderId = :orderId";
            TypedQuery<OrderItem> query = entityManager.createQuery(jpql, OrderItem.class);
            query.setParameter("orderId", orderId);
            return query.getResultList();
        } catch (Exception e) {
            System.err.println("🚨 Failed to fetch order items for order ID " + orderId + ": " + e.getMessage());
            return null;
        }
    }

    @Override
    public void updateOrderStatus(int orderId, String status) {
        try {
            Order order = entityManager.find(Order.class, orderId);
            if (order != null) {
                order.setStatus(status);
                entityManager.merge(order);
                System.out.println("✅ Order Status Updated: Order #" + orderId + " set to " + status);
                
                try {
                    notificationService.createNotification("Order Status Update", "Order #" + orderId + " was marked as '" + status + "' by Administrator.", 1);
                } catch (Exception err) {
                    System.err.println("Order status update notification error: " + err.getMessage());
                }
            }
        } catch (Exception e) {
            System.err.println("🚨 Failed to update order status: " + e.getMessage());
        }
    }

    @Override
    public long getOrderCount() {
        try {
            String jpql = "SELECT COUNT(o) FROM Order o";
            return entityManager.createQuery(jpql, Long.class).getSingleResult();
        } catch (Exception e) {
            System.err.println("🚨 Failed to count orders: " + e.getMessage());
            return 0;
        }
    }

    @Override
    public double getTotalRevenue() {
        try {
            Double sum = entityManager.createQuery("SELECT SUM(o.totalAmount) FROM Order o", Double.class).getSingleResult();
            return sum != null ? sum : 0.0;
        } catch (Exception e) {
            System.err.println("🚨 Failed to fetch total revenue: " + e.getMessage());
            return 0.0;
        }
    }
}
