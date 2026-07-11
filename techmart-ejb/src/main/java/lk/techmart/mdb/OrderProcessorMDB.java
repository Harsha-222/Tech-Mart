package lk.techmart.mdb;

import jakarta.ejb.ActivationConfigProperty;
import jakarta.ejb.MessageDriven;
import jakarta.inject.Inject;
import jakarta.jms.Message;
import jakarta.jms.MessageListener;
import jakarta.jms.TextMessage;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import lk.techmart.bean.InventoryUpdatePublisher;
import lk.techmart.bean.NotificationBean;
import lk.techmart.entity.Order;
import lk.techmart.entity.OrderItem;

import java.util.List;
import java.util.concurrent.Future;
import java.util.concurrent.TimeoutException;

@jakarta.jms.JMSDestinationDefinition(
    name = "jms/orderQueue",
    interfaceName = "jakarta.jms.Queue",
    destinationName = "orderQueue"
)
@MessageDriven(activationConfig = {
        @ActivationConfigProperty(propertyName = "destinationLookup", propertyValue = "jms/orderQueue"),
        @ActivationConfigProperty(propertyName = "destinationType", propertyValue = "jakarta.jms.Queue")
})
public class OrderProcessorMDB implements MessageListener {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager entityManager;

    @Inject
    private NotificationBean notificationBean;

    @Inject
    private InventoryUpdatePublisher inventoryPublisher;

    @jakarta.ejb.EJB
    private lk.techmart.service.NotificationService notificationService;

    @Override
    public void onMessage(Message message) {

        System.out.println("🤖 MDB: New message detected in orderQueue!");
        long startTime = System.currentTimeMillis();

        if (message instanceof TextMessage){
            try {

                String text = ((TextMessage) message).getText();
                System.out.println("📨 MDB Received Message: " + text);

                String[] parts = text.split(":");
                int userId = Integer.parseInt(parts[0]);// userId
                double totalAmount = Double.parseDouble(parts[1]); // totalAmount

                entityManager.joinTransaction();

                Order order = new Order(userId , totalAmount , "PENDING");
                entityManager.persist(order);
                entityManager.flush();
                int generatedOrderId = order.getId();

                System.out.println("✅ MDB base Order saved! Generated Order ID: " + generatedOrderId);
                
                try {
                    String alertTitle = "New Order Placed";
                    String alertMsg = "Order #" + generatedOrderId + " has been received from User ID " + userId + " for a total of Rs. " + String.format("%,.2f", totalAmount) + ".";
                    notificationService.createNotification(alertTitle, alertMsg, userId);
                } catch (Exception e) {
                    System.err.println("MDB: Failed to save order notification: " + e.getMessage());
                }

                Query cartQuery = entityManager.createNativeQuery("SELECT product_id, quantity FROM cart WHERE user_id = ?");
                cartQuery.setParameter(1, userId);
                List<Object[]> cartItems = cartQuery.getResultList();

                for (Object[] item : cartItems){

                    int productId = ((Number) item[0]).intValue();
                    int quantity = ((Number) item[1]).intValue();

                    Query priceQuery = entityManager.createNativeQuery("SELECT price FROM products WHERE id = ?");
                    priceQuery.setParameter(1, productId);

                    double price = (( Number) priceQuery.getSingleResult()).doubleValue();

                    OrderItem orderItem = new OrderItem(generatedOrderId, productId, quantity, price);
                    entityManager.persist(orderItem);

                    Query updateStock = entityManager.createNativeQuery("UPDATE products SET stock_quantity = stock_quantity - ? WHERE id = ?");
                    updateStock.setParameter(1, quantity);
                    updateStock.setParameter(2, productId);
                    updateStock.executeUpdate();

                    Query getNewStock = entityManager.createNativeQuery("SELECT stock_quantity FROM products WHERE id = ?");
                    getNewStock.setParameter(1, productId);
                    int updatedStockCount = ((Number) getNewStock.getSingleResult()).intValue();

                    inventoryPublisher.publishInventoryChange(productId, updatedStockCount);
                }

                Query clearCart = entityManager.createNativeQuery("DELETE FROM cart WHERE user_id = ?");
                clearCart.setParameter(1, userId);
                clearCart.executeUpdate();

                entityManager.clear();

                Query emailQuery = entityManager.createNativeQuery("SELECT email FROM users WHERE id = ?");
                emailQuery.setParameter(1, userId);
                String userEmail = (String) emailQuery.getSingleResult();

                System.out.println("🔄 Triggering Asynchronous Email Service for: " + userEmail);

                notificationBean.sendEmailNotification(userEmail, generatedOrderId, cartItems);

                long endTime = System.currentTimeMillis();
                System.out.println("⚡ MDB Background Processing Complete in: " + (endTime - startTime) + " ms");

            }catch (Exception e) {
                System.err.println("🚨 MDB Processing Exception Error: " + e.getMessage());
                e.printStackTrace();
            }
        }

    }
}
