<%@page import="val.shop.model.User"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
User auth = (User) session.getAttribute("auth");
if (auth != null) {
    response.sendRedirect("index.jsp");
    return;
}
%>
<!DOCTYPE html>
<html>
<head>
<%@include file="/includes/head.jsp"%>
<title>Login | StyleMart</title>
</head>
<body>
    <%@include file="/includes/navbar.jsp"%>
    <%@include file="/includes/alerts.jsp"%>

    <main class="auth-page">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-lg-9">
                    <div class="auth-card row no-gutters">
                        <div class="col-md-5 auth-side d-flex flex-column justify-content-center">
                            <h2 class="font-weight-bold mb-3">Welcome back!</h2>
                            <p class="mb-4">Login to continue shopping, checkout faster, and track your orders.</p>
                            <div><i class="fas fa-shipping-fast mr-2"></i> Faster checkout</div>
                            <div class="mt-2"><i class="fas fa-history mr-2"></i> Order history</div>
                            <div class="mt-2"><i class="fas fa-lock mr-2"></i> Session-based access</div>
                        </div>
                        <div class="col-md-7 p-4 p-md-5 bg-white">
                            <h3 class="section-title mb-1">User Login</h3>
                            <p class="section-muted mb-4">Enter your account details to continue.</p>
                            <form action="user-login" method="post" novalidate>
                                <div class="form-group">
                                    <label for="loginEmail">Email address</label>
                                    <input type="email" id="loginEmail" name="login-email" class="form-control" placeholder="example@mail.com" required>
                                </div>
                                <div class="form-group">
                                    <label for="loginPassword">Password</label>
                                    <input type="password" id="loginPassword" name="login-password" class="form-control" placeholder="Enter password" required>
                                </div>
                                <button type="submit" class="btn btn-primary btn-block btn-lg">Login</button>
                            </form>
                            <p class="text-center mt-4 mb-0 section-muted">
                                New to StyleMart? <a href="register.jsp" class="font-weight-bold">Create an account</a>
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <%@include file="/includes/footer.jsp"%>
</body>
</html>
