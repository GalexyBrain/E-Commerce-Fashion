package val.shop.servlet;

import java.io.IOException;
import java.util.ArrayList;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import val.shop.model.Cart;

@WebServlet("/quantity-inc-dec")
public class QuantityIncDecServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        int id = parsePositiveInt(request.getParameter("id"));
        ArrayList<Cart> cartList = getCartList(session);

        if (id <= 0 || action == null || cartList == null || cartList.isEmpty()) {
            response.sendRedirect("cart.jsp");
            return;
        }

        for (Cart cart : cartList) {
            if (cart.getId() == id) {
                if ("inc".equals(action)) {
                    cart.setQuantity(cart.getQuantity() + 1);
                } else if ("dec".equals(action) && cart.getQuantity() > 1) {
                    cart.setQuantity(cart.getQuantity() - 1);
                }
                break;
            }
        }

        response.sendRedirect("cart.jsp");
    }

    @SuppressWarnings("unchecked")
    private ArrayList<Cart> getCartList(HttpSession session) {
        Object cart = session.getAttribute("cart-list");
        if (cart instanceof ArrayList<?>) {
            return (ArrayList<Cart>) cart;
        }
        return null;
    }

    private int parsePositiveInt(String value) {
        try {
            int parsed = Integer.parseInt(value);
            return parsed > 0 ? parsed : -1;
        } catch (NumberFormatException ex) {
            return -1;
        }
    }
}
