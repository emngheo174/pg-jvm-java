package com.example.server;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpHandler;
import java.io.OutputStream;
import java.sql.*;

public class TableHandler implements HttpHandler {

    private static final String URL = "jdbc:postgresql://localhost:5432/testdb";
    private static final String USER = "postgres";
    private static final String PASS = "postgres";

    @Override
    public void handle(HttpExchange exchange) {
        try {
            if (!"GET".equalsIgnoreCase(exchange.getRequestMethod())) {
                exchange.sendResponseHeaders(405, -1);
                return;
            }

            StringBuilder sb = new StringBuilder();
            sb.append("Tablespaces:\n");
            sb.append(fetchTablespaces()).append("\n");
            sb.append("Tables:\n");
            sb.append(fetchTables()).append("\n");

            byte[] out = sb.toString().getBytes();
            exchange.getResponseHeaders().set("Content-Type", "text/plain; charset=utf-8");
            exchange.sendResponseHeaders(200, out.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(out);
            }

        } catch (Exception e) {
            try {
                String err = "ERROR: " + e.getMessage();
                exchange.sendResponseHeaders(500, err.getBytes().length);
                try (OutputStream os = exchange.getResponseBody()) {
                    os.write(err.getBytes());
                }
            } catch (Exception ignored) {}
        }
    }

    public static String fetchTables() {
        StringBuilder sb = new StringBuilder();
        try (Connection conn = DriverManager.getConnection(URL, USER, PASS);
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY tablename")) {
            while (rs.next()) {
                sb.append(rs.getString("tablename")).append("\n");
            }
        } catch (Exception e) {
            return "DB ERROR: " + e.getMessage();
        }
        return sb.toString();
    }

    public static String fetchTablespaces() {
        StringBuilder sb = new StringBuilder();
        try (Connection conn = DriverManager.getConnection(URL, USER, PASS);
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT spcname FROM pg_tablespace ORDER BY spcname")) {
            while (rs.next()) {
                sb.append(rs.getString("spcname")).append("\n");
            }
        } catch (Exception e) {
            return "DB ERROR: " + e.getMessage();
        }
        return sb.toString();
    }
}
