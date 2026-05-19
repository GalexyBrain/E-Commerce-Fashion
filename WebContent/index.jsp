<%@page import="val.shop.connection.DbCon"%>
<%@page import="val.shop.dao.ProductDao"%>
<%@page import="val.shop.model.Product"%>
<%@page import="java.util.LinkedHashSet"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Set"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
ProductDao productDao = new ProductDao(DbCon.getConnection());
List<Product> products = productDao.getAllProducts();
Set<String> categories = new LinkedHashSet<String>();
for (Product product : products) {
    categories.add(product.getCategory());
}
%>
<!DOCTYPE html>
<html>
<head>
<%@include file="/includes/head.jsp"%>
<title>StyleMart | Modern Fashion Store</title>
</head>
<body>
    <%@include file="/includes/navbar.jsp"%>
    <%@include file="/includes/alerts.jsp"%>

    <section class="hero-section text-center">
        <div class="container">
            <span class="hero-badge"><i class="fas fa-bolt mr-2"></i> New season collection is live</span>
            <h1 class="hero-title">Upgrade your wardrobe with clean, demo-ready fashion picks.</h1>
            <p class="hero-subtitle">Browse stylish clothing, watches, shoes, bags, and accessories with a smoother cart and checkout experience.</p>
            <div class="mb-4">
                <a href="#products" class="btn btn-primary btn-lg px-4 mr-2">Shop Products</a>
                <a href="cart.jsp" class="btn btn-outline-primary btn-lg px-4">View Cart</a>
            </div>
            <%@include file="/includes/carousel.jsp"%>
        </div>
    </section>

    <main id="products" class="page-section">
        <div class="container">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4">
                <div>
                    <h2 class="section-title mb-1">Featured Products</h2>
                    <p class="section-muted mb-0">Search, filter, add to cart, or continue directly to checkout.</p>
                </div>
            </div>

            <div class="toolbar-card mb-4">
                <div class="row">
                    <div class="col-md-8 mb-3 mb-md-0">
                        <label class="sr-only" for="productSearch">Search products</label>
                        <div class="input-group">
                            <div class="input-group-prepend">
                                <span class="input-group-text bg-white"><i class="fas fa-search"></i></span>
                            </div>
                            <input type="text" id="productSearch" class="form-control" placeholder="Search by product name or category">
                        </div>
                    </div>
                    <div class="col-md-4">
                        <label class="sr-only" for="categoryFilter">Filter category</label>
                        <select id="categoryFilter" class="custom-select">
                            <option value="">All categories</option>
                            <% for (String category : categories) { %>
                            <option value="<%=category%>"><%=category%></option>
                            <% } %>
                        </select>
                    </div>
                </div>
            </div>

            <% if (products == null || products.isEmpty()) { %>
            <div class="empty-state">
                <i class="fas fa-box-open mb-3"></i>
                <h4>No products available</h4>
                <p class="section-muted mb-0">Please add products to the database and refresh this page.</p>
            </div>
            <% } else { %>
            <div class="row">
                <% for (Product product : products) { %>
                <div class="col-sm-6 col-lg-4 col-xl-3 mb-4" data-product-card
                    data-product-name="<%=product.getName()%>" data-product-category="<%=product.getCategory()%>">
                    <div class="card product-card">
                        <div class="product-img-wrap">
                            <img src="product-image/<%=product.getImage()%>" alt="<%=product.getName()%>"
                                onerror="this.onerror=null;this.src='product-image/arrival.jpg';">
                        </div>
                        <div class="card-body d-flex flex-column">
                            <span class="category-badge mb-3"><%=product.getCategory()%></span>
                            <h5 class="card-title mb-2"><%=product.getName()%></h5>
                            <div class="price-text mb-3">$<%=String.format("%.2f", product.getPrice())%></div>
                            <div class="mt-auto d-flex flex-column">
                                <a class="btn btn-outline-primary btn-block mb-2" href="add-to-cart?id=<%=product.getId()%>">
                                    <i class="fas fa-cart-plus mr-1"></i> Add to Cart
                                </a>
                                <form action="order-now" method="post" class="mb-0">
                                    <input type="hidden" name="id" value="<%=product.getId()%>">
                                    <input type="hidden" name="quantity" value="1">
                                    <button type="submit" class="btn btn-primary btn-block">
                                        <i class="fas fa-bolt mr-1"></i> Buy Now
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
            <div id="productEmptyState" class="empty-state" style="display:none;">
                <i class="fas fa-search mb-3"></i>
                <h4>No matching products</h4>
                <p class="section-muted mb-0">Try a different keyword or category filter.</p>
            </div>
            <% } %>
        </div>
    </main>

    <%@include file="/includes/footer.jsp"%>
</body>
</html>
