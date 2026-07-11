import lk.techmart.bean.UserSessionBean;
import lk.techmart.entity.User;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class UserServiceTest {

    private UserSessionBean userService;

    @BeforeEach
    public void setUp() {
        userService = new UserSessionBean();
    }

    @Test
    @org.junit.jupiter.api.Order(1)
    @DisplayName("User object should not be null")
    public void testUserCreation() {
        User user = new User("Test User", "test@techmart.com", "password123" , "USER");
        assertNotNull(user, "User object should not be null");
        assertEquals("Test User", user.getName());
        assertEquals("test@techmart.com", user.getEmail());
        System.out.println("✅ UserServiceTest - testUserCreation PASSED");
    }

    @Test
    @org.junit.jupiter.api.Order(2)
    @DisplayName("User email should be valid format")
    public void testUserEmailValidation() {
        User user = new User("John", "john@techmart.com", "pass" , "USER");
        assertTrue(user.getEmail().contains("@"), "Email must contain @");
        assertTrue(user.getEmail().contains("."), "Email must contain .");
        System.out.println("✅ UserServiceTest - testUserEmailValidation PASSED");
    }

    @Test
    @org.junit.jupiter.api.Order(3)
    @DisplayName("User password should not be empty")
    public void testUserPasswordNotEmpty() {
        User user = new User("Jane", "jane@techmart.com", "securePass" , "USER");
        assertFalse(user.getPassword().isEmpty(), "Password should not be empty");
        System.out.println("✅ UserServiceTest - testUserPasswordNotEmpty PASSED");
    }
}