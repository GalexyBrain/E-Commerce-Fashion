(function () {
    function normalize(value) {
        return (value || '').toString().trim().toLowerCase();
    }

    function filterProducts() {
        var searchInput = document.getElementById('productSearch');
        var categoryFilter = document.getElementById('categoryFilter');
        var productItems = document.querySelectorAll('[data-product-card]');
        var emptyState = document.getElementById('productEmptyState');

        if (!searchInput || !categoryFilter || productItems.length === 0) {
            return;
        }

        var searchValue = normalize(searchInput.value);
        var selectedCategory = normalize(categoryFilter.value);
        var visibleCount = 0;

        productItems.forEach(function (item) {
            var name = normalize(item.getAttribute('data-product-name'));
            var category = normalize(item.getAttribute('data-product-category'));
            var matchesSearch = !searchValue || name.indexOf(searchValue) !== -1 || category.indexOf(searchValue) !== -1;
            var matchesCategory = !selectedCategory || category === selectedCategory;
            var shouldShow = matchesSearch && matchesCategory;

            item.style.display = shouldShow ? '' : 'none';
            if (shouldShow) {
                visibleCount += 1;
            }
        });

        if (emptyState) {
            emptyState.style.display = visibleCount === 0 ? 'block' : 'none';
        }
    }

    function updateCheckoutTotals() {
        var deliverySelect = document.getElementById('deliveryOption');
        var deliveryChargeNode = document.getElementById('deliveryCharge');
        var grandTotalNode = document.getElementById('grandTotal');
        var subtotalNode = document.getElementById('cartSubtotal');

        if (!deliverySelect || !deliveryChargeNode || !grandTotalNode || !subtotalNode) {
            return;
        }

        var subtotal = parseFloat(subtotalNode.getAttribute('data-subtotal') || '0');
        var deliveryCharge = deliverySelect.value === 'Express Delivery' ? 5 : 0;
        deliveryChargeNode.textContent = '$' + deliveryCharge.toFixed(2);
        grandTotalNode.textContent = '$' + (subtotal + deliveryCharge).toFixed(2);
    }

    document.addEventListener('DOMContentLoaded', function () {
        var searchInput = document.getElementById('productSearch');
        var categoryFilter = document.getElementById('categoryFilter');
        var deliverySelect = document.getElementById('deliveryOption');

        if (searchInput) {
            searchInput.addEventListener('input', filterProducts);
        }
        if (categoryFilter) {
            categoryFilter.addEventListener('change', filterProducts);
        }
        if (deliverySelect) {
            deliverySelect.addEventListener('change', updateCheckoutTotals);
            updateCheckoutTotals();
        }
    });
}());
