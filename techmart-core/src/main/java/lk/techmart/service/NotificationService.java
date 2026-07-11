package lk.techmart.service;

import jakarta.ejb.Remote;
import lk.techmart.entity.Notification;
import java.util.List;

@Remote
public interface NotificationService {
    void createNotification(String title, String message, int userId);
    List<Notification> getUnreadNotifications();
    void markAllAsRead();
}
