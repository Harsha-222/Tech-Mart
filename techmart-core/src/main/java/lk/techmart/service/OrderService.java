package lk.techmart.service;

import jakarta.ejb.Remote;
import lk.techmart.entity.Order;
import lk.techmart.entity.OrderItem;

import java.util.List;

@Remote
public interface OrderService {
    List<Order> getOrdersByUserId(int userId);
    List<Order> getAllOrders();
    List<OrderItem> getOrderItemsByOrderId(int orderId);
    void updateOrderStatus(int orderId, String status);
    long getOrderCount();
    double getTotalRevenue();
}
