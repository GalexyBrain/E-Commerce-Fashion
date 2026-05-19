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

@WebServlet(name = "AddToCartServlet", urlPatterns = "/add-to-cart")
public class AddToCartServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int productId = parsePositiveInt(request.getParameter("id"));
        if (productId <= 0) {
            setFlash(session, "error", "Invalid product selected.");
            response.sendRedirect("index.jsp");
            return;
        }

        ArrayList<Cart> cartList = getOrCreateCartList(session);
        for (Cart cartItem : cartList) {
            if (cartItem.getId() == productId) {
                setFlash(session, "info", "This product is already in your cart.");
                response.sendRedirect("cart.jsp");
                return;
            }
        }

        Cart cart = new Cart();
        cart.setId(productId);
        cart.setQuantity(1);
        cartList.add(cart);
        session.setAttribute("cart-list", cartList);
        setFlash(session, "success", "Product added to cart.");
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
