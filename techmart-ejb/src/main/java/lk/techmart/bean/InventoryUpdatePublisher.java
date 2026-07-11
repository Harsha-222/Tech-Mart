package lk.techmart.bean;

import jakarta.annotation.Resource;
import jakarta.ejb.Stateless;
import jakarta.inject.Inject;
import jakarta.jms.JMSContext;
import jakarta.jms.Topic;

@Stateless
public class InventoryUpdatePublisher {

    @Resource(lookup = "jms/techMartTopic")
    private Topic techMartTopic;

    @Inject
    private JMSContext jmsContext;

    public void publishInventoryChange(int productId , int newStockCount) {
        try{
            String messagePayload = productId + ":" + newStockCount;

            jmsContext.createProducer().send(techMartTopic , messagePayload);

            System.out.println("📨 JMS Published Inventory Update to Topic: " + messagePayload);
        } catch (Exception e) {
            System.err.println("Error occurred while publishing inventory update: " + e.getMessage());
        }
    }

}
