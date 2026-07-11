import lk.techmart.entity.Product;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class ProductServiceTest {

    @Test
    @org.junit.jupiter.api.Order(1)
    @DisplayName("Product should have valid price")
    public void testProductPriceIsPositive() {
        Product p = new Product("Laptop", "High-end laptop", "Electronics", 1299.99, 50);
        assertTrue(p.getPrice() > 0, "Product price must be positive");
        System.out.println("✅ ProductServiceTest - testProductPriceIsPositive PASSED");
    }

    @Test
    @org.junit.jupiter.api.Order(2)
    @DisplayName("Product stock should not be negative")
    public void testProductStockNotNegative() {
        Product p = new Product("Mouse", "Wireless mouse", "Accessories", 29.99, 100);
        assertTrue(p.getStockQuantity() >= 0, "Stock must not be negative");
        System.out.println("✅ ProductServiceTest - testProductStockNotNegative PASSED");
    }

    @Test
    @org.junit.jupiter.api.Order(3)
    @DisplayName("Product title should not be null")
    public void testProductTitleNotNull() {
        Product p = new Product("Keyboard", "Mechanical keyboard", "Accessories", 89.99, 75);
        assertNotNull(p.getTitle(), "Product title should not be null");
        assertFalse(p.getTitle().isEmpty(), "Product title should not be empty");
        System.out.println("✅ ProductServiceTest - testProductTitleNotNull PASSED");
    }
}