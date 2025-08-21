-- LuaNet/websocket.lua
-- Layer 2: WebSocket 客户端，基于 net.lua
local net = require("LuaNet.drivers.net")
local websocket = {}

-- 生成 WebSocket 握手 key
local function gen_key()
    local random = ''
    for i = 1, 16 do
        random = random .. string.char(math.random(0, 255))
    end
    return (mime and mime.b64(random)) or random
end

-- 简单 WebSocket 握手
function websocket.connect(host, port, path)
    path = path or "/"
    local sock = net.tcp()
    assert(net.connect(sock, host, port))
    local key = gen_key()
    local req = string.format(
        "GET %s HTTP/1.1\r\nHost: %s:%d\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: %s\r\nSec-WebSocket-Version: 13\r\n\r\n",
        path, host, port, key
    )
    net.send(sock, req)
    local response = ""
    while true do
        local line = net.receive(sock, "*l")
        if not line or line == "" then break end
        response = response .. line .. "\n"
    end
    -- TODO: 校验握手响应
    return sock
end

-- 发送 WebSocket 帧（仅文本，未实现完整帧格式）
function websocket.send(sock, data)
    -- 这里只是简单发送，未实现帧封装
    net.send(sock, data)
end

-- 接收 WebSocket 帧（仅文本，未实现完整帧格式）
function websocket.receive(sock)
    return net.receive(sock, "*l")
end

function websocket.close(sock)
    net.close(sock)
end

return websocket
