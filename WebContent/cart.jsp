<%@page import="val.shop.connection.DbCon"%>
<%@page import="val.shop.dao.ProductDao"%>
<%@page import="val.shop.model.Cart"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
DecimalFormat dcf = new DecimalFormat("0.00");
ArrayList<Cart> cartList = (ArrayList<Cart>) session.getAttribute("cart-list");
List<Cart> cartProducts = new ArrayList<Cart>();
double total = 0;
if (cartList != null && !cartList.isEmpty()) {
    ProductDao productDao = new ProductDao(DbCon.getConnection());
    cartProducts = productDao.getCartProducts(cartList);
    total = productDao.getTotalCartPrice(cartList);
}
%>
<!DOCTYPE html>
<html>
<head>
<%@include file="/includes/head.jsp"%>
<title>Cart | StyleMart</title>
</head>
<body>
    <%@include file="/includes/navbar.jsp"%>
    <%@include file="/includes/alerts.jsp"%>

    <main class="page-section">
        <div class="container">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4">
                <div>
                    <h2 class="section-title mb-1">Shopping Cart</h2>
                    <p class="section-muted mb-0">Review products, adjust quantity, and continue to checkout.</p>
                </div>
                <a href="index.jsp" class="btn btn-outline-primary mt-3 mt-md-0"><i class="fas fa-arrow-left mr-1"></i> Continue Shopping</a>
            </div>

            <% if (cartProducts == null || cartProducts.isEmpty()) { %>
            <div class="empty-state">
                <i class="fas fa-shopping-cart mb-3"></i>
                <h4>Your cart is empty</h4>
                <p class="section-muted">Add some products from the homepage before checkout.</p>
                <a href="index.jsp" class="btn btn-primary px-4">Shop Now</a>
            </div>
            <% } else { %>
            <div class="row">
                <div class="col-lg-8 mb-4 mb-lg-0">
                    <div class="cart-card p-3 p-md-4">
                        <div class="table-responsive">
                            <table class="table table-modern table-responsive-stack">
                                <thead>
                                    <tr>
                                        <th>Product</th>
                                        <th>Price</th>
                                        <th>Quantity</th>
                                        <th>Subtotal</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Cart item : cartProducts) { %>
                                    <tr>
                                        <td>
                                            <div class="cart-product">
                                                <img class="cart-img" src="product-image/<%=item.getImage()%>" alt="<%=item.getName()%>"
                                                    onerror="this.onerror=null;this.src='product-image/arrival.jpg';">
                                                <div>
                                                    <strong><%=item.getName()%></strong>
                                                    <div class="section-muted small"><%=item.getCategory()%></div>
                                                </div>
                                            </div>
                                        </td>
                                        <td>$<%=dcf.format(item.getPrice() / item.getQuantity())%></td>
                                        <td>
                                            <div class="quantity-control">
                                                <a href="quantity-inc-dec?action=dec&id=<%=item.getId()%>" aria-label="Decrease quantity"><i class="fas fa-minus"></i></a>
                                                <span><%=item.getQuantity()%></span>
                                                <a href="quantity-inc-dec?action=inc&id=<%=item.getId()%>" aria-label="Increase quantity"><i class="fas fa-plus"></i></a>
                                            </div>
                                        </td>
                                        <td><strong>$<%=dcf.format(item.getPrice())%></strong></td>
                                        <td>
                                            <a href="remove-from-cart?id=<%=item.getId()%>" class="btn btn-sm btn-outline-danger">
                                                <i class="fas fa-trash-alt mr-1"></i> Remove
                                            </a>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
                <div class="col-lg-4">
                    <div class="checkout-card p-4 sticky-top" style="top: 90px;">
                        <h4 class="font-weight-bold mb-4">Order Summary</h4>
                        <div class="summary-line">
                            <span>Subtotal</span>
                            <span>$<%=dcf.format(total)%></span>
                        </div>
                        <div class="summary-line">
                            <span>Delivery</span>
                            <span>Calculated at checkout</span>
                        </div>
                        <div class="summary-total">
                            <span>Total</span>
                            <span>$<%=dcf.format(total)%></span>
                        </div>
                        <a href="checkout.jsp" class="btn btn-primary btn-block btn-lg mt-4">
                            Proceed to Checkout <i class="fas fa-arrow-right ml-1"></i>
                        </a>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
    </main>

    <%@include file="/includes/footer.jsp"%>
</body>
</html>
