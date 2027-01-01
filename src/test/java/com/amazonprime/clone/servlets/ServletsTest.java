package com.amazonprime.clone.servlets;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.File;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.RequestDispatcher;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.junit.jupiter.api.Test;

class ServletsTest {

    private final Map<String, Object> attributes = new HashMap<>();
    private String view;

    /** Calls doGet with the given parameters and records the attributes and the page it forwards to. */
    private void get(HttpServlet servlet, Map<String, String> parameters) throws Exception {
        ClassLoader loader = getClass().getClassLoader();
        Object dispatcher = Proxy.newProxyInstance(loader, new Class<?>[] {RequestDispatcher.class}, (p, m, a) -> null);
        Object request = Proxy.newProxyInstance(loader, new Class<?>[] {HttpServletRequest.class}, (p, m, a) -> {
            switch (m.getName()) {
                case "getParameter": return parameters.get(a[0]);
                case "setAttribute": attributes.put((String) a[0], a[1]); return null;
                case "getRequestDispatcher": view = (String) a[0]; return dispatcher;
                default: throw new UnsupportedOperationException(m.getName());
            }
        });
        Object response = Proxy.newProxyInstance(loader, new Class<?>[] {HttpServletResponse.class}, (p, m, a) -> null);
        Method doGet = servlet.getClass().getDeclaredMethod("doGet", HttpServletRequest.class, HttpServletResponse.class);
        doGet.setAccessible(true);
        doGet.invoke(servlet, request, response);
    }

    @Test
    void everyServletForwardsToAPageThatExists() throws Exception {
        for (HttpServlet servlet : List.of(new HomeServlet(), new BrowseServlet(), new DetailsServlet(),
                new ProfileServlet(), new SearchServlet(), new WatchServlet())) {
            get(servlet, Map.of());
            assertTrue(new File("src/main/webapp" + view).isFile(), view + " is missing");
        }
    }

    @Test
    void searchIgnoresCase() throws Exception {
        get(new SearchServlet(), Map.of("q", "REACHER"));
        assertEquals(1, ((Collection<?>) attributes.get("results")).size());
    }

    @Test
    void searchIgnoresSpacesAroundTheQuery() throws Exception {
        get(new SearchServlet(), Map.of("q", " reacher "));
        assertEquals(1, ((Collection<?>) attributes.get("results")).size());
    }

    @Test
    void blankSearchFindsNothing() throws Exception {
        get(new SearchServlet(), Map.of("q", "  "));
        assertEquals(0, ((Collection<?>) attributes.get("results")).size());
    }

    @Test
    void detailsAndWatchUseTheFirstTitleWhenNoIdIsGiven() throws Exception {
        get(new DetailsServlet(), Map.of());
        assertEquals("1", ((Map<?, ?>) attributes.get("movie")).get("id"));
        get(new WatchServlet(), Map.of());
        assertEquals("1", ((Map<?, ?>) attributes.get("video")).get("id"));
    }

    @Test
    void everyHomeRowHasATitleAndAPicture() throws Exception {
        get(new HomeServlet(), Map.of());
        List<?> rows = (List<?>) attributes.get("categories");
        assertEquals(6, rows.size());
        for (Object row : rows) {
            List<?> items = (List<?>) ((Map<?, ?>) row).get("items");
            assertFalse(items.isEmpty(), "empty row");
            for (Object item : items) {
                assertTrue(((Map<?, ?>) item).keySet().containsAll(List.of("title", "rating", "imageUrl")));
            }
        }
    }
}
