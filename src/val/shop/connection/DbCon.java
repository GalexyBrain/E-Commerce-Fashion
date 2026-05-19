package val.shop.connection;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DbCon {
    private static final String JDBC_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DEFAULT_DB_URL = "jdbc:mysql://localhost:3306/ecartdb?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String DEFAULT_DB_USER = "root";
    private static final String DEFAULT_DB_PASSWORD = "Val@123ent456";

    private static Connection connection = null;

    private DbCon() {
    }

    public static Connection getConnection() throws ClassNotFoundException, SQLException {
        if (connection == null || connection.isClosed()) {
            Class.forName(JDBC_DRIVER);
            connection = DriverManager.getConnection(getDbUrl(), getDbUser(), getDbPassword());
        }
        return connection;
    }

    private static String getDbUrl() {
        return readConfig("ESHOP_DB_URL", "eshop.db.url", DEFAULT_DB_URL);
    }

    private static String getDbUser() {
        return readConfig("ESHOP_DB_USER", "eshop.db.user", DEFAULT_DB_USER);
    }

    private static String getDbPassword() {
        return readConfig("ESHOP_DB_PASSWORD", "eshop.db.password", DEFAULT_DB_PASSWORD);
    }

    private static String readConfig(String environmentKey, String propertyKey, String defaultValue) {
        String value = System.getenv(environmentKey);
        if (value == null || value.trim().isEmpty()) {
            value = System.getProperty(propertyKey);
        }
        return (value == null || value.trim().isEmpty()) ? defaultValue : value.trim();
    }
}
