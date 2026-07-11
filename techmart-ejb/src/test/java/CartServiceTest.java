import lk.techmart.entity.Cart;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class CartServiceTest {

    @Test
    @org.junit.jupiter.api.Order(1)
    @DisplayName("Cart should store correct userId and productId")
    public void testCartCreation() {
        Cart cart = new Cart(1, 101, 2);
        assertEquals(1, cart.getUserId(), "User ID should be 1");
        assertEquals(101, cart.getProductId(), "Product ID should be 101");
        assertEquals(2, cart.getQuantity(), "Quantity should be 2");
        System.out.println("✅ CartServiceTest - testCartCreation PASSED");
    }

    @Test
    @org.junit.jupiter.api.Order(2)
    @DisplayName("Cart quantity must be positive")
    public void testCartQuantityPositive() {
        Cart cart = new Cart(2, 5, 3);
        assertTrue(cart.getQuantity() > 0, "Quantity must be greater than 0");
        System.out.println("✅ CartServiceTest - testCartQuantityPositive PASSED");
    }

    @Test
    @org.junit.jupiter.api.Order(3)
    @DisplayName("Cart quantity update should work correctly")
    public void testCartQuantityUpdate() {
        Cart cart = new Cart(1, 10, 1);
        cart.setQuantity(cart.getQuantity() + 2);
        assertEquals(3, cart.getQuantity(), "Updated quantity should be 3");
        System.out.println("✅ CartServiceTest - testCartQuantityUpdate PASSED");
    }
}