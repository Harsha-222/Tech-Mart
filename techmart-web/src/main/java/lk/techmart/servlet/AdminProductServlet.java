package lk.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.techmart.entity.Product;
import lk.techmart.entity.User;
import lk.techmart.service.ProductService;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "AdminProductServlet", urlPatterns = {"/admin/products"})
public class AdminProductServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @EJB
    private ProductService productService;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect("../login.jsp");
            return;
        }

        long startTime = System.currentTimeMillis();

        String action = request.getParameter("action");
        if ("edit".equals(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                Product product = productService.getProductById(id);
                request.setAttribute("product", product);
                request.setAttribute("formAction", "update");
            } catch (Exception e) {
                System.err.println("Error fetching product for edit: " + e.getMessage());
            }
        } else if ("new".equals(action)) {
            request.setAttribute("formAction", "add");
        }

        List<Product> productsList = productService.getAllProducts();
        request.setAttribute("products", productsList);

        long endTime = System.currentTimeMillis();
        request.setAttribute("serverExecutionTime", (endTime - startTime));

        request.getRequestDispatcher("products.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect("../login.jsp");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("add".equals(action)) {
                String title = request.getParameter("title");
                String description = request.getParameter("description");
                String category = request.getParameter("category");
                double price = Double.parseDouble(request.getParameter("price"));
                int stockQuantity = Integer.parseInt(request.getParameter("stockQuantity"));
                String imageUrl = request.getParameter("imageUrl");

                productService.addProduct(title, description, category, price, stockQuantity, imageUrl);
                response.sendRedirect("products?status=added");

            } else if ("update".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                String title = request.getParameter("title");
                String description = request.getParameter("description");
                String category = request.getParameter("category");
                double price = Double.parseDouble(request.getParameter("price"));
                int stockQuantity = Integer.parseInt(request.getParameter("stockQuantity"));
                String imageUrl = request.getParameter("imageUrl");

                productService.updateProduct(id, title, description, category, price, stockQuantity, imageUrl);
                response.sendRedirect("products?status=updated");

            } else if ("delete".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                productService.deleteProduct(id);
                response.sendRedirect("products?status=deleted");
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown action");
            }
        } catch (Exception e) {
            System.err.println("Error processing product POST: " + e.getMessage());
            response.sendRedirect("products?status=error");
        }
    }
}
