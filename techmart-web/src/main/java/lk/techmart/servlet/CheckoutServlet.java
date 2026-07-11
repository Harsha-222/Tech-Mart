package lk.techmart.servlet;

import jakarta.annotation.Resource;
import jakarta.inject.Inject;
import jakarta.jms.JMSContext;
import jakarta.jms.Queue;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.techmart.bean.ShoppingCartBean;
import lk.techmart.entity.User;

import java.io.IOException;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/checkout"})
public class CheckoutServlet extends HttpServlet {

    @Inject
    @jakarta.jms.JMSConnectionFactory("jms/orderConnectionFactory")
    private JMSContext jmsContext;

    @Resource(lookup = "jms/orderQueue")
    private Queue orderQueue;

    @Inject
    private ShoppingCartBean statefulCart;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        long startTime = System.currentTimeMillis();

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null){
            response.sendRedirect("login.jsp");
            return;
        }

        String totalAmountParam = request.getParameter("totalAmount");

        if (totalAmountParam == null || totalAmountParam.isEmpty()){
            response.sendRedirect("cart-view?status=invalid");
            return;
        }

        try{

            int userId = currentUser.getId();
            double totalAmount = Double.parseDouble(totalAmountParam);

            String messagePayload = userId + ":" + totalAmount;

            System.out.println("📨 JMS Sending Message to Queue: " + messagePayload);

            jmsContext.createProducer().send(orderQueue,messagePayload);

            if (statefulCart != null && statefulCart.getTemporaryCart() != null) {
                statefulCart.getTemporaryCart().clear();
                System.out.println("🛒 [Checkout] Stateful Temporary Cart Cleared successfully.");
            }

            session.setAttribute("cartCount", 0);

            long endTime = System.currentTimeMillis();
            System.out.println("⚡ CheckoutServlet Execution Time: " + (endTime - startTime) + " ms");

            response.sendRedirect("home?orderStatus=placed");

        }catch (Exception e) {
            System.err.println("🚨 JMS Send Error in CheckoutServlet: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("cart-view?status=error");
        }

    }
}
