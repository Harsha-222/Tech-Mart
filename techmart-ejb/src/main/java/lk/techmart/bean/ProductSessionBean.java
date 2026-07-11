package lk.techmart.bean;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import jakarta.ejb.Stateless;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import lk.techmart.entity.Product;
import lk.techmart.interceptor.PerformanceMonitorInterceptor;
import lk.techmart.service.ProductService;

import java.util.List;

@Stateless
@Interceptors(PerformanceMonitorInterceptor.class)
public class ProductSessionBean implements ProductService {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager entityManager;

    @jakarta.ejb.EJB
    private lk.techmart.service.NotificationService notificationService;

    private long creationTime;

    @PostConstruct
    public void init() {
        creationTime = System.currentTimeMillis();
    }

    @Override
    public void addProduct(String title, String description, String category, double price, int stockQuantity, String imageUrl) {
        try {
            Product product = new Product(title, description, category, price, stockQuantity);
            product.setImageUrl(imageUrl);
            entityManager.persist(product);
            System.out.println("✅ Product added successfully: " + title);
            
            try {
                notificationService.createNotification("Catalog Expansion", "New product '" + title + "' was added under category '" + category + "' with " + stockQuantity + " units.", 1);
            } catch (Exception err) {
                System.err.println("Product notification error: " + err.getMessage());
            }
        } catch (Exception e) {
            System.err.println("🚨 Failed to add product: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @Override
    public void updateProduct(int id, String title, String description, String category, double price, int stockQuantity, String imageUrl) {
        try {
            Product product = entityManager.find(Product.class, id);
            if (product != null) {
                product.setTitle(title);
                product.setDescription(description);
                product.setCategory(category);
                product.setPrice(price);
                product.setStockQuantity(stockQuantity);
                product.setImageUrl(imageUrl);
                entityManager.merge(product);
                System.out.println("✅ Product updated successfully: " + id);
                
                try {
                    notificationService.createNotification("Inventory Update", "Product details updated for ID " + id + " ('" + title + "').", 1);
                } catch (Exception err) {
                    System.err.println("Product update notification error: " + err.getMessage());
                }
            } else {
                System.err.println("⚠️ Product not found for update: " + id);
            }
        } catch (Exception e) {
            System.err.println("🚨 Failed to update product: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @Override
    public void deleteProduct(int id) {
        try {
            Product product = entityManager.find(Product.class, id);
            if (product != null) {
                String title = product.getTitle();
                entityManager.remove(product);
                System.out.println("✅ Product deleted successfully: " + id);
                
                try {
                    notificationService.createNotification("Catalog Reduction", "Product ID " + id + " ('" + title + "') was removed from inventory.", 1);
                } catch (Exception err) {
                    System.err.println("Product deletion notification error: " + err.getMessage());
                }
            } else {
                System.err.println("⚠️ Product not found for deletion: " + id);
            }
        } catch (Exception e) {
            System.err.println("🚨 Failed to delete product: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @Override
    public Product getProductById(int id) {
        try {
            return entityManager.find(Product.class, id);
        } catch (Exception e) {
            System.err.println("🚨 Failed to find product by ID " + id + ": " + e.getMessage());
            return null;
        }
    }

    @Override
    public List<Product> getAllProducts() {
        try{
            String jpql = "SELECT p FROM Product p";
            TypedQuery<Product> query = entityManager.createQuery(jpql, Product.class);
            query.setHint("jakarta.persistence.cache.storeMode", "REFRESH");
            return query.getResultList();
        } catch (Exception e) {
            System.err.println("🚨 FETCH PRODUCTS FAILED: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }

    @PreDestroy
    public void destroy() {
        long lifeSpan = System.currentTimeMillis() - creationTime;
        System.out.println("📊 ProductSessionBean removed from pool after " + lifeSpan + " ms. DB Connection resources released.");
    }
}
