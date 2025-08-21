-- test/test_http.lua

local http = require("LuaNet.http")

-- print("[HTTP] Test Start...")
-- local resp, err = http.request{
--     url = "http://www.bing.com/",
--     method = "GET",
--     headers = {
--         ["User-Agent"] = "LuaNet/1.0"
--     }
-- }
-- if resp then
--     print("[HTTP] GET Success, Response Code:", resp.code)
--     print("[HTTP] GET Success, Response Length:", #resp.body)
-- else
--     print("[HTTP] GET Failed:", err)
-- end

print("[HTTPS] Test Start...")
local resp_https, err_https = http.base_request{
    -- url = "https://stim.cxykevin.top/api/v1/ping",
    url = "https://www.google.com/",
    method = "GET"
}
print("[HTTPS] Response:", resp_https)
print("[HTTPS] Error:", err_https)