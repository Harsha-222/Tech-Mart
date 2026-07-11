package lk.techmart.controller;

import jakarta.ejb.EJB;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Named;
import lk.techmart.entity.Product;
import lk.techmart.service.ProductService;

import java.util.List;

@Named
@RequestScoped
public class ProductController {

    @EJB
    private ProductService productService;

    private List<Product> products;
    private long executionTime;

    public List<Product> getProductList(){
        if (products == null){
            long startTime = System.nanoTime();

            products = productService.getAllProducts();

            long endTime = System.nanoTime();
            this.executionTime = (endTime - startTime) / 1_000_000;
            System.out.println("⏱️ [RequestScoped] Products fetched in: " + executionTime + " ms");
        }
        return products;
    }

    public long getExecutionTime() {
        return executionTime;
    }
}
