package lk.techmart.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.techmart.bean.DatabaseConnection;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;

@WebServlet("/test-db")
public class TestConnectionServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<html><body style='font-family:sans-serif; padding:20px;'>");
        out.println("<h2>Tech-Mart Database Connection Test</h2>");

        try(Connection connection = DatabaseConnection.getConnection()){
            if (connection != null && !connection.isClosed()){
                out.println("<h3 style='color:green;'>🎉 සාර්ථකයි! DatabaseConnection ක්ලාස් එක හරහා Payara සර්වර් එකෙන් ඩේටාබේස් එක කනෙක්ට් වුණා!</h3>");
                out.println("<p><b>Database Version:</b> " + connection.getMetaData().getDatabaseProductVersion() + "</p>");
            }
        }catch (Exception e) {
            out.println("<h3 style='color:red;'>🚨 අසාර්ථකයි! කනෙක්ෂන් එකේ දෝෂයක් තියෙනවා.</h3>");
            out.println("<p style='color:gray;'><b>Error Message:</b> " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
        out.println("</body></html>");
    }
}
