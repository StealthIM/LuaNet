-- test/test_stream.lua
local stream = require("src.stream")

print("[Stream] Test start...")
local sock = stream.tcp("example.com", 80)
if sock then
    stream.send(sock, "GET / HTTP/1.1\r\nHost: example.com\r\nConnection: close\r\n\r\n")
    local resp = ""
    while true do
        local chunk = stream.receive(sock, "*l")
        if not chunk then break end
        resp = resp .. chunk .. "\n"
    end
    print("[Stream] Response Length:", #resp)
    stream.close(sock)
else
    print("[Stream] Connection failed")
end
