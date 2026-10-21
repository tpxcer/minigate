local m, s, o
local sys = require "luci.sys"
local uc = require "luci.model.uci".cursor()

m = Map("minigate", translate("MiniGate - Reverse Proxy"), translate("Changes take effect automatically after save."))

m.on_after_commit = function(self)
    sys.call("/bin/sh /usr/lib/minigate/after_commit.sh proxy >/dev/null 2>&1")
end

local ddns_domains = {}
local ddns_ok = {}
local wildcard_domains = {}
local normal_domains = {}
uc:foreach("minigate", "ddns", function(sec)
    local d = sec.domain or ""
    local st = sec.status or ""
    if d ~= "" then
        ddns_domains[#ddns_domains + 1] = d
        if st == "ok" then ddns_ok[d] = true end
        if d:match("^%*%.") then
            wildcard_domains[#wildcard_domains + 1] = d
        else
            normal_domains[#normal_domains + 1] = d
        end
    end
end)

s = m:section(NamedSection, "global", "global", translate("HTTP Redirect"),
    translate("Let every HTTPS-enabled listen port also accept HTTP; plain requests are redirected to the same domain and port over HTTPS with a 308."))
s.anonymous = true

o = s:option(Flag, "http_redirect", translate("Enable HTTP redirect"))
o.default = "0"
o.rmempty = false

local lan_ip_auto = uc:get("network", "lan", "ipaddr")
if type(lan_ip_auto) == "table" then lan_ip_auto = lan_ip_auto[1] end
lan_ip_auto = lan_ip_auto and lan_ip_auto:match("^(%d+%.%d+%.%d+%.%d+)")

s = m:section(NamedSection, "global", "global", translate("LAN Direct Resolution"),
    translate("Let LAN devices resolve the proxied domains on this page directly to this machine's LAN address: traffic bypasses the public IP, hairpin NAT on the main router, upstream DNS caches, and the proxy itself; public DNS resolution is unchanged.") ..
    " " ..
    translate("Only affects devices using this machine's DNS (dnsmasq), and requires the public port mapping to keep the same port numbers."))
s.anonymous = true

o = s:option(Flag, "lan_dns", translate("Enable LAN direct resolution"))
o.default = "0"
o.rmempty = false

o = s:option(Value, "lan_ip", translate("LAN address to resolve to"), translate("Leave empty to use the LAN interface IPv4 address automatically."))
o.datatype = "ip4addr"
o.placeholder = lan_ip_auto and translate("Auto") .. " (" .. lan_ip_auto .. ")" or translate("Auto")
o:depends("lan_dns", "1")

-- ================================
-- 通配符域名
-- ================================
if #wildcard_domains > 0 then

s = m:section(TypedSection, "proxy_wildcard", translate("Wildcard domains"),
    translate("Configure listening port and HTTPS. Forwarding is controlled by subdomain rules."))
s.anonymous = true
s.addremove = true
s.template = "cbi/tblsection"

o = s:option(Value, "name", translate("Name"))
o.rmempty = true
o.placeholder = translate("e.g. my-site")

o = s:option(ListValue, "enabled", translate("Enable"))
o:value("1", translate("Enabled"))
o:value("0", translate("Disabled"))
o.default = "1"
o.rmempty = false

o = s:option(ListValue, "domain", translate("Domain"))
o:value("", "-- " .. translate("Select") .. " --")
for _, d in ipairs(wildcard_domains) do
    local label = d
    if ddns_ok[d] then label = d .. " ✓" end
    o:value(d, label)
end
o.rmempty = true

o = s:option(Value, "listen_port", translate("Listen port"))
o.datatype = "port"
o.default = "2000"
o.rmempty = true

o = s:option(ListValue, "ssl", "HTTPS")
o:value("1", translate("Enabled"))
o:value("0", translate("Disabled"))
o.default = "1"
o.rmempty = false

s = m:section(TypedSection, "subproxy", translate("Subdomain rules"))
s.anonymous = true
s.addremove = true
s.sortable = true
s.template = "cbi/tblsection"

o = s:option(ListValue, "parent_domain", translate("Parent domain"))
o:value("", "--")
for _, d in ipairs(wildcard_domains) do
    local base = d:gsub("^%*%.", "")
    o:value(base, d)
end
o.rmempty = false

o = s:option(Value, "prefix", translate("Prefix"))
o.rmempty = false
o.placeholder = "app"

o = s:option(Value, "target_addr", translate("Target address"))
o.rmempty = false
o.placeholder = "192.168.1.100"

o = s:option(Value, "target_port", translate("Port"))
o.datatype = "port"
o.default = "80"
o.rmempty = false

o = s:option(DummyValue, "_final", translate("Resolved domain"))
o.rawhtml = true
o.cfgvalue = function(self, section)
    local base = m.uci:get("minigate", section, "parent_domain") or ""
    local prefix = m.uci:get("minigate", section, "prefix") or ""
    if prefix ~= "" and base ~= "" then
        return '<strong style="color:#4caf50">' .. prefix .. '.' .. base .. '</strong>'
    end
    return '<span style="color:#999">--</span>'
end

end -- wildcard_domains

-- ================================
-- 普通域名代理
-- ================================
if #normal_domains > 0 or #wildcard_domains == 0 then

s = m:section(TypedSection, "proxy", translate("Proxy rules"),
    translate("Reverse proxy for non-wildcard domains."))
s.anonymous = true
s.addremove = true
s.template = "cbi/tblsection"
s.sortable = true

o = s:option(Value, "name", translate("Name"))
o.rmempty = true
o.placeholder = translate("e.g. my-site")

o = s:option(ListValue, "enabled", translate("Enable"))
o:value("1", translate("Enabled"))
o:value("0", translate("Disabled"))
o.default = "1"
o.rmempty = false

o = s:option(ListValue, "domain", translate("Domain"))
o:value("", "-- " .. translate("Select") .. " --")
for _, d in ipairs(normal_domains) do
    local label = d
    if ddns_ok[d] then label = d .. " ✓" end
    o:value(d, label)
end
o.rmempty = true

o = s:option(Value, "listen_port", translate("Port"))
o.datatype = "port"
o.default = "443"
o.rmempty = true

o = s:option(Value, "target_addr", translate("Target address"))
o.rmempty = true
o.placeholder = "192.168.1.100"

o = s:option(Value, "target_port", translate("Target port"))
o.datatype = "port"
o.default = "80"
o.rmempty = true

o = s:option(ListValue, "ssl", "HTTPS")
o:value("1", translate("Enabled"))
o:value("0", translate("Disabled"))
o.default = "1"
o.rmempty = false

o = s:option(ListValue, "websocket", "WS")
o:value("0", translate("Disabled"))
o:value("1", translate("Enabled"))
o.default = "0"
o.rmempty = false

end -- normal_domains

return m
