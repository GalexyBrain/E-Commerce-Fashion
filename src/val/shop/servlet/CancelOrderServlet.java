package val.shop.servlet;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import val.shop.connection.DbCon;
import val.shop.dao.OrderDao;
import val.shop.model.User;

@WebServlet("/cancel-order")
public class CancelOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User auth = (User) session.getAttribute("auth");
        if (auth == null) {
            setFlash(session, "error", "Please login to manage orders.");
            response.sendRedirect("login.jsp");
            return;
        }

        int orderId = parsePositiveInt(request.getParameter("id"));
        if (orderId <= 0) {
            setFlash(session, "error", "Invalid order selected.");
            response.sendRedirect("orders.jsp");
            return;
        }

        try {
            OrderDao orderDao = new OrderDao(DbCon.getConnection());
            orderDao.cancelOrder(orderId, auth.getId());
            setFlash(session, "success", "Order cancelled successfully.");
        } catch (ClassNotFoundException | SQLException e) {
            System.err.println("Cancel order error: " + e.getMessage());
            setFlash(session, "error", "Unable to cancel order. Please try again.");
        }
        response.sendRedirect("orders.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("orders.jsp");
    }

    private int parsePositiveInt(String value) {
        try {
            int parsed = Integer.parseInt(value);
            return parsed > 0 ? parsed : -1;
        } catch (NumberFormatException ex) {
            return -1;
        }
    }

    private void setFlash(HttpSession session, String type, String message) {
        session.setAttribute("flashType", type);
        session.setAttribute("flashMessage", message);
    }
}
