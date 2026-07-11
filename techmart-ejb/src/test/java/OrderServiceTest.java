import lk.techmart.entity.Order;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class OrderServiceTest {

    @Test
    @org.junit.jupiter.api.Order(1)
    @DisplayName("Order initialization values should be correct")
    public void testOrderCreation() {
        Order order = new Order(1, 1250.50, "PENDING");
        assertEquals(1, order.getUserId(), "User ID must be 1");
        assertEquals(1250.50, order.getTotalAmount(), "Total amount must match");
        assertEquals("PENDING", order.getStatus(), "Status must be PENDING");
        System.out.println("✅ OrderServiceTest - testOrderCreation PASSED");
    }

    @Test
    @org.junit.jupiter.api.Order(2)
    @DisplayName("Order amount must be positive")
    public void testOrderAmountIsPositive() {
        Order order = new Order(2, 550.00, "COMPLETED");
        assertTrue(order.getTotalAmount() > 0, "Total amount should be positive");
        System.out.println("✅ OrderServiceTest - testOrderAmountIsPositive PASSED");
    }

    @Test
    @org.junit.jupiter.api.Order(3)
    @DisplayName("Order status updates should reflect correctly")
    public void testOrderStatusUpdate() {
        Order order = new Order(3, 300.00, "PENDING");
        order.setStatus("PROCESSING");
        assertEquals("PROCESSING", order.getStatus(), "Updated status must be PROCESSING");
        System.out.println("✅ OrderServiceTest - testOrderStatusUpdate PASSED");
    }
}
