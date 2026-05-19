<%@page import="val.shop.connection.DbCon"%>
<%@page import="val.shop.dao.ProductDao"%>
<%@page import="val.shop.model.Cart"%>
<%@page import="val.shop.model.User"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
User auth = (User) session.getAttribute("auth");
if (auth == null) {
    session.setAttribute("flashType", "error");
    session.setAttribute("flashMessage", "Please login before checkout.");
    response.sendRedirect("login.jsp");
    return;
}
DecimalFormat dcf = new DecimalFormat("0.00");
ArrayList<Cart> cartList = (ArrayList<Cart>) session.getAttribute("cart-list");
List<Cart> cartProducts = new ArrayList<Cart>();
double subtotal = 0;
if (cartList != null && !cartList.isEmpty()) {
    ProductDao productDao = new ProductDao(DbCon.getConnection());
    cartProducts = productDao.getCartProducts(cartList);
    subtotal = productDao.getTotalCartPrice(cartList);
}
if (cartProducts.isEmpty()) {
    session.setAttribute("flashType", "error");
    session.setAttribute("flashMessage", "Your cart is empty. Add products before checkout.");
    response.sendRedirect("cart.jsp");
    return;
}
%>
<!DOCTYPE html>
<html>
<head>
<%@include file="/includes/head.jsp"%>
<title>Checkout | StyleMart</title>
</head>
<body>
    <%@include file="/includes/navbar.jsp"%>
    <%@include file="/includes/alerts.jsp"%>

    <main class="page-section">
        <div class="container">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4">
                <div>
                    <h2 class="section-title mb-1">Checkout</h2>
                    <p class="section-muted mb-0">Add delivery details and place your order securely.</p>
                </div>
                <a href="cart.jsp" class="btn btn-outline-primary mt-3 mt-md-0"><i class="fas fa-arrow-left mr-1"></i> Back to Cart</a>
            </div>

            <form action="cart-check-out" method="post">
                <div class="row">
                    <div class="col-lg-7 mb-4 mb-lg-0">
                        <div class="checkout-card p-4 mb-4">
                            <h4 class="font-weight-bold mb-3">Delivery Information</h4>
                            <div class="form-row">
                                <div class="form-group col-md-6">
                                    <label for="fullName">Full name</label>
                                    <input type="text" id="fullName" name="full-name" class="form-control" value="<%=auth.getName()%>" required>
                                </div>
                                <div class="form-group col-md-6">
                                    <label for="phone">Phone number</label>
                                    <input type="tel" id="phone" name="phone" class="form-control" placeholder="9876543210" required>
                                </div>
                            </div>
                            <div class="form-group">
                                <label for="email">Email</label>
                                <input type="email" id="email" class="form-control" value="<%=auth.getEmail()%>" readonly>
                            </div>
                            <div class="form-group">
                                <label for="addressLine1">Address line 1</label>
                                <input type="text" id="addressLine1" name="address-line1" class="form-control" placeholder="House number, street, area" required>
                            </div>
                            <div class="form-group">
                                <label for="addressLine2">Address line 2 <span class="section-muted">(optional)</span></label>
                                <input type="text" id="addressLine2" name="address-line2" class="form-control" placeholder="Apartment, landmark, company">
                            </div>
                            <div class="form-row">
                                <div class="form-group col-md-6">
                                    <label for="city">City</label>
                                    <input type="text" id="city" name="city" class="form-control" required>
                                </div>
                                <div class="form-group col-md-6">
                                    <label for="state">State</label>
                                    <input type="text" id="state" name="state" class="form-control" required>
                                </div>
                            </div>
                            <div class="form-row">
                                <div class="form-group col-md-6">
                                    <label for="postalCode">Postal code</label>
                                    <input type="text" id="postalCode" name="postal-code" class="form-control" required>
                                </div>
                                <div class="form-group col-md-6">
                                    <label for="country">Country</label>
                                    <input type="text" id="country" name="country" class="form-control" value="India" required>
                                </div>
                            </div>
                        </div>

                        <div class="checkout-card p-4">
                            <h4 class="font-weight-bold mb-3">Payment & Delivery</h4>
                            <div class="form-row">
                                <div class="form-group col-md-6">
                                    <label for="paymentMethod">Payment method</label>
                                    <select id="paymentMethod" name="payment-method" class="custom-select" required>
                                        <option value="Cash on Delivery">Cash on Delivery</option>
                                        <option value="UPI">UPI</option>
                                        <option value="Debit/Credit Card">Debit/Credit Card</option>
                                    </select>
                                </div>
                                <div class="form-group col-md-6">
                                    <label for="deliveryOption">Delivery option</label>
                                    <select id="deliveryOption" name="delivery-option" class="custom-select" required>
                                        <option value="Standard Delivery">Standard Delivery</option>
                                        <option value="Express Delivery">Express Delivery</option>
                                    </select>
                                </div>
                            </div>
                            <div class="form-group mb-0">
                                <label for="orderNotes">Order notes <span class="section-muted">(optional)</span></label>
                                <textarea id="orderNotes" name="order-notes" class="form-control" rows="3" placeholder="Any delivery instructions?"></textarea>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-5">
                        <div class="checkout-card p-4 sticky-top" style="top: 90px;">
                            <h4 class="font-weight-bold mb-3">Cart Summary</h4>
                            <% for (Cart item : cartProducts) { %>
                            <div class="d-flex align-items-center mb-3 pb-3 border-bottom">
                                <img class="cart-img mr-3" src="product-image/<%=item.getImage()%>" alt="<%=item.getName()%>"
                                    onerror="this.onerror=null;this.src='product-image/arrival.jpg';">
                                <div class="flex-grow-1">
                                    <strong><%=item.getName()%></strong>
                                    <div class="section-muted small">Qty: <%=item.getQuantity()%> × $<%=dcf.format(item.getPrice() / item.getQuantity())%></div>
                                </div>
                                <strong>$<%=dcf.format(item.getPrice())%></strong>
                            </div>
                            <% } %>
                            <div id="cartSubtotal" class="summary-line" data-subtotal="<%=dcf.format(subtotal)%>">
                                <span>Subtotal</span>
                                <span>$<%=dcf.format(subtotal)%></span>
                            </div>
                            <div class="summary-line">
                                <span>Delivery charge</span>
                                <span id="deliveryCharge">$0.00</span>
                            </div>
                            <div class="summary-total">
                                <span>Grand total</span>
                                <span id="grandTotal">$<%=dcf.format(subtotal)%></span>
                            </div>
                            <button type="submit" class="btn btn-primary btn-block btn-lg mt-4">
                                <i class="fas fa-lock mr-1"></i> Place Order
                            </button>
                        </div>
                    </div>
                </div>
            </form>
        </div>
    </main>

    <%@include file="/includes/footer.jsp"%>
</body>
</html>
