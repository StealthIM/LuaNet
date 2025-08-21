-- drivers/net.lua
-- Layer 1: 统一网络接口，自动接入 drivers/socket 和 drivers/ssl
local socket_driver = require("LuaNet.drivers.socket")
local ssl_driver = require("LuaNet.drivers.ssl")

local net = {}

-- 创建 TCP socket
function net.tcp()
    return socket_driver.tcp()
end

-- 创建 UDP socket
function net.udp()
    return socket_driver.udp()
end

-- 创建 SSL socket
-- 创建 SSL socket（返回 {tcp, ssl_sock, params}）
function net.ssl(params)
    local tcp = socket_driver.tcp()
    return {tcp = tcp, params = params}
end

-- 统一 connect
-- 统一 connect，自动识别 TCP/SSL socket
function net.connect(sock, host, port)
    -- SSL socket: table with tcp and params
    if type(sock) == "table" and sock.tcp and sock.params then
        local ok, err = sock.tcp:connect(host, port)
        if not ok then return nil, err end
        local ssl_sock = ssl_driver.wrap(sock.tcp, sock.params)
        local handshake_ok, handshake_err = ssl_sock:dohandshake()
        if not handshake_ok then return nil, handshake_err end
        sock.ssl_sock = ssl_sock
        return ssl_sock
    else
        return sock:connect(host, port)
    end
end

-- 统一 send
function net.send(sock, data)
    if type(sock) == "table" and sock.ssl_sock then
        return sock.ssl_sock:send(data)
    else
        return sock:send(data)
    end
end

-- 统一 receive
function net.receive(sock, pattern)
    if type(sock) == "table" and sock.ssl_sock then
        return sock.ssl_sock:receive(pattern)
    else
        return sock:receive(pattern)
    end
end

-- 统一 close
function net.close(sock)
    if type(sock) == "table" and sock.ssl_sock then
        sock.ssl_sock:close()
        sock.tcp:close()
    else
        sock:close()
    end
end

return net
