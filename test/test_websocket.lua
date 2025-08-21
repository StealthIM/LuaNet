-- test/test_websocket.lua
local websocket = require("src.websocket")

print("[WebSocket] Test start...")
local sock = websocket.connect("echo.websocket.events", 80, "/")
if sock then
    websocket.send(sock, "Hello WebSocket!\r\n")
    local resp = websocket.receive(sock)
    print("[WebSocket] Received response:", resp)
    websocket.close(sock)
else
    print("[WebSocket] Connection failed")
end
