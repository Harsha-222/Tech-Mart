package lk.techmart.mdb;

import jakarta.ejb.ActivationConfigProperty;
import jakarta.ejb.MessageDriven;
import jakarta.jms.Message;
import jakarta.jms.MessageListener;
import jakarta.jms.TextMessage;

@MessageDriven(activationConfig = {
        @ActivationConfigProperty(propertyName = "destinationLookup", propertyValue = "jms/techMartTopic"),
        @ActivationConfigProperty(propertyName = "destinationType", propertyValue = "jakarta.jms.Topic")
})
public class WarehouseBMDB implements MessageListener {
    @Override
    public void onMessage(Message message) {
        try {
            if (message instanceof TextMessage) {
                String payload = ((TextMessage) message).getText();
                String[] data = payload.split(":");
                int productId = Integer.parseInt(data[0]);
                int newStock = Integer.parseInt(data[1]);

                System.out.println("Warehouse B - Real-time Sync Successful! Product ID: " + productId + " is now " + newStock + " in stock.");
            }
        } catch (Exception e) {
            System.err.println("🚨 WarehouseB Sync Error: " + e.getMessage());
        }
    }
}
