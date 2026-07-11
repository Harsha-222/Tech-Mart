package lk.techmart.bean;

import javax.naming.InitialContext;
import javax.naming.NamingException;
import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;

public class DatabaseConnection {

    private static DataSource dataSource = null;

    static{
        try {
            InitialContext context = new InitialContext();
            dataSource = (DataSource) context.lookup("java:app/jdbc/techmartDS");
        } catch (NamingException e) {
            System.err.println("DataSource එක සොයාගත නොහැක: " + e.getMessage());
        }
    }

    public static Connection getConnection() throws SQLException{
        if (dataSource == null){
            throw new SQLException("DataSource එක සක්‍රීය වී නැත.");
        }
        return dataSource.getConnection();
    }

}
