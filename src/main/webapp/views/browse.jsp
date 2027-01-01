<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Prime Video - Browse</title>
    <link rel="stylesheet" href="assets/css/prime.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <%@ include file="/partials/header.jsp" %>
    
    <main class="main-content">
        <!-- Browse Header -->
        <div class="hero-section" style="height: 40vh; background-image: linear-gradient(rgba(0,0,0,0.7), rgba(0,0,0,0.9)), url('https://images.unsplash.com/photo-1517602302552-471fe67acf66?w=1600&auto=format&fit=crop');">
            <div class="hero-content">
                <h1>Browse All Content</h1>
                <p>Pick a genre, or look through all of them</p>
                <div class="filter-buttons mt-3">
                    <button class="filter-btn active" data-filter="all">All</button>
                    <c:forEach var="category" items="${categories}">
                        <button class="filter-btn" data-filter="<c:out value='${category}'/>"><c:out value="${category}"/></button>
                    </c:forEach>
                </div>
            </div>
        </div>

        <!-- Categories Grid -->
        <div class="content-section">
            <c:forEach var="category" items="${categories}">
                <section class="category-section" data-category="<c:out value='${category}'/>">
                    <div class="section-header">
                        <h2 class="section-title">${category}</h2>
                        <a href="#" class="see-all">View All <i class="fas fa-chevron-right"></i></a>
                    </div>
                    <div class="carousel">
                        <div class="carousel-container">
                            <c:forEach var="movie" items="${moviesByCategory[category]}">
                                <div class="carousel-item">
                                    <div class="content-card">
                                        <img src="https://images.unsplash.com/photo-${category == 'Action & Adventure' ? '1517602302552-471fe67acf66' : '1489599849927-2ee91cede3ba'}?w=400&auto=format&fit=crop" 
                                             alt="${movie.title}" class="content-image">
                                        <div class="content-overlay">
                                            <button class="btn btn-primary btn-small">
                                                <i class="fas fa-play"></i>
                                                Play
                                            </button>
                                            <button class="btn btn-secondary btn-small">
                                                <i class="far fa-bookmark"></i>
                                                Watchlist
                                            </button>
                                        </div>
                                        <div class="content-info">
                                            <h3 class="content-title">${movie.title}</h3>
                                            <div class="content-meta">
                                                <span>${movie.year}</span>
                                                <span>${movie.duration}</span>
                                                <span class="content-rating">
                                                    <i class="fas fa-star"></i>
                                                    ${movie.rating}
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
        </div>

    </main>

    <%@ include file="/partials/footer.jsp" %>
    
    <script src="assets/js/prime.js"></script>
    <style>
        .filter-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 0.5rem;
            flex-wrap: wrap;
        }
        
        .filter-btn {
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.2);
            color: white;
            padding: 0.5rem 1.5rem;
            border-radius: 20px;
            cursor: pointer;
            transition: all 0.3s ease;
            backdrop-filter: blur(10px);
        }
        
        .filter-btn:hover,
        .filter-btn.active {
            background: var(--prime-blue);
            border-color: var(--prime-blue);
        }
        
        .btn-small {
            padding: 0.5rem 1rem;
            font-size: 0.9rem;
        }
    </style>
</body>
</html>