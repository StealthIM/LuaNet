-- drivers/socket/luasocket.lua
-- LuaSocket 封装
local socket = require("socket")
local luasocket = {}

function luasocket.tcp()
    return socket.tcp()
end

function luasocket.udp()
    return socket.udp()
end

return luasocket
