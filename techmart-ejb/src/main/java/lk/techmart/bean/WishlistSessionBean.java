package lk.techmart.bean;

import jakarta.ejb.Stateful;
import jakarta.enterprise.context.SessionScoped;
import lk.techmart.entity.Product;
import lk.techmart.service.WishlistService;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

@Stateful
@SessionScoped
public class WishlistSessionBean implements WishlistService, Serializable {

    private static final long serialVersionUID = 1L;

    private List<Product> wishlist = new ArrayList<>();

    @Override
    public void addProduct(Product product) {
        if (product != null && !isProductInWishlist(product.getId())) {
            wishlist.add(product);
            System.out.println("✅ Product added to EJB Wishlist: " + product.getTitle());
        }
    }

    @Override
    public void removeProduct(int productId) {
        wishlist.removeIf(p -> p.getId() == productId);
        System.out.println("✅ Product removed from EJB Wishlist: " + productId);
    }

    @Override
    public List<Product> getWishlistItems() {
        return wishlist;
    }

    @Override
    public boolean isProductInWishlist(int productId) {
        return wishlist.stream().anyMatch(p -> p.getId() == productId);
    }

    @Override
    public void clearWishlist() {
        wishlist.clear();
    }
}
