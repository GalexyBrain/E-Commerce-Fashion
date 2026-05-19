package val.shop.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import val.shop.model.Cart;
import val.shop.model.Product;

public class ProductDao {
    private final Connection con;

    public ProductDao(Connection con) {
        this.con = con;
    }

    public List<Product> getAllProducts() {
        List<Product> products = new ArrayList<>();
        String query = "SELECT id, name, category, price, image FROM products ORDER BY id";
        try (PreparedStatement pst = this.con.prepareStatement(query); ResultSet rs = pst.executeQuery()) {
            while (rs.next()) {
                products.add(mapProduct(rs));
            }
        } catch (SQLException e) {
            System.err.println("Unable to load products: " + e.getMessage());
        }
        return products;
    }

    public Product getSingleProduct(int id) {
        String query = "SELECT id, name, category, price, image FROM products WHERE id=?";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            pst.setInt(1, id);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    return mapProduct(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Unable to load product: " + e.getMessage());
        }
        return null;
    }

    public double getTotalCartPrice(ArrayList<Cart> cartList) {
        double total = 0;
        if (cartList == null || cartList.isEmpty()) {
            return total;
        }

        String query = "SELECT price FROM products WHERE id=?";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            for (Cart item : cartList) {
                pst.setInt(1, item.getId());
                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) {
                        total += rs.getDouble("price") * item.getQuantity();
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Unable to calculate cart total: " + e.getMessage());
        }
        return total;
    }

    public List<Cart> getCartProducts(ArrayList<Cart> cartList) {
        List<Cart> products = new ArrayList<>();
        if (cartList == null || cartList.isEmpty()) {
            return products;
        }

        String query = "SELECT id, name, category, price, image FROM products WHERE id=?";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            for (Cart item : cartList) {
                pst.setInt(1, item.getId());
                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) {
                        Cart row = new Cart();
                        row.setId(rs.getInt("id"));
                        row.setName(rs.getString("name"));
                        row.setCategory(rs.getString("category"));
                        row.setPrice(rs.getDouble("price") * item.getQuantity());
                        row.setImage(rs.getString("image"));
                        row.setQuantity(item.getQuantity());
                        products.add(row);
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Unable to load cart products: " + e.getMessage());
        }
        return products;
    }

    private Product mapProduct(ResultSet rs) throws SQLException {
        Product product = new Product();
        product.setId(rs.getInt("id"));
        product.setName(rs.getString("name"));
        product.setCategory(rs.getString("category"));
        product.setPrice(rs.getDouble("price"));
        product.setImage(rs.getString("image"));
        return product;
    }
}
