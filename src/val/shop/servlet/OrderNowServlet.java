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
import val.shop.model.User;

@WebServlet("/order-now")
public class OrderNowServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User auth = (User) session.getAttribute("auth");
        if (auth == null) {
            setFlash(session, "error", "Please login before buying a product.");
            response.sendRedirect("login.jsp");
            return;
        }

        int productId = parsePositiveInt(request.getParameter("id"));
        int quantity = parsePositiveInt(request.getParameter("quantity"));
        if (productId <= 0) {
            setFlash(session, "error", "Invalid product selected.");
            response.sendRedirect("index.jsp");
            return;
        }
        if (quantity <= 0) {
            quantity = 1;
        }

        ArrayList<Cart> cartList = getOrCreateCartList(session);
        boolean found = false;
        for (Cart item : cartList) {
            if (item.getId() == productId) {
                item.setQuantity(item.getQuantity() + quantity);
                found = true;
                break;
            }
        }

        if (!found) {
            Cart cart = new Cart();
            cart.setId(productId);
            cart.setQuantity(quantity);
            cartList.add(cart);
        }

        session.setAttribute("cart-list", cartList);
        response.sendRedirect("checkout.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("index.jsp");
    }

    @SuppressWarnings("unchecked")
    private ArrayList<Cart> getOrCreateCartList(HttpSession session) {
        Object existingCart = session.getAttribute("cart-list");
        if (existingCart instanceof ArrayList<?>) {
            return (ArrayList<Cart>) existingCart;
        }
        return new ArrayList<>();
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
