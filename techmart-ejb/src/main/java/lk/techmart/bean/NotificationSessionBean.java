package lk.techmart.bean;

import jakarta.ejb.Stateless;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import lk.techmart.entity.Notification;
import lk.techmart.interceptor.PerformanceMonitorInterceptor;
import lk.techmart.service.NotificationService;

import java.util.List;

@Stateless
@Interceptors(PerformanceMonitorInterceptor.class)
public class NotificationSessionBean implements NotificationService {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager entityManager;

    @Override
    public void createNotification(String title, String message, int userId) {
        try {
            Notification n = new Notification(title, message, userId);
            entityManager.persist(n);
            System.out.println("🔔 System Notification Saved: " + title);
        } catch (Exception e) {
            System.err.println("🚨 Failed to save notification: " + e.getMessage());
        }
    }

    @Override
    public List<Notification> getUnreadNotifications() {
        try {
            String jpql = "SELECT n FROM Notification n WHERE n.isRead = false ORDER BY n.createdAt DESC";
            TypedQuery<Notification> query = entityManager.createQuery(jpql, Notification.class);
            return query.getResultList();
        } catch (Exception e) {
            System.err.println("🚨 Failed to fetch unread notifications: " + e.getMessage());
            return null;
        }
    }

    @Override
    public void markAllAsRead() {
        try {
            String jpql = "UPDATE Notification n SET n.isRead = true WHERE n.isRead = false";
            entityManager.createQuery(jpql).executeUpdate();
            System.out.println("🔔 All unread notifications marked as read.");
        } catch (Exception e) {
            System.err.println("🚨 Failed to mark notifications as read: " + e.getMessage());
        }
    }
}
