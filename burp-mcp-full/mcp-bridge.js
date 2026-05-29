#!/usr/bin/env node
/**
 * BurpSuite MCP Bridge
 * 将 BurpSuite 扩展的 HTTP API 转换为 MCP 协议
 */

const http = require('http');

const BURP_HOST = '127.0.0.1';
const BURP_PORT = 13337;
const MCP_PORT = process.env.MCP_PORT || 23816;

// MCP 工具定义
const TOOLS = [
  {
    name: 'burp_scan',
    description: '启动 BurpSuite 扫描',
    inputSchema: {
      type: 'object',
      properties: {
        url: { type: 'string', description: '目标 URL' },
        scan_type: { type: 'string', enum: ['active', 'passive'], default: 'passive' }
      },
      required: ['url']
    }
  },
  {
    name: 'burp_history',
    description: '获取代理历史记录',
    inputSchema: {
      type: 'object',
      properties: {
        limit: { type: 'number', default: 10 },
        filter: { type: 'string', description: 'URL 过滤关键词' }
      }
    }
  }
];

// MCP 服务器
const server = http.createServer((req, res) => {
  if (req.method === 'POST') {
    let body = '';
    req.on('data', chunk => body += chunk);
    req.on('end', () => {
      try {
        const request = JSON.parse(body);
        handleMCPRequest(request, res);
      } catch (e) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Invalid JSON' }));
      }
    });
  } else {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'BurpSuite MCP Bridge running' }));
  }
});

async function handleMCPRequest(request, res) {
  const response = { jsonrpc: '2.0', id: request.id };

  switch (request.method) {
    case 'tools/list':
      response.result = { tools: TOOLS };
      break;
    case 'tools/call':
      response.result = await callBurpTool(request.params);
      break;
    default:
      response.error = { code: -32601, message: 'Method not found' };
  }

  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(response));
}

async function callBurpTool(params) {
  // 转发到 BurpSuite 扩展的 HTTP API
  return { content: [{ type: 'text', text: 'BurpSuite tool called: ' + params.name }] };
}

server.listen(MCP_PORT, '127.0.0.1', () => {
  console.log(`BurpSuite MCP Bridge listening on 127.0.0.1:${MCP_PORT}`);
});
