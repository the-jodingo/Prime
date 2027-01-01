<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Prime Video - Home</title>
    <link rel="stylesheet" href="assets/css/prime.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="icon" type="image/x-icon" href="https://www.primevideo.com/favicon.ico">
</head>
<body>
    <%@ include file="/partials/header.jsp" %>
    
    <main class="main-content">
        <!-- Hero Section -->
        <section class="hero-section">
            <div class="hero-content">
                <h1>${featuredTitle}</h1>
                <div class="meta-info">
                    <span class="meta-badge">Amazon Prime</span>
                    <span>${featuredYear}</span>
                    <span>${featuredRating}</span>
                    <span>${featuredGenre}</span>
                </div>
                <p class="description">${featuredDescription}</p>
                <div class="hero-buttons">
                    <a href="watch?id=1" class="btn btn-primary">
                        <i class="fas fa-play"></i>
                        <span>Enjoy Movies</span>
                    </a>
                    <a href="details?id=1" class="btn btn-secondary">
                        <i class="fas fa-info-circle"></i>
                        <span>Details</span>
                    </a>
                    <button class="btn btn-outline watchlist-btn" data-id="1">
                        <i class="far fa-bookmark"></i>
                        <span>Watchlist</span>
                    </button>
                </div>
            </div>
        </section>

        <c:forEach var="category" items="${categories}">
            <section class="content-section">
                <div class="section-header">
                    <h2 class="section-title">${category.name}</h2>
                    <a href="browse" class="see-all">Browse All <i class="fas fa-chevron-right"></i></a>
                </div>
                <div class="carousel">
                    <div class="carousel-container">
                        <c:forEach var="item" items="${category.items}">
                            <div class="carousel-item">
                                <div class="content-card">
                                    <img src="<c:out value='${item.imageUrl}'/>" alt="<c:out value='${item.title}'/>" class="content-image">
                                    <c:if test="${not empty item.progress}">
                                        <div class="content-badge">Continue</div>
                                        <div class="content-overlay">
                                            <div class="progress-container">
                                                <div class="progress-bar" style="width: ${item.progress}"></div>
                                            </div>
                                        </div>
                                    </c:if>
                                    <div class="content-info">
                                        <h3 class="content-title">${item.title}</h3>
                                        <div class="content-meta">
                                            <span>${empty item.episode ? item.year : item.episode}</span>
                                            <span class="content-rating">
                                                <i class="fas fa-star"></i>
                                                ${item.rating}
                                            </span>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </section>
        </c:forEach>
    </main>

    <%@ include file="/partials/footer.jsp" %>
    
    <script src="assets/js/prime.js"></script>
    <script>
        // Initialize carousels
        document.addEventListener('DOMContentLoaded', function() {
            const carousels = document.querySelectorAll('.carousel-container');
            carousels.forEach(container => {
                container.addEventListener('wheel', function(e) {
                    if (e.deltaY !== 0) {
                        e.preventDefault();
                        this.scrollLeft += e.deltaY;
                    }
                });
            });
        });
    </script>
</body>
</html>
