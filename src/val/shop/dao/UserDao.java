package val.shop.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import val.shop.model.User;
import val.shop.util.PasswordUtil;

public class UserDao {
    private final Connection con;

    public UserDao(Connection con) {
        this.con = con;
    }

    public User userLogin(String email, String password) {
        String query = "SELECT id, name, email, password FROM users WHERE email=?";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            pst.setString(1, normalizeEmail(email));
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next() && PasswordUtil.verifyPassword(password, rs.getString("password"))) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setName(rs.getString("name"));
                    user.setEmail(rs.getString("email"));
                    return user;
                }
            }
        } catch (SQLException e) {
            System.err.println("Login failed: " + e.getMessage());
        }
        return null;
    }

    public boolean emailExists(String email) {
        String query = "SELECT id FROM users WHERE email=? LIMIT 1";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            pst.setString(1, normalizeEmail(email));
            try (ResultSet rs = pst.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("Email check failed: " + e.getMessage());
            return true;
        }
    }

    public boolean registerUser(User user) {
        String query = "INSERT INTO users (name, email, password) VALUES (?, ?, ?)";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            pst.setString(1, clean(user.getName()));
            pst.setString(2, normalizeEmail(user.getEmail()));
            pst.setString(3, PasswordUtil.hashPassword(user.getPassword()));
            return pst.executeUpdate() == 1;
        } catch (SQLException e) {
            System.err.println("Registration failed: " + e.getMessage());
            return false;
        }
    }

    private String normalizeEmail(String email) {
        return email == null ? "" : email.trim().toLowerCase();
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }
}
