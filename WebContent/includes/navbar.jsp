<%
val.shop.model.User navAuth = (val.shop.model.User) session.getAttribute("auth");
int navCartCount = 0;
Object navCartObject = session.getAttribute("cart-list");
if (navCartObject instanceof java.util.ArrayList<?>) {
    navCartCount = ((java.util.ArrayList<?>) navCartObject).size();
}
%>
<nav class="navbar navbar-expand-lg navbar-light bg-white sticky-top app-navbar">
    <div class="container">
        <a class="navbar-brand font-weight-bold" href="<%=request.getContextPath()%>/index.jsp">
            <span class="brand-icon"><i class="fas fa-shopping-bag"></i></span> StyleMart
        </a>
        <button class="navbar-toggler" type="button" data-toggle="collapse" data-target="#mainNavbar"
            aria-controls="mainNavbar" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="mainNavbar">
            <ul class="navbar-nav ml-auto align-items-lg-center">
                <li class="nav-item"><a class="nav-link" href="<%=request.getContextPath()%>/index.jsp">Home</a></li>
                <li class="nav-item">
                    <a class="nav-link" href="<%=request.getContextPath()%>/cart.jsp">
                        Cart <span class="badge badge-pill badge-danger"><%=navCartCount%></span>
                    </a>
                </li>
                <% if (navAuth != null) { %>
                <li class="nav-item"><a class="nav-link" href="<%=request.getContextPath()%>/orders.jsp">Orders</a></li>
                <li class="nav-item ml-lg-2">
                    <a class="btn btn-outline-danger btn-sm px-3" href="<%=request.getContextPath()%>/log-out">Logout</a>
                </li>
                <% } else { %>
                <li class="nav-item"><a class="nav-link" href="<%=request.getContextPath()%>/login.jsp">Login</a></li>
                <li class="nav-item ml-lg-2">
                    <a class="btn btn-primary btn-sm px-3" href="<%=request.getContextPath()%>/register.jsp">Register</a>
                </li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>
