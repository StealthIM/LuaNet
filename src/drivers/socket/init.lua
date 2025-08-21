-- drivers/socket/init.lua
-- 配置底层 socket 驱动选择
local driver = "LuaNet.drivers.socket.luasocket" -- 可切换为其他驱动
return require(driver)
