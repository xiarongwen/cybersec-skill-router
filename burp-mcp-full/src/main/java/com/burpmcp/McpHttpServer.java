package com.burpmcp;

import burp.api.montoya.MontoyaApi;
import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpExchange;
import java.io.*;
import java.net.InetSocketAddress;
import com.google.gson.*;

/**
 * HTTP 服务器 — 接收 MCP Bridge 的请求并转发给 BurpSuite
 */
public class McpHttpServer {
    private final MontoyaApi api;
    private final int port;
    private HttpServer server;
    private final Gson gson = new Gson();

    public McpHttpServer(MontoyaApi api, int port) {
        this.api = api;
        this.port = port;
    }

    public void start() {
        try {
            server = HttpServer.create(new InetSocketAddress("127.0.0.1", port), 0);
            server.createContext("/scan", new ScanHandler());
            server.createContext("/history", new HistoryHandler());
            server.setExecutor(null);
            server.start();
            api.logging().outputTo("MCP HTTP Server started on 127.0.0.1:" + port);
        } catch (IOException e) {
            api.logging().errorTo("Failed to start MCP HTTP Server: " + e.getMessage());
        }
    }

    class ScanHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            String response = gson.toJson(java.util.Map.of("status", "scan initiated"));
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(200, response.length());
            OutputStream os = exchange.getResponseBody();
            os.write(response.getBytes());
            os.close();
        }
    }

    class HistoryHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            String response = gson.toJson(java.util.Map.of("entries", "[]"));
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(200, response.length());
            OutputStream os = exchange.getResponseBody();
            os.write(response.getBytes());
            os.close();
        }
    }
}
