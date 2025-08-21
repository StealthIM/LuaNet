-- LuaNet/http.lua
-- Layer 2: HTTP(S) 客户端，基于 net.lua
local net = require("LuaNet.drivers.net")
local http = {}


-- 通用 HTTP(S) 请求
function http.base_request(opt)
    if type(opt) ~= "table" or not opt.url then
        return nil, "opt.url required"
    end
    local method = opt.method or "GET"
    local url = opt.url
    local host, path = url:match("https?://([^/]+)(/?.*)")
    if not host then return nil, "Invalid URL" end
    path = path ~= "" and path or "/"
    local is_https = url:match("^https://")
    local sock
    if is_https then
        sock = net.ssl{
            mode = "client",
            protocol = "tlsv1_2",
            options = "all",
            verify = "none",
            sni = host
        }
        assert(net.connect(sock, host, 443))
    else
        sock = net.tcp()
        assert(net.connect(sock, host, 80))
    end
    local req = string.format("%s %s HTTP/1.1\r\nHost: %s\r\nConnection: close\r\n", method, path, host)
    if opt.headers then
        if type(opt.headers) == "table" then
            for k, v in pairs(opt.headers) do
                req = req .. string.format("%s: %s\r\n", k, v)
            end
        elseif type(opt.headers) == "string" then
            req = req .. opt.headers
            if not opt.headers:match("\r\n$") then
                req = req .. "\r\n"
            end
        end
    end
    req = req .. "\r\n"
    if opt.body then
        if type(opt.body) == "string" then
            req = req .. opt.body
        elseif type(opt.body) == "table" then
            for _, v in ipairs(opt.body) do
                req = req .. tostring(v)
            end
        end
    end
    net.send(sock, req)
    local response = ""
    while true do
        local chunk = net.receive(sock, "*l")
        if not chunk then break end
        response = response .. chunk .. "\n"
    end
    net.close(sock)
    return response
end

-- 含有重定向, 重试等机制的 HTTP(S) 请求
function http._request(opts)
    assert(type(opts) == "table")
    local max_redirects = opts.max_redirects or 5
    local max_retry = opts.max_retry or 3
    local retry = 0
    local redirects = 0
    local current_url = opts.url
    local last_err
    local response

    while retry < max_retry do
        local req_opts = {}
        for k, v in pairs(opts) do req_opts[k] = v end
        req_opts.url = current_url
        response, last_err = http.base_request(req_opts)
        if not response then
            retry = retry + 1
        else
            -- 检查重定向
            local location = response:match("^.-\r?\nLocation: ([^\r\n]+)")
            local status = response:match("^HTTP/%d%.%d (%d%d%d)")
            if location and status and (status == "301" or status == "302" or status == "303" or status == "307" or status == "308") then
                redirects = redirects + 1
                if redirects > max_redirects then
                    return nil, "Too many redirects"
                end
                -- 处理相对路径重定向
                if not location:match("^https?://") then
                    -- 提取原始 host
                    local base = current_url:match("^(https?://[^/]+)")
                    if location:sub(1,1) == "/" then
                        current_url = base .. location
                    else
                        -- 处理非斜杠开头的相对路径
                        local path = current_url:match("^(https?://[^/]+/.*/)") or (base .. "/")
                        current_url = path .. location
                    end
                else
                    current_url = location
                end
                -- RFC: 303/302/301 通常应变为 GET
                if status == "303" or status == "302" or status == "301" then
                    req_opts.method = "GET"
                    req_opts.body = nil
                end
                -- 重定向时不计重试
            else
                return response
            end
        end
    end
    return nil, last_err or "Request failed"
end

-- 自动解析返回头的 HTTP(S) 请求
function http.request(opts)
    assert(type(opts) == "table")
    local response, err = http._request(opts)
    if not response then return nil, err end
    -- 解析响应头
    local headers = {}
    for line in response:gmatch("[^\r\n]+") do
        local k, v = line:match("^(.-): (.+)$")
        if k and v then headers[k] = v end
    end
    return {
            headers = headers,
            body = response:match("\n\n(.+)"),
            code = response:match("^HTTP/%d%.%d (%d%d%d)"),
        },
        nil
end

return http
