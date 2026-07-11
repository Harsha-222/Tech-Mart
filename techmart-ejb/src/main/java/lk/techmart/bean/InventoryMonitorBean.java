package lk.techmart.bean;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import jakarta.annotation.Resource;
import jakarta.ejb.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;

import java.util.List;

@Singleton
@Startup
public class InventoryMonitorBean {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager entityManager;

    @Resource
    private SessionContext context;

    @EJB
    private lk.techmart.service.NotificationService notificationService;

    private TimerService timerService;

    @PostConstruct
    public void init() {
        System.out.println("TechMart Startup - Singleton Inventory Monitor Bean Loaded.");

        boolean timerExists = false;

        timerService = context.getTimerService();

        for (Timer activeTimer : timerService.getTimers()) {
            if ("TechMart_Inventory_Timer".equals(activeTimer.getInfo())) {
                timerExists = true;
                break;
            }
        }

        if (!timerExists) {
            System.out.println("🕒 Timer Service - Registering Persistent JDBC Timer Manually...");

            long initialDuration = 0; // Start immediately
            long intervalDuration = 60000; // 60 seconds

            TimerConfig timerConfig = new TimerConfig();
            timerConfig.setInfo("TechMart_Inventory_Timer");
            timerConfig.setPersistent(true);

            timerService.createIntervalTimer(initialDuration, intervalDuration, timerConfig);
            System.out.println("✅ [Timer Service] Persistent JDBC Timer Registered Successfully!");
        } else {
            System.out.println("ℹ️ [Timer Service] Persistent JDBC Timer already exists in Database. Skipping re-registration.");
        }
    }

    @Timeout
    public void executeBackgroundCheck(Timer timer){

        System.out.println("Timer Triggered" + timer.getInfo());

        try{

            entityManager.joinTransaction();

            Query lowStockQuery = entityManager.createNativeQuery("SELECT title,stock_quantity FROM products WHERE stock_quantity <= 5");
            List<Object[]> lowStockItems = lowStockQuery.getResultList();

            if (!lowStockItems.isEmpty()){
                System.err.println("🚨 CRITICAL ALERT - Low Stock Detected for " + lowStockItems.size() + " items!");
                for (Object[] row: lowStockItems){
                    String title = (String) row[0];
                    int stockQty = ((Number) row[1]).intValue();
                    System.err.println("⚠️ Low Stock Item: " + title + " | Remaining Quantity: " + stockQty);
                    
                    try {
                        String alertMsg = "Critical stock level: '" + title + "' has only " + stockQty + " units remaining in the warehouse.";
                        notificationService.createNotification("Low Stock Warning", alertMsg, 1);
                    } catch (Exception err) {
                        System.err.println("Failed to insert stock alert notification: " + err.getMessage());
                    }
                }
            }else {
                System.out.println("✅ Stock Check - All products have sufficient stock levels.");
            }

        } catch (Exception e) {
            System.err.println("Timer Error - Background check failed: " + e.getMessage());
        }

    }

    @PreDestroy
    public void cleanUp(){
        System.out.println("TechMart Shutdown - Singleton Inventory Monitor Bean Destroyed.");
        for (Timer activeTimer : timerService.getTimers()){
            if ("TechMart_Inventory_Timer".equals(activeTimer.getInfo())){
                activeTimer.cancel();
                System.out.println("Timer Service - Persistent JDBC Timer Cancelled Successfully!");
            }
        }
    }

}
