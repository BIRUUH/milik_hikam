// Sleeps - JavaScript
document.addEventListener('DOMContentLoaded', function() {
    // Initialize tooltips and popovers
    var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });
});

// Add to Cart
function addToCart(productId) {
    var xhr = new XMLHttpRequest();
    xhr.open('POST', (typeof BASE_URL !== 'undefined' ? BASE_URL : '/') + 'user/add_to_cart.php', true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    
    xhr.onload = function() {
        if (xhr.status === 200) {
            try {
                var response = JSON.parse(xhr.responseText);
                if (response.success) {
                    showAlert('Produk ditambahkan ke keranjang!', 'success');
                    updateCartCount();
                } else {
                    showAlert(response.message, 'danger');
                }
            } catch (e) {
                showAlert('Response tidak valid dari server', 'danger');
            }
        }
    };
    
    xhr.send('product_id=' + encodeURIComponent(productId));
}

// Add to Wishlist
function addToWishlist(productId, button) {
    var xhr = new XMLHttpRequest();
    xhr.open('POST', (typeof BASE_URL !== 'undefined' ? BASE_URL : '/') + 'user/add_to_wishlist.php', true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    
    xhr.onload = function() {
        if (xhr.status === 200) {
            try {
                var response = JSON.parse(xhr.responseText);
                if (response.success) {
                    if (button) button.classList.toggle('active');
                    showAlert(response.message, 'success');
                    updateWishlistCount();
                } else {
                    showAlert(response.message, 'danger');
                }
            } catch (e) {
                showAlert('Response tidak valid dari server', 'danger');
            }
        }
    };
    
    xhr.send('product_id=' + encodeURIComponent(productId));
}

// Update Cart Count
function updateCartCount() {
    location.reload(); // Simple reload, dapat dioptimasi dengan AJAX
}

// Update Wishlist Count
function updateWishlistCount() {
    location.reload(); // Simple reload, dapat dioptimasi dengan AJAX
}

// Show Alert
function showAlert(message, type) {
    var bootstrapType = type === 'error' || type === 'danger' ? 'danger' : type;
    var alertDiv = document.createElement('div');
    alertDiv.className = 'alert alert-' + bootstrapType + ' alert-dismissible fade show';
    alertDiv.role = 'alert';
    alertDiv.innerHTML = message + '<button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>';
    
    var container = document.querySelector('body');
    container.insertBefore(alertDiv, container.firstChild);
    
    setTimeout(function() {
        alertDiv.remove();
    }, 5000);
}

// Validate email
function validateEmail(email) {
    var regex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return regex.test(email);
}

// Validate phone number
function validatePhone(phone) {
    var regex = /^[0-9]{10,12}$/;
    return regex.test(phone);
}

// Format currency to IDR
function formatCurrency(value) {
    return new Intl.NumberFormat('id-ID', {
        style: 'currency',
        currency: 'IDR',
        minimumFractionDigits: 0
    }).format(value);
}

// Update total price on quantity change
function updateTotal() {
    var totalInput = document.getElementById('total-price');
    var quantityInputs = document.querySelectorAll('.item-quantity');
    var total = 0;
    
    quantityInputs.forEach(function(input) {
        var priceInput = input.closest('.cart-item').querySelector('.item-price');
        var quantity = parseInt(input.value);
        var price = parseInt(priceInput.value);
        total += quantity * price;
    });
    
    if (totalInput) {
        totalInput.value = total;
    }
}

// Debounce function
function debounce(func, wait) {
    var timeout;
    return function executedFunction() {
        var args = Array.prototype.slice.call(arguments);
        var later = function() {
            clearTimeout(timeout);
            func.apply(null, args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
}
