package lk.techmart.bean;

import jakarta.ejb.Stateless;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import lk.techmart.entity.User;
import lk.techmart.interceptor.PerformanceMonitorInterceptor;
import lk.techmart.service.UserService;

import java.util.List;

@Stateless
@Interceptors(PerformanceMonitorInterceptor.class)
public class UserSessionBean implements UserService {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager entityManager;

    @jakarta.ejb.EJB
    private lk.techmart.service.NotificationService notificationService;

    @Override
    public boolean registerUser(User user) {
        try{
            entityManager.persist(user);
            
            try {
                notificationService.createNotification("Security Account Created", "New member registered: " + user.getEmail() + " (" + user.getName() + ").", 1);
            } catch (Exception err) {
                System.err.println("Registration notification error: " + err.getMessage());
            }
            
            return true;
        } catch (Exception e) {
            System.err.println("User Registration Failed: " + e.getMessage());
            return false;
        }
    }

    @Override
    public User loginUser(String email, String password) {
        try{
            String jpql = "SELECT u FROM User u WHERE u.email = :email AND u.password = :password";
            TypedQuery<User> query = entityManager.createQuery(jpql, User.class);
            query.setParameter("email", email);
            query.setParameter("password", password);
            return query.getSingleResult();
        }catch (Exception e) {
            System.err.println("🚨 LOGIN FAILED REASON: " + e.getMessage());
            return null;
        }
    }

    @Override
    public long getUserCount() {
        try {
            String jpql = "SELECT COUNT(u) FROM User u";
            return entityManager.createQuery(jpql, Long.class).getSingleResult();
        } catch (Exception e) {
            System.err.println("🚨 Failed to count users: " + e.getMessage());
            return 0;
        }
    }

    @Override
    public List<User> getAllUsers() {
        try {
            String jpql = "SELECT u FROM User u";
            return entityManager.createQuery(jpql, User.class).getResultList();
        } catch (Exception e) {
            System.err.println("🚨 Failed to fetch users: " + e.getMessage());
            return null;
        }
    }

    @Override
    public void deleteUser(int id) {
        try {
            User user = entityManager.find(User.class, id);
            if (user != null) {
                String email = user.getEmail();
                entityManager.remove(user);
                System.out.println("✅ User deleted successfully: " + id);
                
                try {
                    notificationService.createNotification("Security Account Removed", "User account ID " + id + " (" + email + ") was deleted.", 1);
                } catch (Exception err) {
                    System.err.println("User deletion notification error: " + err.getMessage());
                }
            }
        } catch (Exception e) {
            System.err.println("🚨 Failed to delete user: " + e.getMessage());
        }
    }

    @Override
    public void updateUser(User user) {
        try {
            entityManager.merge(user);
            System.out.println("✅ User updated successfully: " + user.getId());
            
            try {
                notificationService.createNotification("Security Profile Change", "Profile details updated for user: " + user.getEmail(), 1);
            } catch (Exception err) {
                System.err.println("User update notification error: " + err.getMessage());
            }
        } catch (Exception e) {
            System.err.println("🚨 Failed to update user profile: " + e.getMessage());
        }
    }
}
