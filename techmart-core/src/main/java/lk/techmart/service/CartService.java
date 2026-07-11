package lk.techmart.service;

import jakarta.ejb.Remote;
import lk.techmart.entity.Cart;

import java.util.List;

@Remote
public interface CartService {
    void addToCart(int userId, int productId, int quantity);
    List<Cart> getCartByUserId(int userId);
    void removeFromCart(int cartId);
}
