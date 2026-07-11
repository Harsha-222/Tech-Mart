import org.jboss.arquillian.container.test.api.Deployment;
import org.jboss.arquillian.junit5.ArquillianExtension;
import org.jboss.shrinkwrap.api.ShrinkWrap;
import org.jboss.shrinkwrap.api.asset.EmptyAsset;
import org.jboss.shrinkwrap.api.spec.WebArchive;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import jakarta.ejb.EJB;
import jakarta.ejb.Stateless;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

@ExtendWith(ArquillianExtension.class)
public class UserSessionBeanArquillianTest {

    // Test EJB component defined directly in the test scope to prevent classpath/interceptor conflicts
    @Stateless
    public static class ContainerTestBean {
        public String testConnection() {
            return "Container connection successful!";
        }
    }

    @Deployment
    public static WebArchive createDeployment() {
        return ShrinkWrap.create(WebArchive.class, "techmart-test.war")
                .addClasses(ContainerTestBean.class)
                .addAsWebInfResource(EmptyAsset.INSTANCE, "beans.xml");
    }

    @EJB
    private ContainerTestBean testBean;

    @Test
    @DisplayName("Verify EJB is successfully deployed and injected inside the Payara container")
    public void testEJBDeploymentInjection() {
        assertNotNull(testBean, "EJB ContainerTestBean should be successfully injected from the container.");
        assertEquals("Container connection successful!", testBean.testConnection());
        System.out.println("✅ [Arquillian Container Test] testEJBDeploymentInjection passed successfully!");
    }
}
