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
<title>Register | StyleMart</title>
</head>
<body>
    <%@include file="/includes/navbar.jsp"%>
    <%@include file="/includes/alerts.jsp"%>

    <main class="auth-page">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-lg-10">
                    <div class="auth-card row no-gutters">
                        <div class="col-md-5 auth-side d-flex flex-column justify-content-center">
                            <h2 class="font-weight-bold mb-3">Join StyleMart</h2>
                            <p class="mb-4">Create an account and experience the upgraded JSP/Servlet checkout flow.</p>
                            <div><i class="fas fa-user-plus mr-2"></i> Quick registration</div>
                            <div class="mt-2"><i class="fas fa-cart-arrow-down mr-2"></i> Save your cart session</div>
                            <div class="mt-2"><i class="fas fa-map-marker-alt mr-2"></i> Add address during checkout</div>
                        </div>
                        <div class="col-md-7 p-4 p-md-5 bg-white">
                            <h3 class="section-title mb-1">Create Account</h3>
                            <p class="section-muted mb-4">All fields are required.</p>
                            <form action="user-register" method="post" onsubmit="return validateRegisterForm();" novalidate>
                                <div class="form-group">
                                    <label for="fullName">Full name</label>
                                    <input type="text" id="fullName" name="full-name" class="form-control" placeholder="Your full name" minlength="3" required>
                                </div>
                                <div class="form-group">
                                    <label for="email">Email address</label>
                                    <input type="email" id="email" name="email" class="form-control" placeholder="example@mail.com" required>
                                </div>
                                <div class="form-row">
                                    <div class="form-group col-md-6">
                                        <label for="password">Password</label>
                                        <input type="password" id="password" name="password" class="form-control" placeholder="Minimum 6 characters" minlength="6" required>
                                    </div>
                                    <div class="form-group col-md-6">
                                        <label for="confirmPassword">Confirm password</label>
                                        <input type="password" id="confirmPassword" name="confirm-password" class="form-control" placeholder="Re-enter password" minlength="6" required>
                                    </div>
                                </div>
                                <small id="registerError" class="text-danger d-block mb-3"></small>
                                <button type="submit" class="btn btn-primary btn-block btn-lg">Register</button>
                            </form>
                            <p class="text-center mt-4 mb-0 section-muted">
                                Already have an account? <a href="login.jsp" class="font-weight-bold">Login here</a>
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <script>
        function validateRegisterForm() {
            var fullName = document.getElementById('fullName').value.trim();
            var email = document.getElementById('email').value.trim();
            var password = document.getElementById('password').value;
            var confirmPassword = document.getElementById('confirmPassword').value;
            var errorNode = document.getElementById('registerError');
            errorNode.textContent = '';

            if (fullName.length < 3) {
                errorNode.textContent = 'Full name must contain at least 3 characters.';
                return false;
            }
            if (!email || email.indexOf('@') === -1) {
                errorNode.textContent = 'Please enter a valid email address.';
                return false;
            }
            if (password.length < 6) {
                errorNode.textContent = 'Password must contain at least 6 characters.';
                return false;
            }
            if (password !== confirmPassword) {
                errorNode.textContent = 'Password and confirm password do not match.';
                return false;
            }
            return true;
        }
    </script>
    <%@include file="/includes/footer.jsp"%>
</body>
</html>
