package lk.techmart.bean;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import jakarta.ejb.Remove;
import jakarta.ejb.Stateful;
import jakarta.enterprise.context.SessionScoped;
import lk.techmart.entity.Cart;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

@Stateful
@SessionScoped
public class ShoppingCartBean implements Serializable {

    private static final long serialVersionUID = 1L;

    private List<Cart> temporaryCart;

    private long sessionStartTime;

    @PostConstruct
    public void init() {
        temporaryCart = new ArrayList<>();
        sessionStartTime = System.currentTimeMillis();
    }

    public void addItem(int userId , int productId , int quantity){
        boolean exists = false;
        for (Cart item : temporaryCart){
            if (item.getProductId() == productId){
                item.setQuantity(item.getQuantity() + quantity);
                exists = true;
                System.out.println("📦 Stateful Temporary Cart Updated: Quantity increased in memory.");
                break;
            }
        }
        if (!exists){
            temporaryCart.add(new Cart(userId, productId, quantity));
            System.out.println("📦 Stateful Temporary Cart Saved: New item added in memory.");
        }
    }

    public void removeItem(int productId) {
        if (temporaryCart != null) {
            temporaryCart.removeIf(item -> item.getProductId() == productId);
            System.out.println("📦 Stateful Temporary Cart Updated: Product ID " + productId + " removed from memory.");
        }
    }

    public void removeItemByCartId(int cartId) {
        if (temporaryCart != null) {
            temporaryCart.removeIf(item -> item.getId() == cartId);
            System.out.println("📦 Stateful Temporary Cart Updated: Cart ID " + cartId + " removed from memory.");
        }
    }

    public void syncCart(List<Cart> cartList) {
        if (temporaryCart != null) {
            temporaryCart.clear();
            temporaryCart.addAll(cartList);
            System.out.println("📦 Stateful Temporary Cart Synced with Database. Total items: " + temporaryCart.size());
        }
    }

    public List<Cart> getTemporaryCart() {
        return temporaryCart;
    }

    public void clearTemporaryCart() {
        if (temporaryCart != null) {
            temporaryCart.clear();
        }
    }

    @Remove
    public void endSession() {
        long activeDuration = (System.currentTimeMillis() - sessionStartTime) / 1000;
        System.out.println("📊 Performance Metrics - User Cart Session ended. Active duration: " + activeDuration + " seconds.");

        clearTemporaryCart();
        temporaryCart = null;
    }
    @PreDestroy
    public void destroy() {
        System.out.println("🛑 ShoppingCartBean PreDestroy: Cleaning up resources before removal.");
    }
}
