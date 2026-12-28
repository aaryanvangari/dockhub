.pragma library

function request(baseUrl, endpoint, callback) {
    const base = String(baseUrl || "").replace(/\/+$/, "");
    const url = base + endpoint;
    const xhr = new XMLHttpRequest();
    let completed = false;
    const finish = function(result) {
        if (completed)
            return;
        completed = true;
        console.log("[DockHub Glances] <- " + endpoint + " " +
                    (result.success ? result.status : "error") +
                    (result.error ? " " + result.error : ""));
        callback(result);
    };

    console.log("[DockHub Glances] -> GET " + url);
    xhr.onreadystatechange = function() {
        if (xhr.readyState !== XMLHttpRequest.DONE)
            return;
        let data = null;
        try {
            data = xhr.responseText ? JSON.parse(xhr.responseText) : null;
        } catch (error) {
            finish({
                success: false,
                status: xhr.status,
                data: null,
                error: xhr.status >= 400 ? "HTTP " + xhr.status : "Invalid JSON response"
            });
            return;
        }
        finish({
            success: xhr.status >= 200 && xhr.status < 300,
            status: xhr.status,
            data: data,
            error: xhr.status === 0 ? "Server unreachable" : (xhr.status >= 400 ? "HTTP " + xhr.status : "")
        });
    };
    xhr.onerror = function() { finish({ success: false, status: xhr.status, data: null, error: "Network error" }); };
    xhr.ontimeout = function() { finish({ success: false, status: xhr.status, data: null, error: "Request timed out" }); };
    xhr.timeout = 10000;
    try {
        xhr.open("GET", url);
        xhr.setRequestHeader("Accept", "application/json");
        xhr.send();
    } catch (error) {
        finish({ success: false, status: 0, data: null, error: String(error) });
    }
}

function getCpu(baseUrl, callback) { request(baseUrl, "/api/5/cpu", callback); }
function getMemory(baseUrl, callback) { request(baseUrl, "/api/5/mem", callback); }
function getGpu(baseUrl, callback) { request(baseUrl, "/api/5/gpu", callback); }
function getLoad(baseUrl, callback) { request(baseUrl, "/api/5/load", callback); }
function getQuicklook(baseUrl, callback) { request(baseUrl, "/api/5/quicklook", callback); }
function getUptime(baseUrl, callback) { request(baseUrl, "/api/5/uptime", callback); }
function getSwap(baseUrl, callback) { request(baseUrl, "/api/5/memswap", callback); }
function getSensors(baseUrl, callback) { request(baseUrl, "/api/5/sensors", callback); }
function getProcesslist(baseUrl, callback) { request(baseUrl, "/api/5/processlist", callback); }
function getNetwork(baseUrl, callback) { request(baseUrl, "/api/5/network", callback); }
function getDiskio(baseUrl, callback) { request(baseUrl, "/api/5/diskio", callback); }
