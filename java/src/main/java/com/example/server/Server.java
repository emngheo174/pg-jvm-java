package com.example.server;

import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;

public class Server {
    public static void main(String[] args) {
        try {
            System.out.println("[JAVA] Starting HTTP server on port 8080...");
            HttpServer server = HttpServer.create(new InetSocketAddress(8080), 0);
            server.createContext("/", new TableHandler());
            server.setExecutor(null);
            server.start();
            System.out.println("[JAVA] HTTP Server started at http://localhost:8080");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
