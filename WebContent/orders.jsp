<%@page import="val.shop.connection.DbCon"%>
<%@page import="val.shop.dao.OrderDao"%>
<%@page import="val.shop.model.Order"%>
<%@page import="val.shop.model.User"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
User auth = (User) session.getAttribute("auth");
if (auth == null) {
    session.setAttribute("flashType", "error");
    session.setAttribute("flashMessage", "Please login to view your orders.");
    response.sendRedirect("login.jsp");
    return;
}
DecimalFormat dcf = new DecimalFormat("0.00");
OrderDao orderDao = new OrderDao(DbCon.getConnection());
List<Order> orders = orderDao.userOrders(auth.getId());
%>
<!DOCTYPE html>
<html>
<head>
<%@include file="/includes/head.jsp"%>
<title>Orders | StyleMart</title>
</head>
<body>
    <%@include file="/includes/navbar.jsp"%>
    <%@include file="/includes/alerts.jsp"%>

    <main class="page-section">
        <div class="container">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4">
                <div>
                    <h2 class="section-title mb-1">My Orders</h2>
                    <p class="section-muted mb-0">Track order status, delivery details, and payment method.</p>
                </div>
                <a href="index.jsp" class="btn btn-outline-primary mt-3 mt-md-0"><i class="fas fa-store mr-1"></i> Shop More</a>
            </div>

            <% if (orders == null || orders.isEmpty()) { %>
            <div class="empty-state">
                <i class="fas fa-clipboard-list mb-3"></i>
                <h4>No orders yet</h4>
                <p class="section-muted">Place an order from your cart and it will appear here.</p>
                <a href="index.jsp" class="btn btn-primary px-4">Start Shopping</a>
            </div>
            <% } else { %>
            <div class="row">
                <% for (Order order : orders) {
                    String status = order.getOrderStatus() == null ? "Placed" : order.getOrderStatus();
                    boolean cancelled = "Cancelled".equalsIgnoreCase(status);
                    String statusClass = cancelled ? "status-cancelled" : "status-placed";
                    String addressSummary = order.getAddressLine1() + ", " + order.getCity() + ", " + order.getState() + " - " + order.getPostalCode();
                %>
                <div class="col-lg-6 mb-4">
                    <div class="order-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-start mb-3">
                            <div>
                                <span class="status-badge <%=statusClass%>"><%=status%></span>
                                <div class="section-muted small mt-2">Order #<%=order.getOrderId()%> · <%=order.getDate()%></div>
                            </div>
                            <strong class="price-text">$<%=dcf.format(order.getTotalAmount())%></strong>
                        </div>

                        <div class="d-flex align-items-center mb-3">
                            <img class="order-img mr-3" src="product-image/<%=order.getImage()%>" alt="<%=order.getName()%>"
                                onerror="this.onerror=null;this.src='product-image/arrival.jpg';">
                            <div>
                                <h5 class="mb-1"><%=order.getName()%></h5>
                                <div class="section-muted small"><%=order.getCategory()%> · Qty: <%=order.getQunatity()%></div>
                                <div class="font-weight-bold mt-1">Item subtotal: $<%=dcf.format(order.getPrice())%></div>
                            </div>
                        </div>

                        <div class="border-top pt-3">
                            <div class="summary-line"><span>Payment</span><strong><%=order.getPaymentMethod()%></strong></div>
                            <div class="summary-line"><span>Delivery</span><strong><%=order.getDeliveryOption()%></strong></div>
                            <div class="mb-2"><strong>Ship to:</strong> <span class="section-muted"><%=addressSummary%></span></div>
                            <% if (order.getOrderNotes() != null && !order.getOrderNotes().trim().isEmpty()) { %>
                            <div class="mb-3"><strong>Notes:</strong> <span class="section-muted"><%=order.getOrderNotes()%></span></div>
                            <% } %>
                        </div>

                        <% if (!cancelled) { %>
                        <form action="cancel-order" method="post" class="mt-3 mb-0">
                            <input type="hidden" name="id" value="<%=order.getOrderId()%>">
                            <button type="submit" class="btn btn-outline-danger btn-sm" onclick="return confirm('Cancel this order?');">
                                <i class="fas fa-times-circle mr-1"></i> Cancel Order
                            </button>
                        </form>
                        <% } %>
                    </div>
                </div>
                <% } %>
            </div>
            <% } %>
        </div>
    </main>

    <%@include file="/includes/footer.jsp"%>
</body>
</html>
