local m, s, o
local sys = require "luci.sys"

m = Map("minigate", translate("MiniGate Gateway"), translate("Lightweight gateway management: DDNS (IPv4/IPv6 dual-stack), SSL certificate issuance, reverse proxy."))

m.on_after_commit = function(self)
    local en = self.uci:get("minigate", "global", "enabled")
    sys.call("/bin/sh /usr/lib/minigate/after_commit.sh " .. (en == "1" and "restart" or "stop") .. " >/dev/null 2>&1")
end

s = m:section(NamedSection, "global", "global", translate("Service Status"))
s.anonymous = true
s:tab("status", translate("Overview"))

local su = luci.dispatcher.build_url("admin/services/minigate/status")

o = s:taboption("status", DummyValue, "_status")
o.rawhtml = true
o.cfgvalue = function()
    local su = luci.dispatcher.build_url("admin/services/minigate/status")
    local au = luci.dispatcher.build_url("admin/services/minigate/proxy_access")
    local gu = luci.dispatcher.build_url("admin/services/minigate/geo_lookup")
    local t_ddns     = translate("Dynamic DNS")
    local t_cert     = translate("SSL/TLS Certificate")
    local t_proxy    = translate("Reverse Proxy")
    local t_accesslog = translate("Access Log")
    local t_show     = translate("Show")
    local t_status   = translate("Status")
    local t_ip       = translate("IP Address")
    local t_loc      = translate("Location")
    local t_last     = translate("Last Visit")
    local t_domain   = translate("Domain")
    local t_count    = translate("Count")
    local t_loading  = translate("Loading...")
    local t_norecord = translate("No access records yet.")
    local t_readfail = translate("Failed to read access records, retrying automatically")
    local t_unknown  = translate("Unknown")
    local t_status_fail = translate("Read failed")
    local t_online   = translate("Online")
    local t_offline  = translate("Offline")
    local t_querying = translate("Querying...")
    local t_notcfg   = translate("Not configured")
    local t_disabled = translate("Disabled")
    local t_stopped  = translate("Stopped")
    local t_expires  = translate("Expires: ")
    local t_updated  = translate("Updated: ")
    local t_next     = translate("Next: ")
    local t_nginxrun = translate("Nginx running")
    local t_running  = translate("Running")
    local t_valid    = translate("Valid")
    local t_partial  = translate("Partial")
    local t_error_s  = translate("Error")
    local uu = luci.dispatcher.build_url("admin/services/minigate/update_status")
    local xu = luci.dispatcher.build_url("admin/services/minigate/update_auto")
    local cu = luci.dispatcher.build_url("admin/services/minigate/update_check")
    local iu = luci.dispatcher.build_url("admin/services/minigate/update_apply")
    local du = luci.dispatcher.build_url("admin/services/minigate/uninstall")
    local services_url = luci.dispatcher.build_url("admin/services")
    local t_uninstall      = translate("Uninstall")
    local t_swupdate       = translate("Software Update")
    local t_curver         = translate("Current version")
    local t_latestver      = translate("Latest version")
    local t_readupd        = translate("Reading update status...")
    local t_checkupd       = translate("Check for updates")
    local t_applyupd       = translate("Update now")
    local t_updnotes       = translate("Update contents")
    local t_closenotes     = translate("Close update notes")
    local t_cancel         = translate("Cancel")
    local t_confirmupd     = translate("Confirm update")
    local t_uninsttitle    = translate("Uninstall minigate")
    local t_closeuninst    = translate("Close uninstall confirmation")
    local t_uninstdesc     = translate("Uninstalling will stop DDNS, certificate renewal, reverse proxy and login guard, and remove the minigate program and its LuCI pages.")
    local t_uninstwarn     = translate("Public access provided by minigate will be interrupted immediately.")
    local t_purgelabel     = translate("Also delete configuration, certificates, ban records and logs")
    local t_keepdetail     = translate("This data is kept by default to make reinstallation easier later.")
    local t_purgedetail    = translate("Configuration, certificates, ban records and logs will be deleted and cannot be recovered.")
    local t_confirmuninst  = translate("Confirm uninstall")
    local t_purgeuninst    = translate("Purge and uninstall")
    local t_uninststart    = translate("Starting uninstall task...")
    local t_uninstfail     = translate("Unable to start uninstall task")
    local t_uninstalling   = translate("Uninstalling...")
    local t_removing       = translate("Removing minigate, you will be returned to the Services page when finished.")
    local t_connecting     = translate("Connecting to GitHub...")
    local t_checkfail      = translate("Update check failed, please try again later")
    local t_autocheck      = translate("Checking for updates automatically...")
    local t_autocheckfail  = translate("Automatic check failed, you can retry manually later")
    local t_updateto       = translate("Update to")
    local t_nonotes        = translate("GitHub Release did not provide notes for this update.")
    local t_updstart       = translate("Starting update task...")
    local t_updfail        = translate("Unable to start update task")
    return [[
<style>
.mg-wrap{display:flex;flex-direction:column;gap:16px;--mg-success:#2f9e44;--mg-info:#1971c2;--mg-warning:#f08c00;--mg-danger:#e03131;--mg-danger-solid:#c92a2a;--mg-muted:#6b7280;--mg-link:#15803d;--mg-accent:#7c3aed;--mg-surface:#fff;--mg-surface-muted:#f6f8fb;--mg-surface-alt:#f8fafc;--mg-surface-hover:#eef4ff;--mg-control:#fff;--mg-text:#1f2937;--mg-text-soft:#2f3a47;--mg-text-muted:#5f6b7a;--mg-border:#d7dce3;--mg-border-soft:#e6eaf0;--mg-code-bg:#e8edf6;--mg-shadow:0 10px 24px rgba(15,23,42,.08)}
.mg-map{--mg-danger:#c92a2a;--mg-danger-hover:#fff5f5;--mg-danger-border:#f1b8b8}
.mg-page-head{display:flex;align-items:flex-start;justify-content:space-between;gap:28px}
.mg-page-head-copy{min-width:0;flex:1}
.mg-page-head-copy>h2{margin-top:0}
.mg-title-action{display:flex;flex:0 0 auto;margin-top:15px}
.mg-uninstall-trigger{min-width:112px;min-height:38px;border:1px solid var(--mg-danger-border)!important;border-radius:6px!important;background:transparent!important;color:var(--mg-danger)!important;font-weight:600}
.mg-uninstall-trigger:hover,.mg-uninstall-trigger:focus{background:var(--mg-danger-hover)!important}
.mg-status-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:14px}
.mg-card{position:relative;min-height:154px;border-radius:8px;padding:18px 18px 16px;background:var(--mg-surface);border:1px solid var(--mg-border);box-shadow:var(--mg-shadow);overflow:hidden}
.mg-card:before{content:"";position:absolute;left:0;top:0;bottom:0;width:4px;background:var(--accent,#777)}
.mg-card-title{font-size:12px;color:var(--mg-text-muted);margin-bottom:12px}
.mg-card-state{font-size:18px;font-weight:700;margin-bottom:14px;line-height:1.25}
.mg-card-body{font-size:12px;color:var(--mg-text-soft);line-height:1.9;word-break:break-word}
.mg-card-body a,.mg-link{color:var(--mg-link);text-decoration:none}
.mg-card-body a:hover,.mg-link:hover{text-decoration:underline}
.mg-panel{border-radius:8px;background:var(--mg-surface);border:1px solid var(--mg-border);box-shadow:var(--mg-shadow);overflow:hidden}
.mg-panel-head{display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;padding:14px 16px;border-bottom:1px solid var(--mg-border)}
.mg-panel-title{font-size:13px;font-weight:700;color:var(--mg-text)}
.mg-count{color:var(--mg-accent);font-weight:600}
.mg-limit-label{display:flex;align-items:center;gap:6px;font-size:12px;color:var(--mg-text-muted);white-space:nowrap}
.mg-select{height:28px;border-radius:6px;border:1px solid var(--mg-border);background:var(--mg-control);color:var(--mg-text);padding:0 8px;font-size:12px}
.mg-table-wrap{overflow-x:auto}
.mg-table{width:100%;border-collapse:collapse;min-width:760px}
.mg-table th{padding:10px 12px;color:var(--mg-text-muted);font-size:11px;font-weight:600;text-align:left;border-bottom:1px solid var(--mg-border);background:var(--mg-surface-muted)}
.mg-table td{padding:11px 12px;color:var(--mg-text);font-size:12px;border-bottom:1px solid var(--mg-border-soft);vertical-align:middle}
.mg-table tr:nth-child(even) td{background:var(--mg-surface-alt)}
.mg-table tr:hover td{background:var(--mg-surface-hover)}
.mg-status{display:inline-flex;align-items:center;gap:6px;white-space:nowrap}
.mg-dot{display:inline-block;width:7px;height:7px;border-radius:50%;background:#777}
.mg-dot.on{background:var(--mg-success);box-shadow:0 0 0 3px rgba(47,158,68,.14)}
.mg-ip{display:inline-block;border-radius:6px;background:var(--mg-code-bg);color:var(--mg-text);padding:2px 7px;font-family:ui-monospace,SFMono-Regular,Menlo,Monaco,Consolas,monospace;font-size:12px}
.mg-empty{padding:18px 16px;color:var(--mg-text-muted);font-size:12px}
.mg-update-body{display:flex;align-items:center;justify-content:space-between;gap:18px;padding:15px 16px;flex-wrap:wrap}
.mg-update-copy{display:flex;flex-direction:column;gap:5px;min-width:220px;flex:1}
.mg-update-version{font-size:13px;font-weight:700;color:var(--mg-text)}
.mg-update-message{font-size:12px;color:var(--mg-text-muted);line-height:1.6}
.mg-update-actions{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
.mg-update-progress{height:3px;background:var(--mg-border-soft);overflow:hidden}
.mg-update-progress span{display:block;width:0;height:100%;background:var(--mg-info);transition:width .25s ease}
.mg-modal{position:fixed;inset:0;z-index:10000;display:none;align-items:center;justify-content:center;padding:20px;background:rgba(15,23,42,.58)}
.mg-modal.is-open{display:flex}
.mg-modal-dialog{display:flex;flex-direction:column;width:min(620px,100%);max-height:min(80vh,720px);border:1px solid var(--mg-border);border-radius:8px;background:var(--mg-surface);box-shadow:0 20px 48px rgba(15,23,42,.28);overflow:hidden}
.mg-modal-head{display:flex;flex-shrink:0;align-items:center;justify-content:space-between;gap:16px;padding:15px 16px;border-bottom:1px solid var(--mg-border)}
.mg-modal-title{margin:0;min-width:0;overflow-wrap:anywhere;color:var(--mg-text);font-size:15px;font-weight:700;line-height:1.4}
.mg-modal-close{display:inline-flex;align-items:center;justify-content:center;flex:0 0 44px;width:44px;height:44px;padding:0;border:0;background:transparent;color:var(--mg-text-muted);font-size:28px;line-height:1;cursor:pointer}
.mg-modal-close:hover{color:var(--mg-text);background:var(--mg-surface-hover)}
.mg-modal-notes{min-height:0;padding:16px;overflow:auto;white-space:pre-wrap;overflow-wrap:anywhere;color:var(--mg-text-soft);font-size:13px;line-height:1.7;background:var(--mg-surface-muted)}
.mg-modal-actions{display:flex;flex-shrink:0;flex-wrap:wrap;justify-content:flex-end;gap:8px;padding:14px 16px;border-top:1px solid var(--mg-border);background:var(--mg-surface)}
.mg-modal-actions button{min-height:44px}
.mg-modal button:focus{outline:2px solid var(--mg-info);outline-offset:2px}
.mg-uninstall-body{padding:16px;color:var(--mg-text-soft);font-size:13px;line-height:1.7;background:var(--mg-surface-muted)}
.mg-uninstall-body p{margin:0 0 12px}
.mg-uninstall-warning{margin-bottom:14px;padding:11px 12px;border-left:4px solid var(--mg-danger);background:var(--mg-surface);color:var(--mg-text)}
.mg-uninstall-choice{display:flex;align-items:flex-start;gap:10px;padding:12px;border:1px solid var(--mg-border);border-radius:6px;background:var(--mg-surface);color:var(--mg-text);cursor:pointer}
.mg-uninstall-choice input{flex:0 0 auto;width:18px;height:18px;margin:2px 0 0}
.mg-uninstall-detail{margin:8px 0 0;color:var(--mg-text-muted);font-size:12px}
.mg-uninstall-status{min-height:21px;margin-top:10px;color:var(--mg-danger);font-size:12px}
.mg-danger-button{border-color:var(--mg-danger-solid)!important;background:var(--mg-danger-solid)!important;color:#fff!important}
.mg-danger-button:hover{filter:brightness(.94)}
.mg-danger-button:focus{outline-color:var(--mg-danger)!important}
:root[data-darkmode="true"] .mg-wrap{--mg-success:#78c98d;--mg-info:#7db7df;--mg-warning:#d7a64a;--mg-danger:#e58a84;--mg-danger-solid:#a9504d;--mg-muted:#9aa7b3;--mg-link:#7bcf91;--mg-accent:#b69af4;--mg-surface:var(--background-color-medium,#171e26);--mg-surface-muted:var(--background-color-high,#131a22);--mg-surface-alt:var(--background-color-low,#19212a);--mg-surface-hover:#202a34;--mg-control:var(--background-color-high,#111820);--mg-text:var(--text-color-high,#d5dbe3);--mg-text-soft:var(--text-color-high,#c8d0d9);--mg-text-muted:var(--text-color-medium,#9aa7b3);--mg-border:var(--border-color-medium,rgba(148,163,184,.18));--mg-border-soft:var(--border-color-low,rgba(148,163,184,.12));--mg-code-bg:var(--background-color-low,#253142);--mg-shadow:none}
:root[data-darkmode="true"] .mg-map{--mg-danger:#e58a84;--mg-danger-hover:rgba(229,138,132,.1);--mg-danger-border:rgba(229,138,132,.45)}
@media(prefers-color-scheme:dark){
:root:not([data-darkmode]) .mg-wrap{--mg-success:#78c98d;--mg-info:#7db7df;--mg-warning:#d7a64a;--mg-danger:#e58a84;--mg-danger-solid:#a9504d;--mg-muted:#9aa7b3;--mg-link:#7bcf91;--mg-accent:#b69af4;--mg-surface:#171e26;--mg-surface-muted:#131a22;--mg-surface-alt:#19212a;--mg-surface-hover:#202a34;--mg-control:#111820;--mg-text:#d5dbe3;--mg-text-soft:#c8d0d9;--mg-text-muted:#9aa7b3;--mg-border:rgba(148,163,184,.18);--mg-border-soft:rgba(148,163,184,.12);--mg-code-bg:#253142;--mg-shadow:none}
:root:not([data-darkmode]) .mg-map{--mg-danger:#e58a84;--mg-danger-hover:rgba(229,138,132,.1);--mg-danger-border:rgba(229,138,132,.45)}
}
@media(max-width:900px){.mg-status-grid{grid-template-columns:1fr}.mg-card{min-height:auto}}
@media(max-width:640px){.mg-page-head{flex-direction:column;gap:12px}.mg-title-action{width:100%;margin-top:0}.mg-uninstall-trigger{width:100%}.mg-modal{padding:12px}.mg-modal-dialog{max-height:88vh}.mg-modal-actions{display:grid;grid-template-columns:1fr 1fr}.mg-modal-actions button{width:100%;min-width:0}
.mg-table{min-width:0}.mg-table thead{display:none}
.mg-table tbody tr{display:grid;grid-template-columns:minmax(0,1fr) auto;gap:4px 12px;padding:12px 14px;border-bottom:1px solid var(--mg-border-soft)}
.mg-table tbody tr:nth-child(even){background:var(--mg-surface-alt)}
.mg-table td{display:flex;align-items:center;justify-content:space-between;gap:12px;min-width:0;padding:2px 0;border:0!important;background:transparent!important;overflow-wrap:anywhere}
.mg-table td:nth-child(2){order:1;justify-content:flex-start}
.mg-table td:nth-child(1){order:2;justify-content:flex-end}
.mg-table td:nth-child(n+3){order:3;grid-column:1/-1}
.mg-table td:nth-child(3):before{content:"]] .. t_loc .. [["}
.mg-table td:nth-child(4):before{content:"]] .. t_last .. [["}
.mg-table td:nth-child(5):before{content:"]] .. t_domain .. [["}
.mg-table td:nth-child(6):before{content:"]] .. t_count .. [["}
.mg-table td:before{flex:0 0 auto;color:var(--mg-text-muted)}
}
</style>

<div class="mg-wrap">
<div id="mg-title-action" class="mg-title-action" hidden>
<button type="button" id="mg-uninstall-open" class="cbi-button mg-uninstall-trigger" onclick="mgOpenUninstallDialog()">]] .. t_uninstall .. [[</button>
</div>
<div id="mg" class="mg-status-grid">
<div id="mg-ddns-card" class="mg-card" style="--accent:var(--mg-success)">
<div class="mg-card-title">]] .. t_ddns .. [[</div>
<div id="mg-d1" class="mg-card-state">--</div>
<div id="mg-d2" class="mg-card-body"></div>
</div>
<div id="mg-cert-card" class="mg-card" style="--accent:var(--mg-info)">
<div class="mg-card-title">]] .. t_cert .. [[</div>
<div id="mg-a1" class="mg-card-state">--</div>
<div id="mg-a2" class="mg-card-body"></div>
</div>
<div id="mg-proxy-card" class="mg-card" style="--accent:var(--mg-warning)">
<div class="mg-card-title">]] .. t_proxy .. [[</div>
<div id="mg-p1" class="mg-card-state">--</div>
<div id="mg-p2" class="mg-card-body"></div>
</div>
</div>

<div id="mg-update" class="mg-panel">
<div class="mg-panel-head"><div class="mg-panel-title">]] .. t_swupdate .. [[</div></div>
<div class="mg-update-body">
<div class="mg-update-copy">
<div id="mg-u-version" class="mg-update-version">]] .. t_curver .. [[ --</div>
<div id="mg-u-message" class="mg-update-message">]] .. t_readupd .. [[</div>
</div>
<div class="mg-update-actions">
<button type="button" id="mg-u-check" class="cbi-button cbi-button-reload" onclick="mgCheckUpdate()">]] .. t_checkupd .. [[</button>
<button type="button" id="mg-u-apply" class="cbi-button cbi-button-apply" onclick="mgApplyUpdate()" style="display:none">]] .. t_applyupd .. [[</button>
</div>
</div>
<div class="mg-update-progress"><span id="mg-u-progress"></span></div>
</div>

<div id="mg-update-modal" class="mg-modal" role="dialog" aria-modal="true" aria-hidden="true" aria-labelledby="mg-update-modal-title">
<div class="mg-modal-dialog">
<div class="mg-modal-head">
<h3 id="mg-update-modal-title" class="mg-modal-title">]] .. t_updnotes .. [[</h3>
<button type="button" class="mg-modal-close" aria-label="]] .. t_closenotes .. [[" title="]] .. t_closenotes .. [[" onclick="mgCloseUpdateDialog()">&times;</button>
</div>
<div id="mg-update-modal-notes" class="mg-modal-notes" tabindex="0" aria-label="]] .. t_updnotes .. [["></div>
<div class="mg-modal-actions">
<button type="button" class="cbi-button" onclick="mgCloseUpdateDialog()">]] .. t_cancel .. [[</button>
<button type="button" id="mg-update-confirm" class="cbi-button cbi-button-apply" onclick="mgStartUpdate()">]] .. t_confirmupd .. [[</button>
</div>
</div>
</div>

<div id="mg-visitors" class="mg-panel">
<div class="mg-panel-head">
<div class="mg-panel-title">]] .. t_accesslog .. [[ <span id="mg-v-count" class="mg-count"></span></div>
<label class="mg-limit-label">]] .. t_show .. [[
<select id="mg-v-limit" class="mg-select">
<option value="5" selected>5</option>
<option value="20">20</option>
<option value="50">50</option>
</select></label>
</div>
<div id="mg-v-list" class="mg-table-wrap"><div class="mg-empty">]] .. t_loading .. [[</div></div>
</div>

<div id="mg-uninstall-modal" class="mg-modal" role="dialog" aria-modal="true" aria-hidden="true" aria-labelledby="mg-uninstall-modal-title">
<div class="mg-modal-dialog">
<div class="mg-modal-head">
<h3 id="mg-uninstall-modal-title" class="mg-modal-title">]] .. t_uninsttitle .. [[</h3>
<button type="button" id="mg-uninstall-close" class="mg-modal-close" aria-label="]] .. t_closeuninst .. [[" title="]] .. t_closeuninst .. [[" onclick="mgCloseUninstallDialog()">&times;</button>
</div>
<div class="mg-uninstall-body">
<p>]] .. t_uninstdesc .. [[</p>
<div class="mg-uninstall-warning">]] .. t_uninstwarn .. [[</div>
<label class="mg-uninstall-choice" for="mg-uninstall-purge">
<input type="checkbox" id="mg-uninstall-purge" onchange="mgUpdateUninstallChoice()">
<span>]] .. t_purgelabel .. [[</span>
</label>
<p id="mg-uninstall-detail" class="mg-uninstall-detail">]] .. t_keepdetail .. [[</p>
<div id="mg-uninstall-status" class="mg-uninstall-status" role="status" aria-live="polite"></div>
</div>
<div class="mg-modal-actions">
<button type="button" id="mg-uninstall-cancel" class="cbi-button" onclick="mgCloseUninstallDialog()">]] .. t_cancel .. [[</button>
<button type="button" id="mg-uninstall-confirm" class="cbi-button mg-danger-button" onclick="mgStartUninstall()">]] .. t_confirmuninst .. [[</button>
</div>
</div>
</div>
</div>

<script type="text/javascript">
var _geoCache={};
var _geoPending={};
var _visitorLimit='5';
var _visitorGen=0;
var _visitorReq=0;
var _visitorsLoading=false;
var _statusLoading=false;
var _statusLoaded=false;
try{_visitorLimit=localStorage.getItem('mgVisitorLimit')||'5';}catch(e){}
if(_visitorLimit!='5'&&_visitorLimit!='20'&&_visitorLimit!='50')_visitorLimit='5';

// LuCI 的 XHR.get 在网络错误时不会调用回调；统一回调一次，避免按钮和轮询卡住。
function mgGet(url,args,cb){
    var done=false;
    function finish(x,d){if(done)return;done=true;cb(x,d);}
    var p=XHR.get(url,args,finish);
    if(p&&typeof p.catch==='function')p.catch(function(){finish(null,null);});
}

// LuCI 把空 Lua 表编码成 {}，按空列表处理；其他非数组值视为读取失败。
function mgList(value){
    if(Array.isArray(value))return value;
    return value&&typeof value==='object'&&Object.keys(value).length===0?[]:null;
}

function escHtml(s){
    return String(s||'').replace(/[&<>"']/g,function(c){
        return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];
    });
}

function mgColor(name){
    var root=document.querySelector('.mg-wrap');
    if(!root)return'#999';
    return getComputedStyle(root).getPropertyValue('--mg-'+name).trim()||'#999';
}

function fmtT(iso){
    if(!iso)return'--';
    var m=iso.match(/(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2}):(\d{2})/);
    return m?(m[2]+'-'+m[3]+' '+m[4]+':'+m[5]+':'+m[6]):iso;
}

function queryGeo(ip,cb){
    if(_geoCache[ip]){cb(_geoCache[ip]);return;}
    if(_geoPending[ip]){
        _geoPending[ip].push(cb);
        return;
    }
    _geoPending[ip]=[cb];
    mgGet(']] .. gu .. [[',{ip:ip},function(x,d){
        var loc=(d&&d.geo)?d.geo:']] .. t_unknown .. [[';
        var list=_geoPending[ip]||[];
        delete _geoPending[ip];
        if(d&&d.geo)_geoCache[ip]=loc;
        for(var i=0;i<list.length;i++)list[i](loc);
    });
}

function mgGeoHtml(loc){
    return loc?'<span style="font-size:11px">'+escHtml(loc)+'</span>':'<span style="color:'+mgColor('muted')+'">]] .. t_querying .. [[</span>';
}

function loadVisitors(force){
    if(_visitorsLoading&&!force)return;
    _visitorsLoading=true;
    var req=++_visitorReq;
    mgGet(']] .. au .. [[',{limit:_visitorLimit},function(x,d){
        if(req!==_visitorReq)return;
        _visitorsLoading=false;
        var el=document.getElementById('mg-v-list');
        var ct=document.getElementById('mg-v-count');
        var visitors=mgList(d&&d.visitors);
        if(!visitors){
            if(!el.querySelector('table'))el.innerHTML='<div class="mg-empty">]] .. t_readfail .. [[</div>';
            return;
        }
        var gen=++_visitorGen;
        if(visitors.length===0){
            el.innerHTML='<div class="mg-empty">]] .. t_norecord .. [[</div>';
            ct.textContent='';
            return;
        }
        ct.textContent='('+visitors.length+' IPs)';
        var h='<table class="mg-table">';
        h+='<thead><tr><th>]] .. t_status .. [[</th><th>]] .. t_ip .. [[</th><th>]] .. t_loc .. [[</th><th>]] .. t_last .. [[</th><th>]] .. t_domain .. [[</th><th>]] .. t_count .. [[</th></tr></thead><tbody>';
        for(var i=0;i<visitors.length;i++){
            var v=visitors[i];
            var dot=v.online
                ?'<span class="mg-dot on" title="]] .. t_online .. [["></span>'
                :'<span class="mg-dot" title="]] .. t_offline .. [["></span>';
            var stxt=v.online?'<span style="color:'+mgColor('success')+'">]] .. t_online .. [[</span>':'<span style="color:'+mgColor('muted')+'">]] .. t_offline .. [[</span>';
            h+='<tr>';
            h+='<td><span class="mg-status">'+dot+stxt+'</span></td>';
            h+='<td><code class="mg-ip">'+escHtml(v.ip)+'</code></td>';
            h+='<td id="geo-'+i+'">'+mgGeoHtml(_geoCache[v.ip])+'</td>';
            h+='<td style="white-space:nowrap">'+escHtml(fmtT(v.last_time))+'</td>';
            h+='<td>'+escHtml(v.domain)+'</td>';
            h+='<td>'+escHtml(v.count)+'</td>';
            h+='</tr>';
        }
        h+='</tbody></table>';
        el.innerHTML=h;
        // 逐个查询未缓存的归属地（避免并发太多）；表格重绘后旧队列停止写入
        var qi=0;
        function nextGeo(){
            if(gen!==_visitorGen)return;
            while(qi<visitors.length&&_geoCache[visitors[qi].ip])qi++;
            if(qi>=visitors.length)return;
            var idx=qi;qi++;
            queryGeo(visitors[idx].ip,function(loc){
                if(gen!==_visitorGen)return;
                var ge=document.getElementById('geo-'+idx);
                if(ge)ge.innerHTML=mgGeoHtml(loc);
                setTimeout(nextGeo,150);
            });
        }
        nextGeo();
    });
}

var _updatePolling=false;
var _latestUpdate=null;
var _updateDialogOpener=null;
var _confirmedUpdate=null;
var _bodyOverflow='';
var _updateStarting=false;
var _updateStarted=false;
var _updateReloading=false;
var _uninstallDialogOpener=null;
var _uninstallStarting=false;

function mgPreparePageHeader(){
    var action=document.getElementById('mg-title-action');
    var wrap=document.querySelector('.mg-wrap');
    if(!action||!wrap)return;
    var map=wrap;
    while(map&&(' '+map.className+' ').indexOf(' cbi-map ')<0)map=map.parentNode;
    if(!map)return;
    var title=null,description=null;
    for(var i=0;i<map.children.length;i++){
        var child=map.children[i];
        if(!title&&child.tagName&&child.tagName.toLowerCase()==='h2')title=child;
        else if(title&&(' '+child.className+' ').indexOf(' cbi-map-descr ')>=0){description=child;break;}
    }
    if(!title)return;
    var head=document.createElement('div');
    var copy=document.createElement('div');
    head.className='mg-page-head';
    copy.className='mg-page-head-copy';
    map.className+=' mg-map';
    map.insertBefore(head,title);
    head.appendChild(copy);
    copy.appendChild(title);
    if(description)copy.appendChild(description);
    action.hidden=false;
    head.appendChild(action);
}

function mgOpenUninstallDialog(){
    if(_uninstallStarting)return;
    var modal=document.getElementById('mg-uninstall-modal');
    var purge=document.getElementById('mg-uninstall-purge');
    _uninstallDialogOpener=document.getElementById('mg-uninstall-open');
    purge.checked=false;
    document.getElementById('mg-uninstall-status').textContent='';
    mgUpdateUninstallChoice();
    modal.className='mg-modal is-open';
    modal.setAttribute('aria-hidden','false');
    _bodyOverflow=document.body.style.overflow;
    document.body.style.overflow='hidden';
    document.getElementById('mg-uninstall-confirm').focus();
}

function mgCloseUninstallDialog(){
    if(_uninstallStarting)return;
    var modal=document.getElementById('mg-uninstall-modal');
    modal.className='mg-modal';
    modal.setAttribute('aria-hidden','true');
    document.body.style.overflow=_bodyOverflow;
    if(_uninstallDialogOpener)_uninstallDialogOpener.focus();
}

function mgUpdateUninstallChoice(){
    var purge=document.getElementById('mg-uninstall-purge').checked;
    document.getElementById('mg-uninstall-detail').textContent=purge
        ?']] .. t_purgedetail .. [['
        :']] .. t_keepdetail .. [[';
    document.getElementById('mg-uninstall-confirm').textContent=purge?']] .. t_purgeuninst .. [[':']] .. t_confirmuninst .. [[';
}

function mgStartUninstall(){
    if(_uninstallStarting)return;
    var purge=document.getElementById('mg-uninstall-purge').checked?'1':'0';
    var confirm=document.getElementById('mg-uninstall-confirm');
    var status=document.getElementById('mg-uninstall-status');
    _uninstallStarting=true;
    confirm.disabled=true;
    document.getElementById('mg-uninstall-purge').disabled=true;
    document.getElementById('mg-uninstall-cancel').disabled=true;
    document.getElementById('mg-uninstall-close').disabled=true;
    status.textContent=']] .. t_uninststart .. [[';
    XHR.post(']] .. du .. [[',{confirm:'uninstall-minigate',purge:purge},function(x,d){
        if(!d||!d.success){
            _uninstallStarting=false;
            confirm.disabled=false;
            document.getElementById('mg-uninstall-purge').disabled=false;
            document.getElementById('mg-uninstall-cancel').disabled=false;
            document.getElementById('mg-uninstall-close').disabled=false;
            status.textContent=(d&&d.message)||']] .. t_uninstfail .. [[';
            return;
        }
        confirm.textContent=']] .. t_uninstalling .. [[';
        status.textContent=']] .. t_removing .. [[';
        setTimeout(function(){location.href=']] .. services_url .. [[';},3000);
    });
}

function mgRenderUpdate(d){
    if(!d)return;
    _latestUpdate=d;
    var version=document.getElementById('mg-u-version');
    var message=document.getElementById('mg-u-message');
    var check=document.getElementById('mg-u-check');
    var apply=document.getElementById('mg-u-apply');
    var progress=document.getElementById('mg-u-progress');
    var current=d.current||'--';
    version.textContent=']] .. t_curver .. [[ '+current+(d.latest?' · ]] .. t_latestver .. [[ '+d.latest:'');
    message.textContent=d.message||'--';
    message.style.color=d.success===false?mgColor('danger'):(d.status=='success'?mgColor('success'):mgColor('muted'));
    progress.style.width=Math.max(0,Math.min(100,Number(d.progress)||0))+'%';
    progress.style.background=d.success===false?mgColor('danger'):(d.status=='success'?mgColor('success'):mgColor('info'));
    check.disabled=!!d.running;
    apply.disabled=!!d.running;
    document.getElementById('mg-uninstall-open').disabled=!!d.running;
    apply.style.display=d.available?'inline-block':'none';
    if(d.running&&!_updatePolling){
        _updatePolling=true;
        setTimeout(mgLoadUpdate,1200);
    }else if(!d.running){
        _updatePolling=false;
    }
    if(d.status=='success'&&_updateStarted&&!_updateReloading){
        _updateReloading=true;
        setTimeout(function(){location.reload()},3500);
    }
}

function mgLoadUpdate(){
    var keepPolling=_updatePolling;
    mgGet(']] .. uu .. [[',null,function(x,d){
        _updatePolling=false;
        if(d){
            mgRenderUpdate(d);
        }else if(keepPolling){
            _updatePolling=true;
            setTimeout(mgLoadUpdate,2000);
        }
    });
}

function mgCheckUpdate(){
    var check=document.getElementById('mg-u-check');
    check.disabled=true;
    document.getElementById('mg-u-message').textContent=']] .. t_connecting .. [[';
    mgGet(']] .. cu .. [[',null,function(x,d){
        check.disabled=false;
        mgRenderUpdate(d||{success:false,message:']] .. t_checkfail .. [['});
    });
}

function mgAutoCheckUpdate(){
    var check=document.getElementById('mg-u-check');
    check.disabled=true;
    document.getElementById('mg-u-message').textContent=']] .. t_autocheck .. [[';
    mgGet(']] .. xu .. [[',null,function(x,d){
        check.disabled=false;
        mgRenderUpdate(d||{success:false,message:']] .. t_autocheckfail .. [['});
    });
}

function mgApplyUpdate(){
    if(!_latestUpdate||!_latestUpdate.available||!_latestUpdate.latest||_latestUpdate.running||_updateStarting||_confirmedUpdate)return;
    var modal=document.getElementById('mg-update-modal');
    var title=document.getElementById('mg-update-modal-title');
    var notes=document.getElementById('mg-update-modal-notes');
    _updateDialogOpener=document.getElementById('mg-u-apply');
    _confirmedUpdate=_latestUpdate;
    title.textContent=_latestUpdate.release_title||(']] .. t_updateto .. [[ v'+(_latestUpdate.latest||''));
    notes.textContent=_latestUpdate.release_notes||']] .. t_nonotes .. [[';
    modal.className='mg-modal is-open';
    modal.setAttribute('aria-hidden','false');
    _bodyOverflow=document.body.style.overflow;
    document.body.style.overflow='hidden';
    notes.focus();
}

function mgCloseUpdateDialog(){
    var modal=document.getElementById('mg-update-modal');
    modal.className='mg-modal';
    modal.setAttribute('aria-hidden','true');
    document.body.style.overflow=_bodyOverflow;
    _confirmedUpdate=null;
    if(_updateDialogOpener)_updateDialogOpener.focus();
}

function mgStartUpdate(){
    if(!_confirmedUpdate||_updateStarting)return;
    var confirmed=_confirmedUpdate;
    _updateStarting=true;
    mgCloseUpdateDialog();
    var apply=document.getElementById('mg-u-apply');
    apply.disabled=true;
    document.getElementById('mg-u-check').disabled=true;
    document.getElementById('mg-u-message').textContent=']] .. t_updstart .. [[';
    XHR.post(']] .. iu .. [[',{version:confirmed.latest},function(x,d){
        _updateStarting=false;
        if(!d||!d.success){
            confirmed.success=false;
            confirmed.message=(d&&d.message)||']] .. t_updfail .. [[';
            mgRenderUpdate(confirmed);
            return;
        }
        _updateStarted=true;
        _updatePolling=true;
        setTimeout(mgLoadUpdate,700);
    });
}

var updateModal=document.getElementById('mg-update-modal');
var uninstallModal=document.getElementById('mg-uninstall-modal');
if(updateModal){
    updateModal.onclick=function(e){if(e.target===updateModal)mgCloseUpdateDialog();};
}
if(uninstallModal){
    uninstallModal.onclick=function(e){if(e.target===uninstallModal)mgCloseUninstallDialog();};
}
document.addEventListener('keydown',function(e){
    var modal=null;
    if(updateModal&&updateModal.className.indexOf('is-open')>=0)modal=updateModal;
    else if(uninstallModal&&uninstallModal.className.indexOf('is-open')>=0)modal=uninstallModal;
    if(!modal)return;
    if(e.key==='Escape'){
        e.preventDefault();
        if(modal===updateModal)mgCloseUpdateDialog();else mgCloseUninstallDialog();
    }
    if(e.key==='Tab'){
        var items=modal.querySelectorAll('button:not([disabled]),input:not([disabled]),[tabindex="0"]');
        var first=items[0],last=items[items.length-1];
        if(!first)return;
        if(e.shiftKey&&(document.activeElement===first||!modal.contains(document.activeElement))){
            e.preventDefault();last.focus();
        }else if(!e.shiftKey&&(document.activeElement===last||!modal.contains(document.activeElement))){
            e.preventDefault();first.focus();
        }
    }
});

mgPreparePageHeader();

var limitSel=document.getElementById('mg-v-limit');
if(limitSel){
    limitSel.value=_visitorLimit;
    limitSel.onchange=function(){
        _visitorLimit=this.value;
        try{localStorage.setItem('mgVisitorLimit',_visitorLimit);}catch(e){}
        loadVisitors(true);
    };
}

function mgLoadStatus(){
    if(_statusLoading||document.hidden)return;
    _statusLoading=true;
    mgGet(']] .. su .. [[',null,function(x,d){
        _statusLoading=false;
        if(!d){
            if(!_statusLoaded){
                var failed='<span style="color:'+mgColor('danger')+'">]] .. t_status_fail .. [[</span>';
                document.getElementById('mg-d1').innerHTML=failed;
                document.getElementById('mg-a1').innerHTML=failed;
                document.getElementById('mg-p1').innerHTML=failed;
            }
            return;
        }
        _statusLoaded=true;
        mgRenderStatus(d);
    });
}

function mgRenderStatus(d){
var d1=document.getElementById('mg-d1'),d2=document.getElementById('mg-d2');
var card=document.getElementById('mg-ddns-card');
if(d.ddns_list&&d.ddns_list.length>0){
var e=d.ddns_list[0];
var c=e.status=='ok'?mgColor('success'):(e.status=='partial'?mgColor('warning'):(e.enabled=='1'?mgColor('danger'):mgColor('muted')));
var l=e.status=='ok'?'\u2713 ]] .. t_running .. [[':(e.status=='partial'?'\u26a0 ]] .. t_partial .. [[':(e.enabled=='1'?'\u26a0 ]] .. t_error_s .. [[':']] .. t_disabled .. [['));
card.style.setProperty('--accent',c);
d1.innerHTML='<span style="color:'+c+'">'+l+'</span>';
var info=(e.domain||'')+'\n';
if(e.last_ip)info+='A: '+e.last_ip+'\n';
if(e.last_ip6)info+='AAAA: '+e.last_ip6+'\n';
var sm=e.status_msg||'';
if(sm){
    var dupA=e.last_ip&&sm.indexOf('A:'+e.last_ip)>=0;
    var dupAAAA=e.last_ip6&&sm.indexOf('AAAA:'+e.last_ip6)>=0;
    var onlyIpStatus=sm.replace(/A:[^;]+;?/g,'').replace(/AAAA:[^;]+;?/g,'').replace(/\s+/g,'')=='';
    if(!(onlyIpStatus&&(dupA||dupAAAA)))info+=sm+'\n';
}
if(e.last_update)info+=']] .. t_updated .. [[\u200b'+e.last_update+'\n';
if(e.next_sync)info+=']] .. t_next .. [[\u200b'+e.next_sync;
if(d.ddns_list.length>1)info+='\n(+'+(d.ddns_list.length-1)+' more)';
d2.innerHTML=escHtml(info).replace(/\n/g,'<br>');
}else{d1.innerHTML='<span style="color:'+mgColor('muted')+'">]] .. t_notcfg .. [[</span>';d2.textContent='';card.style.setProperty('--accent',mgColor('muted'));}

var a1=document.getElementById('mg-a1'),a2=document.getElementById('mg-a2');
if(d.acme&&d.acme.enabled=='1'){
a1.innerHTML=d.acme.status=='ok'?'<span style="color:'+mgColor('info')+'">\u2713 ]] .. t_valid .. [[</span>':'<span style="color:'+mgColor('danger')+'">'+escHtml(d.acme.status)+'</span>';
a2.innerHTML=escHtml(d.acme.last_domain||'')+(d.acme.cert_expiry?'<br>]] .. t_expires .. [[\u200b'+escHtml(d.acme.cert_expiry):'');
}else{a1.innerHTML='<span style="color:'+mgColor('muted')+'">]] .. t_disabled .. [[</span>';a2.textContent='';}

var p1=document.getElementById('mg-p1'),p2=document.getElementById('mg-p2');
p1.innerHTML=d.proxy_running?'<span style="color:'+mgColor('warning')+'">\u2713 ]] .. t_running .. [[</span>':'<span style="color:'+mgColor('muted')+'">]] .. t_stopped .. [[</span>';
var pinfo='';
if(d.proxy_rules&&d.proxy_rules.length>0){
for(var i=0;i<d.proxy_rules.length;i++){
var r=d.proxy_rules[i];
var url=r.scheme+'://'+r.domain+(r.listen_port!='443'&&r.listen_port!='80'?':'+r.listen_port:'');
var v6tag=r.ipv6_listen=='1'?' <span style="color:'+mgColor('info')+';font-size:10px">[IPv6]</span>':'';
pinfo+='<div><span class="mg-link">'+escHtml(url)+'</span>'+v6tag+' \u2192 '+escHtml(r.target)+'</div>';
}}else if(d.proxy_running){pinfo=']] .. t_nginxrun .. [[';}
p2.innerHTML=pinfo;
}

// 页面在后台时暂停轮询，切回前台立即刷新
mgLoadStatus();
setInterval(mgLoadStatus,6000);
loadVisitors();
setInterval(function(){if(!document.hidden)loadVisitors();},15000);
document.addEventListener('visibilitychange',function(){
    if(document.hidden)return;
    mgLoadStatus();
    loadVisitors();
});
mgAutoCheckUpdate();
</script>
]] end

s = m:section(NamedSection, "global", "global", translate("Global Settings"))
s.anonymous = true
o = s:option(Flag, "enabled", translate("Enable MiniGate"))
o.description = translate("Master switch. Disabling stops DDNS cron, ACME renewal and reverse proxy. Takes effect immediately after save.")
o.rmempty = false

o = s:option(Flag, "ipv6_listen", translate("Reverse proxy listen on IPv6"))
o.description = translate("When enabled, Nginx reverse proxy also listens on IPv6 (listen [::]:port).")
o.rmempty = false
o.default = "0"

return m
