package lk.techmart.mdb;

import jakarta.ejb.ActivationConfigProperty;
import jakarta.ejb.MessageDriven;
import jakarta.jms.Message;
import jakarta.jms.MessageListener;
import jakarta.jms.TextMessage;

@jakarta.jms.JMSDestinationDefinition(
    name = "jms/techMartTopic",
    interfaceName = "jakarta.jms.Topic",
    destinationName = "techMartTopic"
)
@MessageDriven(activationConfig = {
        @ActivationConfigProperty(propertyName = "destinationLookup", propertyValue = "jms/techMartTopic"),
        @ActivationConfigProperty(propertyName = "destinationType", propertyValue = "jakarta.jms.Topic")
})
public class WarehouseAMDB implements MessageListener {

    @Override
    public void onMessage(Message message) {
        try{

            if (message instanceof TextMessage){
                String payload = ((TextMessage) message).getText();
                String[] data = payload.split(":");
                int productId = Integer.parseInt(data[0]);
                int newStockCount = Integer.parseInt(data[1]);

                System.out.println("Warehouse A - Real-time Sync Successful! Product ID: " + productId + " is now " + newStockCount + " in stock.");

            }

        } catch (Exception e) {
            System.err.println("🚨 Error occurred while processing inventory update message: " + e.getMessage());
        }
    }
}
