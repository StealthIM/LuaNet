-- LuaNet/stream.lua
-- Layer 2: 流式传输接口，基于 net.lua
local net = require("LuaNet.drivers.net")
local stream = {}

-- 创建 TCP 流
function stream.tcp(host, port)
    local sock = net.tcp()
    assert(net.connect(sock, host, port))
    return sock
end

-- 创建 SSL 流
function stream.ssl(host, port, params)
    local sock = net.ssl(params)
    assert(net.connect(sock, host, port))
    return sock
end

-- 发送数据
function stream.send(sock, data)
    return net.send(sock, data)
end

-- 接收数据
function stream.receive(sock, pattern)
    return net.receive(sock, pattern)
end

function stream.close(sock)
    net.close(sock)
end

return stream
