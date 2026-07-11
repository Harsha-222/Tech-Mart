package lk.techmart.bean;

import jakarta.annotation.Resource;
import jakarta.ejb.AsyncResult;
import jakarta.ejb.Asynchronous;
import jakarta.ejb.Stateless;
import jakarta.mail.*;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;

import java.text.SimpleDateFormat;
import java.util.List;
import java.util.TimeZone;
import java.util.concurrent.Future;

@Stateless
public class NotificationBean {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager entityManager;

    @Resource(lookup = "mail/TechMartMailSession")
    private Session mailSession;

    @Asynchronous
    public Future<Boolean> sendEmailNotification(String userEmail , int orderId , List<Object[]> cartItems) {

        System.out.println("Async Thread - Starting REAL Email Transmission for Order ID: " + orderId);

        try {
            StringBuilder itemsTableRows = new StringBuilder();
            double grandTotal = 0;

            for (Object[] item : cartItems) {
                int productId = ((Number) item[0]).intValue();
                int qty = ((Number) item[1]).intValue();

                Query productQuery = entityManager.createNativeQuery("SELECT title, price, image_url FROM products WHERE id = ?");
                productQuery.setParameter(1, productId);
                Object[] productData = (Object[]) productQuery.getSingleResult();

                String pTitle = (String) productData[0];
                double price = ((Number) productData[1]).doubleValue();
                String imageUrl = (String) productData[2];

                if (imageUrl == null || imageUrl.isEmpty()) {
                    imageUrl = "https://via.placeholder.com/50";
                }

                double subTotal = qty * price;
                grandTotal += subTotal;

                itemsTableRows.append("<tr style='border-bottom: 1px solid #ddd;'>")
                        .append("<td style='padding: 12px 10px; text-align: left; display: flex; align-items: center;'>")
                        .append("<img src='").append(imageUrl).append("' width='50' height='50' style='border-radius:5px; object-fit:cover; margin-right:12px;'> ")
                        .append("<span style='font-weight: 500; color: #333;'>").append(pTitle).append("</span></td>")
                        .append("<td style='padding: 12px 10px; text-align: center; color: #666;'>").append(qty).append("</td>")
                        .append("<td style='padding: 12px 10px; text-align: right; color: #666;'>Rs. ").append(String.format("%.2f", price)).append("</td>")
                        .append("<td style='padding: 12px 10px; text-align: right; font-weight: bold; color: #333;'>Rs. ").append(String.format("%.2f", subTotal)).append("</td>")
                        .append("</tr>");
            }

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss a");
            sdf.setTimeZone(TimeZone.getTimeZone("Asia/Colombo"));
            String formattedDate = sdf.format(new java.util.Date());

            String emailBody = "<div style='font-family: Arial, sans-serif; max-width: 600px; margin: auto; border: 1px solid #eee; padding: 25px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.05);'>"
                    + "<div style='text-align: center; border-bottom: 2px solid #3b82f6; padding-bottom: 20px;'>"
                    + "<h1 style='color: #3b82f6; margin: 0; font-size: 28px; letter-spacing: 0.5px;'>TechMart Online</h1>"
                    + "<p style='color: #666; margin: 5px 0 0 0; font-size: 14px;'>Enterprise E-Commerce Platform</p>"
                    + "</div>"
                    + "<div style='margin: 20px 0; font-size: 14px; color: #555; line-height: 1.6;'>"
                    + "<h3 style='color: #333; font-size: 18px; margin-bottom: 10px;'>ORDER INVOICE</h3>"
                    + "<p style='margin: 3px 0;'><b>Invoice ID:</b> <span style='color: #3b82f6;'>#TM-" + orderId + "</span></p>"
                    + "<p style='margin: 3px 0;'><b>Date:</b> " + formattedDate + "</p>"
                    + "<p style='margin: 3px 0;'><b>Customer Email:</b> " + userEmail + "</p>"
                    + "</div>"
                    + "<table style='width: 100%; border-collapse: collapse; margin-top: 20px; font-size: 14px;'>"
                    + "<thead>"
                    + "<tr style='background-color: #f8fafc; color: #475569; font-weight: bold; border-bottom: 2px solid #e2e8f0;'>"
                    + "<th style='padding: 10px; text-align: left;'>Product</th>"
                    + "<th style='padding: 10px; text-align: center;'>Qty</th>"
                    + "<th style='padding: 10px; text-align: right;'>Price</th>"
                    + "<th style='padding: 10px; text-align: right;'>Total</th>"
                    + "</tr>"
                    + "</thead>"
                    + "<tbody>"
                    + itemsTableRows.toString()
                    + "</tbody>"
                    + "</table>"
                    + "<div style='text-align: right; margin-top: 25px; font-size: 18px; color: #333;'>"
                    + "<p style='margin: 0;'><b>Grand Total: <span style='color: #22c55e; font-size: 22px; margin-left: 10px;'>Rs. " + String.format("%.2f", grandTotal) + "</span></b></p>"
                    + "</div>"
                    + "<div style='margin-top: 35px; padding-top: 20px; border-top: 1px solid #e2e8f0; text-align: center; color: #94a3b8; font-size: 12px; line-height: 1.5;'>"
                    + "<p style='margin: 0;'>Copyright © 2026 TechMart. All rights reserved.</p>"
                    + "<p style='margin: 5px 0 0 0; font-weight: bold; color: #64748b;'>Thank you for shopping with TechMart!</p>"
                    + "</div>"
                    + "</div>";

            Message message = new MimeMessage(mailSession);
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(userEmail));
            message.setSubject("TechMart Order Confirmation & Invoice #TM-" + orderId);
            message.setContent(emailBody, "text/html; charset=utf-8");

            System.out.println("🚀 Sending HTML Invoice via Gmail SMTP...");

            Transport.send(message);

            System.out.println("✅ [Async Thread] HTML Invoice Email dispatched to: " + userEmail);
            return new AsyncResult<>(true);

        } catch (Exception e) {
            System.err.println("🚨 [Async Mail Error] Failed to send real email: " + e.getMessage());
            e.printStackTrace();
            return new AsyncResult<>(false);
        }

    }

}
