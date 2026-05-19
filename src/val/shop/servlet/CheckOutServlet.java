package val.shop.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import val.shop.connection.DbCon;
import val.shop.dao.OrderDao;
import val.shop.dao.ProductDao;
import val.shop.model.Cart;
import val.shop.model.Order;
import val.shop.model.User;

@WebServlet("/cart-check-out")
public class CheckOutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        User auth = (User) session.getAttribute("auth");

        if (auth == null) {
            setFlash(session, "error", "Please login before checkout.");
            response.sendRedirect("login.jsp");
            return;
        }

        ArrayList<Cart> cartList = getCartList(session);
        if (cartList == null || cartList.isEmpty()) {
            setFlash(session, "error", "Your cart is empty. Add products before checkout.");
            response.sendRedirect("cart.jsp");
            return;
        }

        CheckoutForm form = readCheckoutForm(request, auth);
        String validationError = validateCheckoutForm(form);
        if (validationError != null) {
            setFlash(session, "error", validationError);
            response.sendRedirect("checkout.jsp");
            return;
        }

        try {
            ProductDao productDao = new ProductDao(DbCon.getConnection());
            OrderDao orderDao = new OrderDao(DbCon.getConnection());
            List<Cart> cartProducts = productDao.getCartProducts(cartList);

            if (cartProducts.isEmpty()) {
                setFlash(session, "error", "Cart products could not be found. Please refresh your cart.");
                response.sendRedirect("cart.jsp");
                return;
            }

            String orderDate = new SimpleDateFormat("yyyy-MM-dd").format(new Date());
            double subtotal = 0;
            for (Cart item : cartProducts) {
                subtotal += item.getPrice();
            }
            double deliveryCharge = "Express Delivery".equals(form.deliveryOption) ? 5.0 : 0.0;
            double grandTotal = subtotal + deliveryCharge;
            boolean allInserted = true;

            for (Cart item : cartProducts) {
                Order order = new Order();
                order.setId(item.getId());
                order.setUid(auth.getId());
                order.setQunatity(item.getQuantity());
                order.setDate(orderDate);
                order.setCustomerName(form.fullName);
                order.setPhone(form.phone);
                order.setEmail(form.email);
                order.setAddressLine1(form.addressLine1);
                order.setAddressLine2(form.addressLine2);
                order.setCity(form.city);
                order.setState(form.state);
                order.setPostalCode(form.postalCode);
                order.setCountry(form.country);
                order.setPaymentMethod(form.paymentMethod);
                order.setDeliveryOption(form.deliveryOption);
                order.setOrderNotes(form.orderNotes);
                order.setOrderStatus("Placed");
                order.setTotalAmount(grandTotal);

                if (!orderDao.insertOrder(order)) {
                    allInserted = false;
                    break;
                }
            }

            if (allInserted) {
                cartList.clear();
                session.removeAttribute("cart-list");
                setFlash(session, "success", "Order placed successfully. Your order status is Placed.");
                response.sendRedirect("orders.jsp");
                return;
            }

            setFlash(session, "error", "Unable to place order. Please try again.");
            response.sendRedirect("checkout.jsp");
        } catch (ClassNotFoundException | SQLException e) {
            System.err.println("Checkout error: " + e.getMessage());
            setFlash(session, "error", "Checkout is temporarily unavailable. Please try again.");
            response.sendRedirect("checkout.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("checkout.jsp");
    }

    @SuppressWarnings("unchecked")
    private ArrayList<Cart> getCartList(HttpSession session) {
        Object cart = session.getAttribute("cart-list");
        if (cart instanceof ArrayList<?>) {
            return (ArrayList<Cart>) cart;
        }
        return null;
    }

    private CheckoutForm readCheckoutForm(HttpServletRequest request, User auth) {
        CheckoutForm form = new CheckoutForm();
        form.fullName = clean(request.getParameter("full-name"));
        form.phone = clean(request.getParameter("phone"));
        form.email = auth.getEmail();
        form.addressLine1 = clean(request.getParameter("address-line1"));
        form.addressLine2 = clean(request.getParameter("address-line2"));
        form.city = clean(request.getParameter("city"));
        form.state = clean(request.getParameter("state"));
        form.postalCode = clean(request.getParameter("postal-code"));
        form.country = clean(request.getParameter("country"));
        form.paymentMethod = clean(request.getParameter("payment-method"));
        form.deliveryOption = clean(request.getParameter("delivery-option"));
        form.orderNotes = clean(request.getParameter("order-notes"));
        return form;
    }

    private String validateCheckoutForm(CheckoutForm form) {
        if (form.fullName.length() < 3) {
            return "Please enter a valid full name.";
        }
        if (!form.phone.matches("^[0-9+\\- ]{7,15}$")) {
            return "Please enter a valid phone number.";
        }
        if (form.addressLine1.isEmpty() || form.city.isEmpty() || form.state.isEmpty()
                || form.postalCode.isEmpty() || form.country.isEmpty()) {
            return "Please fill all required delivery address fields.";
        }
        if (!isAllowed(form.paymentMethod, "Cash on Delivery", "UPI", "Debit/Credit Card")) {
            return "Please select a valid payment method.";
        }
        if (!isAllowed(form.deliveryOption, "Standard Delivery", "Express Delivery")) {
            return "Please select a valid delivery option.";
        }
        return null;
    }

    private boolean isAllowed(String value, String... allowedValues) {
        for (String allowed : allowedValues) {
            if (allowed.equals(value)) {
                return true;
            }
        }
        return false;
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }

    private void setFlash(HttpSession session, String type, String message) {
        session.setAttribute("flashType", type);
        session.setAttribute("flashMessage", message);
    }

    private static class CheckoutForm {
        private String fullName;
        private String phone;
        private String email;
        private String addressLine1;
        private String addressLine2;
        private String city;
        private String state;
        private String postalCode;
        private String country;
        private String paymentMethod;
        private String deliveryOption;
        private String orderNotes;
    }
}
