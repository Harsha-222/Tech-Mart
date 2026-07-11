package lk.techmart.service;

import jakarta.ejb.Local;
import lk.techmart.entity.Product;
import java.util.List;

@Local
public interface WishlistService {
    void addProduct(Product product);
    void removeProduct(int productId);
    List<Product> getWishlistItems();
    boolean isProductInWishlist(int productId);
    void clearWishlist();
}
