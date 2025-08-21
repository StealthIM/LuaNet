-- drivers/ssl/luasec.lua
-- LuaSec 封装
local has_ssl, ssl = pcall(require, "ssl")
local luasec = {}

function luasec.wrap(sock, params)
    if not has_ssl then
        error("LuaSec not available")
    end
    return ssl.wrap(sock, params)
end

return luasec
