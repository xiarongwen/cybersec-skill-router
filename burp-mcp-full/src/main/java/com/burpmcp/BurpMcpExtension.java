package com.burpmcp;

import burp.api.montoya.BurpExtension;
import burp.api.montoya.MontoyaApi;

/**
 * BurpSuite MCP Extension
 * 将 BurpSuite 能力通过 HTTP API 暴露给 MCP Bridge
 */
public class BurpMcpExtension implements BurpExtension {
    private MontoyaApi api;
    private McpHttpServer httpServer;

    @Override
    public void initialize(MontoyaApi api) {
        this.api = api;
        api.extension().setName("BurpSuite MCP Bridge");

        // 启动 HTTP 服务器
        httpServer = new McpHttpServer(api, 13337);
        httpServer.start();

        api.logging().outputTo("BurpSuite MCP Extension loaded on port 13337");
    }
}
