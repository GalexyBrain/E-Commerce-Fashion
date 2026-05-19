package val.shop.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import val.shop.model.Order;
import val.shop.model.Product;

public class OrderDao {
    private final Connection con;

    public OrderDao(Connection con) {
        this.con = con;
    }

    public boolean insertOrder(Order model) {
        String query = "INSERT INTO orders "
                + "(p_id, u_id, o_quantity, o_date, customer_name, phone, email, address_line1, address_line2, city, state, postal_code, country, payment_method, delivery_option, order_notes, order_status, total_amount) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            pst.setInt(1, model.getId());
            pst.setInt(2, model.getUid());
            pst.setInt(3, model.getQunatity());
            pst.setString(4, model.getDate());
            pst.setString(5, model.getCustomerName());
            pst.setString(6, model.getPhone());
            pst.setString(7, model.getEmail());
            pst.setString(8, model.getAddressLine1());
            pst.setString(9, model.getAddressLine2());
            pst.setString(10, model.getCity());
            pst.setString(11, model.getState());
            pst.setString(12, model.getPostalCode());
            pst.setString(13, model.getCountry());
            pst.setString(14, model.getPaymentMethod());
            pst.setString(15, model.getDeliveryOption());
            pst.setString(16, model.getOrderNotes());
            pst.setString(17, model.getOrderStatus() == null || model.getOrderStatus().trim().isEmpty() ? "Placed" : model.getOrderStatus());
            pst.setDouble(18, model.getTotalAmount());
            return pst.executeUpdate() == 1;
        } catch (SQLException e) {
            System.err.println("Unable to insert order: " + e.getMessage());
            return false;
        }
    }

    public List<Order> userOrders(int userId) {
        List<Order> orders = new ArrayList<>();
        String query = "SELECT o.*, p.name, p.category, p.price, p.image "
                + "FROM orders o INNER JOIN products p ON o.p_id = p.id "
                + "WHERE o.u_id=? ORDER BY o.o_id DESC";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            pst.setInt(1, userId);
            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    Order order = new Order();
                    order.setOrderId(rs.getInt("o_id"));
                    order.setId(rs.getInt("p_id"));
                    order.setUid(rs.getInt("u_id"));
                    order.setName(rs.getString("name"));
                    order.setCategory(rs.getString("category"));
                    order.setImage(rs.getString("image"));
                    order.setQunatity(rs.getInt("o_quantity"));
                    order.setPrice(rs.getDouble("price") * rs.getInt("o_quantity"));
                    order.setDate(rs.getString("o_date"));
                    order.setCustomerName(rs.getString("customer_name"));
                    order.setPhone(rs.getString("phone"));
                    order.setEmail(rs.getString("email"));
                    order.setAddressLine1(rs.getString("address_line1"));
                    order.setAddressLine2(rs.getString("address_line2"));
                    order.setCity(rs.getString("city"));
                    order.setState(rs.getString("state"));
                    order.setPostalCode(rs.getString("postal_code"));
                    order.setCountry(rs.getString("country"));
                    order.setPaymentMethod(rs.getString("payment_method"));
                    order.setDeliveryOption(rs.getString("delivery_option"));
                    order.setOrderNotes(rs.getString("order_notes"));
                    order.setOrderStatus(rs.getString("order_status"));
                    order.setTotalAmount(rs.getDouble("total_amount"));
                    orders.add(order);
                }
            }
        } catch (SQLException e) {
            System.err.println("Unable to load orders: " + e.getMessage());
        }
        return orders;
    }

    public void cancelOrder(int orderId, int userId) {
        String query = "UPDATE orders SET order_status='Cancelled' WHERE o_id=? AND u_id=?";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            pst.setInt(1, orderId);
            pst.setInt(2, userId);
            pst.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Unable to cancel order: " + e.getMessage());
        }
    }

    public void cancelOrder(int orderId) {
        String query = "UPDATE orders SET order_status='Cancelled' WHERE o_id=?";
        try (PreparedStatement pst = this.con.prepareStatement(query)) {
            pst.setInt(1, orderId);
            pst.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Unable to cancel order: " + e.getMessage());
        }
    }

    public boolean insertOrderWithProduct(Order order, Product product) {
        if (order == null || product == null) {
            return false;
        }
        order.setId(product.getId());
        order.setTotalAmount(product.getPrice() * order.getQunatity());
        return insertOrder(order);
    }
}
