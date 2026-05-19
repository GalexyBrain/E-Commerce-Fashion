package val.shop.servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Iterator;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import val.shop.model.Cart;

@WebServlet("/remove-from-cart")
public class RemoveFromCartServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int productId = parsePositiveInt(request.getParameter("id"));
        ArrayList<Cart> cartList = getCartList(session);

        if (productId > 0 && cartList != null) {
            Iterator<Cart> iterator = cartList.iterator();
            while (iterator.hasNext()) {
                if (iterator.next().getId() == productId) {
                    iterator.remove();
                    setFlash(session, "success", "Product removed from cart.");
                    break;
                }
            }
            if (cartList.isEmpty()) {
                session.removeAttribute("cart-list");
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

    private void setFlash(HttpSession session, String type, String message) {
        session.setAttribute("flashType", type);
        session.setAttribute("flashMessage", message);
    }
}
