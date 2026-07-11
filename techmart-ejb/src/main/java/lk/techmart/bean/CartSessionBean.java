package lk.techmart.bean;

import jakarta.ejb.Stateless;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import lk.techmart.entity.Cart;
import lk.techmart.interceptor.PerformanceMonitorInterceptor;
import lk.techmart.service.CartService;

import java.util.List;

@Stateless
@Interceptors(PerformanceMonitorInterceptor.class)
public class CartSessionBean implements CartService {

    @PersistenceContext
    private EntityManager entityManager;

    @Override
    public void addToCart(int userId, int productId, int quantity) {
        try{

            String jpql = "SELECT c FROM Cart c WHERE c.userId = :userId AND c.productId = :productId";
            TypedQuery<Cart> query = entityManager.createQuery(jpql, Cart.class);
            query.setParameter("userId", userId);
            query.setParameter("productId", productId);

            List<Cart> existingCart = query.getResultList();

            if (!existingCart.isEmpty()){
                Cart cartItem = existingCart.get(0);
                cartItem.setQuantity(cartItem.getQuantity() + quantity);
                entityManager.merge(cartItem);
                System.out.println("🛒 Cart Updated: Quantity increased.");
            }else{
                Cart newCart = new Cart(userId, productId, quantity);
                entityManager.persist(newCart);
                System.out.println("🛒 Cart Saved: New item added.");
            }

        } catch (Exception e) {
            System.err.println("🚨 ADD TO CART FAILED: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @Override
    public List<Cart> getCartByUserId(int userId) {
        String jpql = "SELECT c FROM Cart c WHERE c.userId = :userId";
        TypedQuery<Cart> query = entityManager.createQuery(jpql, Cart.class);
        query.setParameter("userId", userId);
        return query.getResultList();
    }

    @Override
    public void removeFromCart(int cartId) {
        Cart cart = entityManager.find(Cart.class, cartId);
        if (cart != null){
            entityManager.remove(cart);
            System.out.println("🛒 Cart Removed: Item with ID " + cartId + " has been removed.");
        } else {
            System.out.println("⚠️ Cart Not Found: No item with ID " + cartId + " exists.");
        }
    }
}
