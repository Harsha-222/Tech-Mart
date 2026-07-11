package lk.techmart.service;

import jakarta.ejb.Remote;
import lk.techmart.entity.Product;

import java.util.List;

@Remote
public interface ProductService {

    void addProduct(String title, String description, String category, double price, int stockQuantity, String imageUrl);

    void updateProduct(int id, String title, String description, String category, double price, int stockQuantity, String imageUrl);

    void deleteProduct(int id);

    Product getProductById(int id);

    List<Product> getAllProducts();
}
