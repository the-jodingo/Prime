<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/partials/head.jsp" %>
    <title>Prime Video - Welcome</title>
    <noscript><meta http-equiv="refresh" content="0;url=home"></noscript>
</head>
<body>
    <div class="loading-screen">
        <div class="loading-content">
            <i class="fas fa-play-circle"></i>
            <h1>Prime Video</h1>
            <p>Loading your entertainment...</p>
        </div>
    </div>
    
    <script>
        setTimeout(() => {
            window.location.href = 'home';
        }, 1500);
    </script>
</body>
</html>