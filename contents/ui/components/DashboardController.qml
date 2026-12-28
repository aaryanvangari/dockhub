pragma ComponentBehavior: Bound

import QtQuick
import "../shared" as Shared
import "../DockerApi.js" as DockerApi
import "../Glances.js" as Glances
import "ContainerData.js" as ContainerData

Item {
    id: page
    width: 0
    height: 0

    property var configuration
    property var unixSocketBridge
    property var sshTunnelManager
    property var clipboard: undefined

    property var servers: []
    property var glancesDataByServer: ({})
    property var selectedServer: null
    property string selectedResource: ""
    property var selectedResourceItem: null
    property string detailKind: ""
    property var resourceItems: []
    property var resourceCache: ({})
    property var resourceRequests: ({})
    property var pendingResourceLoad: null
    
    property var pendingStatsQueue: []
    property var statsServer: null
    property var activeStatsRequests: []
    property var statsUpdateBuffer: ({})
    property int statsUpdateCount: 0
    property int listWideStatsInterval: 5000

    readonly property int maxConcurrentStatsRequests: 4
    readonly property int statsUpdateBatchSize: 10

    property bool resourceLoading: false
    property string resourceError: ""
    property int resourcePage: 0
    property int resourcePageSize: 10

    property var containers: []
    property var allContainers: []
    property var visibleContainers: []
    property var statsCache: ({})
    property int statsRevision: 0
    property int currentPage: 0
    property int itemsPerPage: 1
    property int pageContentHeight: 400
    property string containerSearchQuery: ""
    readonly property var filteredContainers: page.visibleContainers
    readonly property int totalPages: Math.max(1, Math.ceil(page.filterContainers(page.allContainers, page.containerSearchQuery).length / Math.max(1, page.itemsPerPage)))
    readonly property int filteredContainerCount: page.filterContainers(page.allContainers, page.containerSearchQuery).length

    property var serverSummary: ({
            stacks: 0,
            containers: 0,
            images: 0,
            volumes: 0,
            networks: 0,
            events: 0,
            running: 0,
            stopped: 0,
            healthy: 0,
            unhealthy: 0
        })

    property string errorText: ""
    property string noticeText: ""
    property string expandedId: ""
    property string expandedNetworkId: ""
    property string expandedVolumeName: ""
    property string expandedImageId: ""
    property string expandedStackName: ""
    property string logsContainerId: ""
    property string logsContainerName: ""

    // Tooltip data: array of { name, running, stopped, paused, restarting, failed }
    property var tooltipData: []
    property bool tooltipDataLoaded: false
    property int tooltipGeneration: 0

    function loadServers() {
        // Stop tunnels belonging to the previous configuration.
        if (page.sshTunnelManager)
            page.sshTunnelManager.stopAllTunnels();
    
        try {
            const configured = JSON.parse(page.configuration.servers || "[]");
            const connConfigured = JSON.parse(page.configuration.connectionType || "[]");
    
            const loadedServers = [];
    
            // Preserve the original index when accessing connection settings.
            for (let i = 0; i < configured.length; ++i) {
                const s = configured[i] || {};
                const c = connConfigured[i] || {};
    
                const connType = c.connectionType || "http";
    
                // Disabled servers are skipped, but their indexes are preserved.
                if (s.enabled === false || !s.name)
                    continue;
    
                // HTTP and socket connections require a host/path.
                // SSH connections use their separate SSH configuration.
                if (connType !== "ssh" && !s.host)
                    continue;
    
                loadedServers.push({
                    serverId: "dockhub-server-" + i,
    
                    name: s.name,
                    url: connType === "ssh" ? "" : s.host,
                    apiPrefix: "",
                    connectionType: connType,
    
                    // SSH configuration
                    sshHost: c.sshHost || "",
                    sshPort: Number(c.sshPort) || 22,
                    sshUser: c.sshUser || "",
                    sshIdentityFile: c.sshIdentityFile || "",
                    sshSocketPath: c.sshSocketPath || "",
                    glancesEnabled: s.glancesEnabled === true,
                    glancesUrl: String(s.glancesUrl || "").replace(/\/+$/, ""),

                    connectionReady: connType !== "ssh",
                    connectionError: "",

                    online: false,
                    running: 0,
                    containers: 0,
                    images: "—",
                    volumes: "—",
                    nodes: "—",
                    cores: "—",
                    totalMemory: "—",
                    operatingSystem: "—",
                    kernelVersion: "—",
                    architecture: "—",
                    dockerRootDir: "—",
                    driver: "—",
                    logDriver: "—",
                    serverVersion: "—",
                    apiVersion: "—",
                    minApiVersion: "—"
                });
            }

            page.servers = loadedServers;
            const glancesStates = ({});
            for (let i = 0; i < loadedServers.length; ++i) {
                const server = loadedServers[i];
                glancesStates[server.serverId] = {
                    enabled: server.glancesEnabled,
                    status: server.glancesEnabled ? "connecting" : "disabled",
                    cpu: { percent: null },
                    memory: { total: null, used: null, available: null, percent: null },
                    load: { min1: null, min5: null, min15: null },
                    logicalCpuCount: null,
                    lastUpdated: null,
                    error: ""
                };
            }
            page.glancesDataByServer = glancesStates;
    
            // Start SSH tunnels after the server list has been populated.
            for (let i = 0; i < loadedServers.length; ++i) {
                const server = loadedServers[i];
    
                if (server.connectionType !== "ssh")
                    continue;
    
                if (!page.sshTunnelManager) {
                    page.updateSshServer(server.serverId, {
                        connectionError: "SSH tunnel manager is unavailable."
                    });
                    continue;
                }
    
                page.sshTunnelManager.startTunnel(
                    server.serverId,
                    server.sshHost,
                    server.sshPort,
                    server.sshUser,
                    server.sshIdentityFile,
                    server.sshSocketPath
                );
            }
    
            // HTTP and socket servers can be refreshed immediately.
            // SSH servers will be refreshed when their tunnels are ready.
            page.refreshDashboard();
            page.refreshAllGlances();
            page.refreshTooltipData();
    
        } catch (e) {
            page.servers = [];
            page.glancesDataByServer = ({});
            page.errorText = Shared.Strings.couldNotReadSavedServerSettings;
            console.error("[DockHub] Could not load servers:", e);
        }
    }

    function reconnectTunnel(serverId) {
        if (!page.sshTunnelManager)
            return;

        // Find the server configuration for this serverId.
        const server = page.servers.find(function (s) {
            return s.serverId === serverId;
        });

        if (!server || server.connectionType !== "ssh")
            return;

        console.log("[DockHub SSH] Re-establishing tunnel for", serverId);

        page.updateSshServer(serverId, {
            connectionReady: false,
            connectionError: "Re-establishing SSH tunnel..."
        });

        page.sshTunnelManager.startTunnel(server.serverId, server.sshHost, server.sshPort, server.sshUser, server.sshIdentityFile, server.sshSocketPath);
    }

    function updateSshServer(serverId, values) {
        const updated = page.servers.slice();
    
        const index = updated.findIndex(function(server) {
            return server.serverId === serverId;
        });
    
        if (index < 0)
            return false;
    
        updated[index] = Object.assign({}, updated[index], values);
    
        page.servers = updated;
    
        // Keep the selected server reference synchronized.
        if (page.selectedServer &&
            page.selectedServer.serverId === serverId) {
            page.selectedServer = updated[index];
        }
    
        return true;
    }

    function updateDashboardServer(index, url, values) {
        const copy = page.servers.slice();

        if (!copy[index] || copy[index].url !== url)
            return;

        copy[index] = Object.assign({}, copy[index], values);
        page.servers = copy;
    }

    function updateGlancesServer(serverId, values) {
        const server = page.servers.find(function(item) { return item.serverId === serverId; });
        if (!server || !server.glancesEnabled)
            return;
        const states = Object.assign({}, page.glancesDataByServer);
        states[serverId] = Object.assign({}, states[serverId], values);
        page.glancesDataByServer = states;
    }

    function glancesStateFor(serverId) {
        return page.glancesDataByServer[serverId] || {
            status: "disabled",
            cpu: { percent: null },
            gpu: { proc_percent: null, mem_percent: null },
            memory: { total: null, used: null, available: null, percent: null },
            swap: { total: null, used: null, free: null, percent: null },
            load: { min1: null, min5: null, min15: null },
            quicklook: { cpu_hz: null, cpu_hz_current: null, cpu_log_cores: null, cpu_phys_cores: null },
            uptime: { seconds: null },
            sensors: [],
            processes: [],
            networks: [],
            diskio: [],
            logicalCpuCount: null,
            physicalCpuCount: null,
            error: ""
        };
    }

    function currentGlancesServer(serverId, glancesUrl) {
        const server = page.servers.find(function(item) { return item.serverId === serverId; });
        return server && server.glancesEnabled && server.glancesUrl === glancesUrl ? server : null;
    }

    function pick(object, keys) {
        var result = {};
    
        for (var i = 0; i < keys.length; i++) {
            var key = keys[i];
    
            if (key in object) {
                result[key] = object[key];
            }
        }
    
        return result;
    }

    function refreshGlances(serverId) {
        const server = page.servers.find(function(item) { return item.serverId === serverId; });
        if (!server || !server.glancesEnabled)
            return;
        if (!server.glancesUrl) {
            page.updateGlancesServer(serverId, { status: "error", error: Shared.Strings.glancesUrlRequired });
            return;
        }
        let successes = 0;
        let failures = 0;
        let lastError = "";
        const completed = function(result) {
            if (result.success) successes++;
            else {
                failures++;
                lastError = Shared.Strings.glancesConnectionFailed;
            }
            if (successes > 0)
                page.updateGlancesServer(serverId, { status: "connected", error: "", lastUpdated: Date.now() });
            else if (failures === 3)
                page.updateGlancesServer(serverId, { status: "disconnected", error: lastError });
        };
        Glances.getCpu(server.glancesUrl, function(result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl)) return;
            let values = {};
            if (result.success && result.data) {
                const cpu = result.data;
                const percent = cpu.total !== undefined ? cpu.total : (cpu.cpu_percent !== undefined ? cpu.cpu_percent : cpu.percent);
                if (percent !== undefined && percent !== null && isFinite(Number(percent))) values.percent = Number(percent);
                const count = cpu.cpucore !== undefined ? cpu.cpucore : (cpu.logical_cpu !== undefined ? cpu.logical_cpu : (cpu.cpu_count !== undefined ? cpu.cpu_count : cpu.cpu_number));
                if (count !== undefined && count !== null && isFinite(Number(count))) values.logicalCpuCount = Number(count);
                if (Object.keys(values).length) {
                    const update = { cpu: Object.assign({}, page.glancesStateFor(serverId).cpu, values) };
                    if (values.logicalCpuCount !== undefined) update.logicalCpuCount = values.logicalCpuCount;
                    page.updateGlancesServer(serverId, update);
                }
            }
            completed(result);
        });
        Glances.getGpu(server.glancesUrl, function(result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl)) return;
            let values = {};
            if (result.success && result.data) {
                const gpu = result.data.data?.[0];
                const percent = gpu.proc !== undefined ? gpu.proc : 0;
                if (percent !== undefined && percent !== null && isFinite(Number(percent))) values.proc_percent = Number(percent);
                const mem_percent = gpu.mem !== undefined ? gpu.mem : 0;
                if (mem_percent !== undefined && mem_percent !== null && isFinite(Number(mem_percent))) values.mem_percent = Number(mem_percent);
                if (Object.keys(values).length) {
                    const update = { gpu: Object.assign({}, page.glancesStateFor(serverId).gpu, values) };
                    page.updateGlancesServer(serverId, update);
                }
            }
            completed(result);
        });
        Glances.getMemory(server.glancesUrl, function(result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl)) return;
            if (result.success && result.data) {
                const m = result.data;
                const current = page.glancesStateFor(serverId).memory;
                const values = {};
                ["total", "used", "available", "percent"].forEach(function(key) {
                    if (m[key] !== undefined && m[key] !== null && isFinite(Number(m[key]))) values[key] = Number(m[key]);
                });
                if (values.used === undefined && values.total !== undefined && values.available !== undefined)
                    values.used = values.total - values.available;
                if (values.percent === undefined && values.total > 0 && values.available !== undefined) values.percent = (values.total - values.available) * 100 / values.total;
                if (Object.keys(values).length) page.updateGlancesServer(serverId, { memory: Object.assign({}, current, values) });
            }
            completed(result);
        });
        Glances.getLoad(server.glancesUrl, function(result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl)) return;
            if (result.success && result.data) {
                const d = result.data;
                const load = {};
                [["min1", "min1"], ["min5", "min5"], ["min15", "min15"]].forEach(function(pair) {
                    const value = d[pair[0]] !== undefined ? d[pair[0]] : d[pair[1]];
                    if (value !== undefined && value !== null && isFinite(Number(value))) load[pair[0]] = Number(value);
                });
                // Glances may expose the values under minute labels.
                ["min1", "min5", "min15"].forEach(function(key) {
                    const alias = d[key.replace("min", "") + "m"];
                    if (load[key] === undefined && alias !== undefined && alias !== null && isFinite(Number(alias))) load[key] = Number(alias);
                });
                const update = {};
                if (Object.keys(load).length) update.load = Object.assign({}, page.glancesStateFor(serverId).load, load);
                if (Object.keys(update).length) page.updateGlancesServer(serverId, update);
            }
            completed(result);
        });
        Glances.getQuicklook(server.glancesUrl, function(result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl)) return;
            if (result.success && result.data) {
                const m = result.data;
                const current = page.glancesStateFor(serverId).quicklook;
                const values = {};
                ["cpu_hz", "cpu_hz_current", "cpu_log_core", "cpu_phys_core"].forEach(function(key) {
                    if (m[key] !== undefined && m[key] !== null && isFinite(Number(m[key]))) values[key] = Number(m[key]);
                });
                if (Object.keys(values).length) page.updateGlancesServer(serverId, { quicklook: Object.assign({}, current, values) });
            }
            completed(result);
        });
        Glances.getSwap(server.glancesUrl, function(result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl)) return;
            if (result.success && result.data) {
                const m = result.data;
                const current = page.glancesStateFor(serverId).swap;
                const values = {};
                ["total", "used", "free", "percent"].forEach(function(key) {
                    if (m[key] !== undefined && m[key] !== null && isFinite(Number(m[key]))) values[key] = Number(m[key]);
                });
                if (Object.keys(values).length) page.updateGlancesServer(serverId, { swap: Object.assign({}, current, values) });
            }
            completed(result);
        });
        Glances.getUptime(server.glancesUrl, function(result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl)) return;
            if (result.success && result.data) {
                const m = result.data;
                const current = page.glancesStateFor(serverId).uptime;
                const values = {};
                ["seconds"].forEach(function(key) {
                    if (m[key] !== undefined && m[key] !== null && isFinite(Number(m[key]))) values[key] = Number(m[key]);
                });
                if (Object.keys(values).length) page.updateGlancesServer(serverId, { uptime: Object.assign({}, current, values) });
            }
            completed(result);
        });
        Glances.getSensors(server.glancesUrl, function (result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl))
                return;
            if (result.success && result.data) {
                const m = result.data;
                const current = page.glancesStateFor(serverId).sensors;
                const values = [];
                Object.keys(m.data).forEach(function (sensorKey) {
                    const sensorItem = m.data[sensorKey];
                    const sensorPartialItem = {};
                    ["value"].forEach(function (key) {
                        if (sensorItem[key] !== undefined && sensorItem[key] !== null && isFinite(Number(sensorItem[key])))
                            sensorPartialItem[key] = Number(sensorItem[key]);
                    });
                    ["label", "unit"].forEach(function (key) {
                        if (sensorItem[key] !== undefined && sensorItem[key] !== null)
                            sensorPartialItem[key] = sensorItem[key];
                    });
                    values.push(sensorPartialItem);
                });
                if (Object.keys(values).length)
                    page.updateGlancesServer(serverId, {
                        sensors: Object.assign([], current, values)
                    });
            }
            completed(result);
        });
        Glances.getProcesslist(server.glancesUrl, function (result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl))
                return;
            if (result.success && result.data) {
                const m = result.data;
                const current = page.glancesStateFor(serverId).processes;
                const values = [];
                Object.keys(m.data).forEach(function (processKey) {
                    const processItem = m.data[processKey];
                    const processPartialItem = {};
                    // Getting necessary values from process item
                    ["pid", "cpu_percent", "memory_percent"].forEach(function (key) {
                        if (processItem[key] !== undefined && processItem[key] !== null && isFinite(Number(processItem[key])))
                            processPartialItem[key] = Number(processItem[key]);
                    });
                    ["name"].forEach(function (key) {
                        if (processItem[key] !== undefined && processItem[key] !== null)
                            processPartialItem[key] = processItem[key];
                    });
                    // Resident memory from memory_info segment
                    ["rss"].forEach(function (key) {
                        if (processItem["memory_info"][key] !== undefined && processItem["memory_info"][key] !== null)
                            processPartialItem[key] = processItem["memory_info"][key];
                    });
                    ["cmdline"].forEach(function (key) {
                        if (processItem[key] !== undefined && processItem[key] !== null)
                            processPartialItem[key] = processItem[key].join(" ");
                    });
                    values.push(processPartialItem);
                });
                if (Object.keys(values).length) page.updateGlancesServer(serverId, { processes: Object.assign([], current, values) });
            }
            completed(result);
        });
        Glances.getDiskio(server.glancesUrl, function (result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl))
                return;
            if (result.success && result.data) {
                const m = result.data;
                const current = page.glancesStateFor(serverId).diskio;
                const values = [];
                Object.keys(m.data).forEach(function (diskioKey) {
                    const diskioItem = m.data[diskioKey];
                    const selectedDiskio = page.pick(diskioItem, [
                        "disk_name",
                        "read_count",
                        "write_count",
                        "read_bytes",
                        "write_bytes",
                        "read_bytes_cumul",
                        "write_bytes_cumul"
                    ]);
                    values.push(selectedDiskio);
                });
                if (Object.keys(values).length) page.updateGlancesServer(serverId, { diskio: Object.assign([], current, values) });
            }
            completed(result);
        });
        Glances.getNetwork(server.glancesUrl, function (result) {
            if (!page.currentGlancesServer(serverId, server.glancesUrl))
                return;
            if (result.success && result.data) {
                const m = result.data;
                const current = page.glancesStateFor(serverId).networks;
                const values = [];
                Object.keys(m.data).forEach(function (networkKey) {
                    const networkItem = m.data[networkKey];
                    const selectedNetwork = page.pick(networkItem, [
                        "interface_name",
                        "bytes_recv",
                        "bytes_sent",
                        "bytes_recv_cumul",
                        "bytes_sent_cumul",
                        "is_up"
                    ]);
                    values.push(selectedNetwork);
                });
                if (Object.keys(values).length) page.updateGlancesServer(serverId, { networks: Object.assign([], current, values) });
            }
            completed(result);
        });
    }

    function refreshAllGlances() {
        for (let i = 0; i < page.servers.length; ++i)
            if (page.servers[i].glancesEnabled) page.refreshGlances(page.servers[i].serverId);
    }

    function mergeResourceItems(resource, incomingItems, previousItems) {
        if (!Array.isArray(previousItems) || previousItems.length === 0)
            return incomingItems;

        const previousById = ({});

        for (let i = 0; i < previousItems.length; ++i) {
            const item = previousItems[i] || {};
            const id = resource === "Volumes" ? (item.Name || item.name) : (item.Id || item.ID);

            if (id)
                previousById[String(id)] = item;
        }

        return incomingItems.map(function (item) {
            const id = resource === "Volumes" ? (item.Name || item.name) : (item.Id || item.ID);

            const previous = id ? previousById[String(id)] : null;

            return previous ? Object.assign({}, previous, item) : item;
        });
    }

    function requestResourceData(server, resource, callback, forceRefresh) {
        const key = server.url + "|" + resource;
        const cached = page.resourceCache[key];

        if (!forceRefresh && cached) {
            callback({
                success: true,
                data: cached.data
            });
            return;
        }

        const existing = page.resourceRequests[key];

        if (existing) {
            existing.callbacks.push(callback);
            return;
        }

        const requests = Object.assign({}, page.resourceRequests);
        requests[key] = {
            callbacks: [callback]
        };
        page.resourceRequests = requests;

        const finish = function (result) {
            let items = [];

            if (result.success) {
                if (resource === "Images")
                    items = result.data || [];
                else if (resource === "Volumes")
                    items = result.data && result.data.Volumes || [];
                else if (resource === "Networks")
                    items = result.data || [];
                else if (resource === "Events")
                    items = page.parseEvents(result.data);

                const cachedResource = page.resourceCache[key];

                const previousItems = page.selectedServer && page.selectedServer.url === server.url && page.selectedResource === resource ? page.resourceItems : (cachedResource ? cachedResource.data : []);

                items = page.mergeResourceItems(resource, items, previousItems);

                const cache = Object.assign({}, page.resourceCache);
                cache[key] = {
                    data: items,
                    updatedAt: Date.now()
                };
                page.resourceCache = cache;

                if (page.selectedServer && page.selectedServer.url === server.url && page.selectedResource === resource) {
                    page.resourceItems = items;
                    page.resourceLoading = false;
                    page.resourceError = "";
                }
            }

            const pending = page.resourceRequests[key];
            const callbacks = pending ? pending.callbacks.slice() : [callback];

            const remaining = Object.assign({}, page.resourceRequests);
            delete remaining[key];
            page.resourceRequests = remaining;

            const normalized = {
                success: result.success,
                data: items,
                error: result.error
            };

            for (let i = 0; i < callbacks.length; ++i)
                callbacks[i](normalized);
        };

        if (resource === "Images")
            DockerApi.images(server, finish, unixSocketBridge);
        else if (resource === "Volumes")
            DockerApi.volumes(server, finish, unixSocketBridge);
        else if (resource === "Networks")
            DockerApi.networks(server, finish, unixSocketBridge);
        else if (resource === "Events") {
            const now = Math.floor(Date.now() / 1000);
            DockerApi.events(server, now - 86400, now + 1, finish, unixSocketBridge);
        } else {
            finish({
                success: false,
                error: Shared.Strings.resourceError(resource)
            });
        }
    }

    // SSH servers that have no tunnel yet are left out of this pass. They join
    // the next one when their tunnel becomes ready.
    function refreshTooltipData() {
        const targets = [];

        for (let i = 0; i < page.servers.length; ++i) {
            const server = page.servers[i];

            if (!server.connectionReady || !server.url)
                continue;

            targets.push(server);
        }

        if (targets.length === 0) {
            page.tooltipData = [];
            page.tooltipDataLoaded = false;
            return;
        }

        // Only the newest batch may publish results; stale callbacks are dropped.
        page.tooltipGeneration = page.tooltipGeneration + 1;
        const generation = page.tooltipGeneration;

        const result = new Array(targets.length);
        let pending = targets.length;

        for (let i = 0; i < targets.length; ++i) {
            const server = targets[i];
            const serverIndex = i;

            result[i] = {
                name: server.name,
                running: 0,
                stopped: 0,
                paused: 0,
                restarting: 0,
                failed: 0,
                online: false
            };

            // Always attempt the containers request — don't gate on server.online
            // because online is set asynchronously by info callbacks.
            // If the request fails, we mark the server as offline.
            DockerApi.containers(server, true, function (containerResult) {
                if (generation !== page.tooltipGeneration)
                    return;

                // The HTTP transport returns a JS array, while the Unix bridge
                // can expose the JSON body as text (or a Qt list variant).
                // Normalize both forms before checking the container list.
                let containers = containerResult.data;
                if (typeof containers === "string") {
                    try {
                        containers = JSON.parse(containers);
                    } catch (error) {
                        containers = null;
                    }
                }

                if (containerResult.success && containers !== null && containers !== undefined &&
                    typeof containers.length === "number") {
                    let running = 0, stopped = 0, paused = 0, restarting = 0, failed = 0;

                    for (let j = 0; j < containers.length; ++j) {
                        const c = containers[j];
                        const state = c.State || "";

                        if (state === "running")
                            ++running;
                        else if (state === "paused")
                            ++paused;
                        else if (state === "restarting")
                            ++restarting;
                        else if (state === "exited" || state === "created" || state === "dead") {
                            const exitCode = (c.Status || "").indexOf("exited") >= 0 ? parseInt(String(c.Status).match(/exited with code (\d+)/)?.[1] || "0") : 0;
                            if (exitCode !== 0)
                                ++failed;
                            else
                                ++stopped;
                        } else {
                            ++stopped;
                        }
                    }

                    result[serverIndex] = {
                        name: server.name,
                        running: running,
                        stopped: stopped,
                        paused: paused,
                        restarting: restarting,
                        failed: failed,
                        online: true
                    };
                } else {
                    console.log("[DockHub Tooltip] " + server.name + " containers unavailable: " +
                                (containerResult.error || (containerResult.success
                                    ? "unexpected response body (" + typeof containerResult.data + ")"
                                    : "request failed")));

                    result[serverIndex] = {
                        name: server.name,
                        running: 0,
                        stopped: 0,
                        paused: 0,
                        restarting: 0,
                        failed: 0,
                        online: false
                    };
                }

                if (--pending === 0) {
                    page.tooltipData = result.slice();
                    page.tooltipDataLoaded = true;
                }
            }, unixSocketBridge);
        }
    }

    function refreshDashboard() {
        if (page.selectedServer !== null)
            return;
        for (let i = 0; i < servers.length; ++i) {
            const server = servers[i];
            const serverIndex = i;
            // SSH servers must have an established tunnel before API requests.
            // If the tunnel is disconnected, try to re-establish it.
            if (!server.connectionReady || !server.url) {
                if (server.connectionType === "ssh")
                    page.reconnectTunnel(server.serverId);
                continue;
            }

            page.updateDashboardServer(serverIndex, server.url, {
                lastUpdated: Date.now()
            });

            DockerApi.info(server, function (result) {
                if (result.success && result.data) {
                    const info = result.data;

                    page.updateDashboardServer(serverIndex, server.url, {
                        online: true,
                        containers: info.Containers !== undefined ? Number(info.Containers) : 0,
                        running: info.ContainersRunning !== undefined ? Number(info.ContainersRunning) : 0,
                        images: info.Images !== undefined ? String(info.Images) : "—",
                        nodes: info.Swarm && info.Swarm.Nodes !== undefined ? String(info.Swarm.Nodes) : "0",
                        cores: info.NCPU !== undefined ? String(info.NCPU) : "—",
                        totalMemory: info.MemTotal ? ContainerData.formatBytes(info.MemTotal) : "—",
                        operatingSystem: info.OperatingSystem || "—",
                        kernelVersion: info.KernelVersion || "—",
                        architecture: info.Architecture || "—",
                        dockerRootDir: info.DockerRootDir || "—",
                        driver: info.Driver || "—",
                        logDriver: info.LoggingDriver || "—",
                        serverVersion: info.ServerVersion || "—"
                    });
                } else {
                    page.updateDashboardServer(serverIndex, server.url, {
                        online: false
                    });
                }
            }, unixSocketBridge);

            DockerApi.version(server, function (result) {
                if (!result.success || !result.data)
                    return;

                page.updateDashboardServer(serverIndex, server.url, {
                    apiVersion: result.data.ApiVersion || "—",
                    minApiVersion: result.data.MinAPIVersion || "—"
                });
            }, unixSocketBridge);

            if (page.configuration.showServerImages) {
                DockerApi.images(server, function (result) {
                    if (result.success && Array.isArray(result.data))
                        page.updateDashboardServer(serverIndex, server.url, {
                            images: String(result.data.length)
                        });
                }, unixSocketBridge);
            } else {
                page.updateDashboardServer(serverIndex, server.url, {
                    images: "—"
                });
            }

            if (page.configuration.showServerVolumes) {
                DockerApi.volumes(server, function (result) {
                    const volumes = result.success && result.data && Array.isArray(result.data.Volumes) ? result.data.Volumes : [];

                    if (result.success)
                        page.updateDashboardServer(serverIndex, server.url, {
                            volumes: String(volumes.length)
                        });
                }, unixSocketBridge);
            } else {
                page.updateDashboardServer(serverIndex, server.url, {
                    volumes: "—"
                });
            }
        }
    }

    function openServer(server) {
        page.stopStatsPolling();
        if (server.connectionType === "ssh" &&
            !server.connectionReady) {
            page.errorText = server.connectionError ||
                             "SSH tunnel is not ready yet.";
            return;
        }
        selectedServer = server;
        if (server.glancesEnabled) page.refreshGlances(server.serverId);
        logsContainerId = "";
        logsContainerName = "";
        selectedResource = "";
        containerSearchQuery = "";
        errorText = "";
        noticeText = "";
        expandedId = "";

        serverSummary = ({
                stacks: 0,
                containers: 0,
                images: 0,
                volumes: 0,
                networks: 0,
                events: 0,
                running: 0,
                stopped: 0,
                healthy: 0,
                unhealthy: 0
            });

        refreshContainers();
    }

    function openResource(resource, forceRefresh, resourceData) {
        if (!selectedServer)
            return;
    
        const server = selectedServer;
    
        if (resource === "Logs") {
            // Cancel a resource load that has been queued but not started.
            page.pendingResourceLoad = null;
            resourceRequestStartTimer.stop();
    
            // Set the log target before activating the Logs resource.
            page.logsContainerId = resourceData ? String(resourceData.id || "") : "";
            page.logsContainerName = resourceData ? String(resourceData.name || "") : "";
    
            page.resourcePage = 0;
            page.resourceItems = [];
            page.resourceError = "";
            page.resourceLoading = false;
    
            page.expandedNetworkId = "";
            page.expandedVolumeName = "";
            page.expandedImageId = "";
            page.expandedStackName = "";
    
            page.selectedResource = "Logs";
    
            // Discard queued dashboard stats while Logs is active.
            page.pendingStatsQueue = [];
            page.statsServer = null;
            statsRefreshTimer.stop();
    
            return;
        }
    
        const cacheKey = server.url + "|" + resource;
        const cached = page.resourceCache[cacheKey];
        const refreshInterval = Math.max(1, Number(page.configuration.updateInterval || 30)) * 1000;
        const cacheIsFresh = cached && Date.now() - Number(cached.updatedAt || 0) < refreshInterval;
    
        selectedResource = resource;
        selectedResourceItem = null;
        resourcePage = 0;
        expandedNetworkId = "";
        expandedVolumeName = "";
        expandedImageId = "";
        expandedStackName = "";
    
        resourceItems = cached ? cached.data : [];
        resourceError = "";
        resourceLoading = !cached;
    
        const applyResult = function (result) {
            if (!page.selectedServer ||
                page.selectedServer.url !== server.url ||
                page.selectedResource !== resource) {
                return;
            }
    
            page.resourceLoading = false;
    
            if (!result.success) {
                page.resourceError = result.error || Shared.Strings.resourceError(resource);
                return;
            }
    
            page.resourceItems = result.data || [];
        };
    
        if (resource === "Stacks") {
            page.resourceItems = page.buildStackItems(page.containers);
            page.resourceLoading = false;
        } else if (forceRefresh || !cacheIsFresh) {
            page.pendingResourceLoad = {
                server: server,
                resource: resource,
                callback: applyResult,
                force: !!forceRefresh
            };
            resourceRequestStartTimer.restart();
        }
    }

    function openResourceDetail(item) {
        selectedResourceItem = item;
        const resource = selectedResource;
        if (resource === "Networks") {
            page.expandedNetworkId = "";
            page.toggleNetworkExpanded(item);
        } else if (resource === "Images") {
            page.expandedImageId = "";
            page.toggleImageExpanded(item);
        } else if (resource === "Volumes") {
            page.expandedVolumeName = "";
            page.toggleVolumeExpanded(item);
        } else if (resource === "Stacks") {
            page.expandedStackName = item.name;
        }
        detailKind = resource;
    }

    function closeResourceDetail() {
        selectedResourceItem = null;
        detailKind = "";
        expandedId = "";
        expandedNetworkId = "";
        expandedImageId = "";
        expandedVolumeName = "";
        expandedStackName = "";
    }

    function openContainerDetail(container) {
        selectedResourceItem = container;
        expandedId = "";
        detailKind = "Containers";
        page.toggleExpanded(container);
    }

    function currentDetailItem() {
        if (!selectedResourceItem)
            return ({});
        const collection = detailKind === "Containers" ? containers : resourceItems;
        const key = detailKind === "Containers" || detailKind === "Images" || detailKind === "Networks"
            ? "Id" : "name";
        const wanted = detailKind === "Volumes"
            ? (selectedResourceItem.Name || selectedResourceItem.name)
            : (selectedResourceItem[key] || selectedResourceItem.Id);
        for (let i = 0; i < collection.length; ++i) {
            const candidate = collection[i];
            const value = detailKind === "Volumes"
                ? (candidate.Name || candidate.name)
                : (candidate[key] || candidate.Id);
            if (value === wanted)
                return candidate;
        }
        return selectedResourceItem || ({});
    }

    function detailDisplayName() {
        const item = currentDetailItem();
        if (detailKind === "Containers")
            return ContainerData.containerName(item);
        if (detailKind === "Images") {
            const tags = item.RepoTags || [];
            return tags.length && tags[0] !== "<none>:<none>" ? tags[0] : String(item.Id || "—").slice(0, 19);
        }
        return String(item.Name || item.name || item.Id || item.ID || "—");
    }

    function refreshContainerDetail() {
        const server = selectedServer;
        const selected = currentDetailItem();
        const id = String(selected.Id || "");
        if (!server || !id || detailKind !== "Containers")
            return;

        const updated = containers.slice();
        for (let i = 0; i < updated.length; ++i) {
            if (updated[i].Id === id) {
                updated[i] = Object.assign({}, updated[i], {
                    inspectLoading: true,
                    inspectError: ""
                });
                setContainers(updated);
                break;
            }
        }

        DockerApi.inspectContainer(server, id, function (result) {
            if (!page.selectedServer || page.selectedServer.url !== server.url ||
                page.detailKind !== "Containers" || !page.selectedResourceItem ||
                page.selectedResourceItem.Id !== id)
                return;

            const current = page.containers.slice();
            for (let i = 0; i < current.length; ++i) {
                if (current[i].Id === id) {
                    current[i] = Object.assign({}, current[i], {
                        inspect: result.success ? result.data : current[i].inspect,
                        inspectLoading: false,
                        inspectError: result.success ? "" : (result.error || Shared.Strings.couldNotLoadContainers)
                    });
                    page.setContainers(current);
                    break;
                }
            }
        }, unixSocketBridge);

        if (ContainerData.isRunning(selected))
            queueStatsRequest(server, id);
    }

    function volumeIsUsed(volume) {
        const name = String(volume.Name || volume.name || "");
        if (!name)
            return false;
        for (let i = 0; i < containers.length; ++i) {
            const mounts = containers[i].Mounts || [];
            for (let j = 0; j < mounts.length; ++j) {
                const mount = mounts[j];
                if (mount.Type === "volume" && (mount.Name === name || mount.Source === name))
                    return true;
            }
        }
        return false;
    }

    function refreshCurrentResource() {
        if (!page.selectedServer ||
            page.selectedResource === "" ||
            page.selectedResource === "Logs") {
            return;
        }

        // If the SSH tunnel is disconnected, re-establish it before proceeding.
        if (page.selectedServer.connectionType === "ssh" && !page.selectedServer.connectionReady) {
            page.errorText = "Re-establishing SSH tunnel...";
            page.reconnectTunnel(page.selectedServer.serverId);
            return;
        }

        if (page.selectedResource === "Stacks") {
            page.refreshContainers(false, false, false);
            return;
        }

        const server = page.selectedServer;
        const resource = page.selectedResource;

        page.requestResourceData(server, resource, function (result) {
            if (!page.selectedServer || page.selectedServer.url !== server.url || page.selectedResource !== resource)
                return;

            if (!result.success) {
                page.resourceError = result.error || Shared.Strings.resourceError(resource);
                return;
            }

            page.resourceError = "";
            page.resourceItems = result.data || [];
        }, true);
    }

    function parseEvents(data) {
        let events = [];

        if (Array.isArray(data))
            events = data;
        else if (typeof data === "string") {
            const lines = data.split(/\r?\n/);

            for (let i = 0; i < lines.length; ++i) {
                if (!lines[i].trim())
                    continue;

                try {
                    events.push(JSON.parse(lines[i]));
                } catch (e) {}
            }
        } else if (data && typeof data === "object") {
            events = [data];
        }

        return events.sort(function (left, right) {
            const leftTime = Number(left.time || left.Time || 0);
            const rightTime = Number(right.time || right.Time || 0);
            return rightTime - leftTime;
        });
    }

    function buildStackItems(containerList) {
        const stacks = ({});

        for (let i = 0; i < containerList.length; ++i) {
            const container = containerList[i];
            const labels = container.Labels || {};
            const name = labels["com.docker.compose.project"] || labels["com.docker.stack.namespace"];

            if (!name)
                continue;

            if (!stacks[name]) {
                stacks[name] = {
                    name: name,
                    containers: 0,
                    running: 0,
                    containerItems: []
                };
            }

            ++stacks[name].containers;
            stacks[name].containerItems.push(container);

            if (container.State === "running")
                ++stacks[name].running;
        }

        return Object.keys(stacks).sort().map(function (name) {
            return stacks[name];
        });
    }

    function setContainers(containerList) {
        page.containers = containerList;

        if (page.selectedResource === "Stacks")
            page.resourceItems = page.buildStackItems(containerList);
    }

    function recomputeVisibleContainers(resetPage, scheduleStats) {
        const filtered = page.filterContainers(page.allContainers, page.containerSearchQuery);
        if (resetPage) page.currentPage = 0;
        const maxPage = Math.max(0, Math.ceil(filtered.length / Math.max(1, page.itemsPerPage)) - 1);
        page.currentPage = Math.min(page.currentPage, maxPage);
        page.visibleContainers = filtered.slice(page.currentPage * page.itemsPerPage,
                                                (page.currentPage + 1) * page.itemsPerPage);
        if (scheduleStats !== false)
            page.scheduleVisibleStats(false);
    }

    function setPageSize(height, delegateHeight) {
        page.pageContentHeight = height;
        if (!(delegateHeight > 0)) return;
        const count = Math.max(1, Math.floor(height / Math.max(1, delegateHeight + 2)));
        if (count === page.itemsPerPage) return;
        page.itemsPerPage = count;
        page.recomputeVisibleContainers(false);
    }

    function goToPage(index) {
        const next = Math.max(0, Math.min(index, page.totalPages - 1));
        if (next === page.currentPage) return;
        ++page.statsGeneration;
        page.currentPage = next;
        page.recomputeVisibleContainers(false);
    }

    property int statsGeneration: 0
    function scheduleVisibleStats(force) {
        const server = page.selectedServer;
        if (!server || page.selectedResource !== "") return;
        ++page.statsGeneration;
        const generation = page.statsGeneration;
        page.pendingStatsQueue = [];
        page.statsServer = server;
        const requests = [];
        for (let i = 0; i < page.visibleContainers.length; ++i) {
            const c = page.visibleContainers[i];
            if (c.State !== "running") continue;
            const active = page.activeStatsRequests.some(function(request) {
                return request.url === server.url && request.id === c.Id;
            });
            if (active) continue;
            const key = server.serverId + "|" + c.Id;
            const cached = page.statsCache[key];
            if (!force && cached && Date.now() - cached.lastUpdated < 5000) {
                page.applyStats(c.Id, cached.data);
                continue;
            }
            requests.push({id: c.Id, generation: generation, key: key});
        }
        page.pendingStatsQueue = requests;
        statsRefreshTimer.restart();
    }

    function applyStats(id, stats) {
        let found = false;
        for (let i = 0; i < page.allContainers.length; ++i) {
            if (page.allContainers[i].Id !== id) continue;
            page.allContainers[i].stats = stats;
            found = true;
            break;
        }
        if (!found) return;
        for (let i = 0; i < page.containers.length; ++i) {
            if (page.containers[i].Id === id)
                page.containers[i].stats = stats;
        }
        for (let i = 0; i < page.visibleContainers.length; ++i) {
            if (page.visibleContainers[i].Id === id)
                page.visibleContainers[i].stats = stats;
        }
        ++page.statsRevision;
    }

    function containerById(id) {
        // Dependents read statsRevision to refresh bindings without resetting the ListView model.
        const revision = page.statsRevision;
        for (let i = 0; i < page.allContainers.length; ++i) {
            if (page.allContainers[i].Id === id)
                return Object.assign({}, page.allContainers[i]);
        }
        return null;
    }

    function requestContainerSearch() {
        if (page.selectedResource === "") {
            ++page.statsGeneration;
            page.recomputeVisibleContainers(true);
            searchMetadataTimer.restart();
        }
    }

    function filterContainers(containerList, searchText) {
        const query = String(searchText || "").trim().toLowerCase();

        if (query === "")
            return containerList;

        return containerList.filter(function (container) {
            const values = [ContainerData.containerName(container), container.Id || container.ID || "", container.Image || ""];

            const inspect = container.inspect || {};
            const config = inspect.Config || {};

            values.push(config.Image || "", inspect.ContainerConfig && inspect.ContainerConfig.Image || "");

            const ports = container.Ports || [];

            for (let i = 0; i < ports.length; ++i) {
                values.push(ports[i].IP || "", ports[i].PublicPort || "", ports[i].PrivatePort || "", ports[i].Type || "");
            }

            const networkSettings = inspect.NetworkSettings || container.NetworkSettings || {};

            values.push(networkSettings.IPAddress || "", networkSettings.GlobalIPv6Address || "");

            const networks = networkSettings.Networks || {};
            const names = Object.keys(networks);

            for (let i = 0; i < names.length; ++i) {
                const network = networks[names[i]] || {};

                values.push(network.IPAddress || "", network.GlobalIPv6Address || "");
            }

            const portBindings = networkSettings.Ports || {};
            const portNames = Object.keys(portBindings);

            for (let i = 0; i < portNames.length; ++i) {
                values.push(portNames[i]);

                const bindings = portBindings[portNames[i]] || [];

                for (let j = 0; j < bindings.length; ++j) {
                    values.push(bindings[j].HostIp || "", bindings[j].HostPort || "");
                }
            }

            return values.join(" ").toLowerCase().indexOf(query) >= 0;
        });
    }

    function loadContainerSearchMetadata() {
        if (!page.selectedServer || page.selectedResource !== "" || page.containerSearchQuery.trim() === "")
            return;

        const server = page.selectedServer;
        const pendingIds = [];
        const generation = page.statsGeneration;
        const updated = page.containers.slice();

        for (let i = 0; i < updated.length; ++i) {
            const container = updated[i];

            if (container.inspect || container.inspectLoading)
                continue;

            updated[i] = Object.assign({}, container, {
                inspectLoading: true
            });

            pendingIds.push(container.Id);
        }

        if (pendingIds.length === 0)
            return;

        page.setContainers(updated);

        let nextIndex = 0;
        let activeRequests = 0;

        const startNext = function () {
            while (activeRequests < 4 && nextIndex < pendingIds.length) {
                const id = pendingIds[nextIndex++];
                ++activeRequests;

                DockerApi.inspectContainer(server, id, function (result) {
                    if (!page.selectedServer || page.selectedServer.url !== server.url || generation !== page.statsGeneration)
                        return;

                    const current = page.containers.slice();

                    for (let j = 0; j < current.length; ++j) {
                        if (current[j].Id === id) {
                            current[j] = Object.assign({}, current[j], {
                                inspect: result.success ? result.data : null,
                                inspectLoading: false
                            });

                            page.setContainers(current);
                            break;
                        }
                    }

                    for (let j = 0; j < page.allContainers.length; ++j) {
                        if (page.allContainers[j].Id === id) {
                            page.allContainers[j].inspect = result.success ? result.data : null;
                            break;
                        }
                    }

                    --activeRequests;
                    if (nextIndex >= pendingIds.length && activeRequests === 0)
                        page.recomputeVisibleContainers(true);
                    startNext();
                }, unixSocketBridge);
            }
        };

        startNext();
    }

    function toggleStackExpanded(stack) {
        page.expandedStackName = page.expandedStackName === stack.name ? "" : stack.name;
    }

    function resourceName(item) {
        if (selectedResource === "Stacks" || selectedResource === "Volumes")
            return String(item.name || item.Name || "—");

        if (selectedResource === "Images") {
            const tags = item.RepoTags || [];

            return tags.length && tags[0] !== "<none>:<none>" ? tags[0] : String(item.Id || "—").slice(0, 19);
        }

        return String(item.Name || "—");
    }

    function resourceDescription(item) {
        if (selectedResource === "Stacks")
            return Shared.Strings.stackSummary(item.running, item.containers);

        if (selectedResource === "Images")
            return Shared.Strings.imageDescription(String(item.Id || "").slice(7, 19), ContainerData.formatBytes(item.Size));

        if (selectedResource === "Volumes")
            return Shared.Strings.dotSeparated(item.Driver || "—", item.Mountpoint || "—");

        if (selectedResource === "Networks") {
            const subnets = item.IPAM && item.IPAM.Config ? item.IPAM.Config.map(function (config) {
                return config.Subnet;
            }).filter(Boolean).join(", ") : "";

            return [item.Driver, item.Scope, subnets].filter(Boolean).join(" · ") || "—";
        }

        return "";
    }

    function toggleNetworkExpanded(network) {
        if (page.expandedNetworkId === network.Id) {
            page.expandedNetworkId = "";
            return;
        }

        page.expandedNetworkId = network.Id;

        if (network.inspect)
            return;

        const server = page.selectedServer;

        DockerApi.inspectNetwork(server, network.Id, function (result) {
            if (!result.success || !page.selectedServer || page.selectedServer.url !== server.url || page.expandedNetworkId !== network.Id || page.selectedResource !== "Networks")
                return;

            const updated = page.resourceItems.slice();

            for (let i = 0; i < updated.length; ++i) {
                if (updated[i].Id === network.Id) {
                    updated[i] = Object.assign({}, updated[i], {
                        inspect: result.data
                    });
                    break;
                }
            }

            page.resourceItems = updated;
        }, unixSocketBridge);
    }

    function toggleVolumeExpanded(volume) {
        const name = volume.Name || volume.name;

        if (page.expandedVolumeName === name) {
            page.expandedVolumeName = "";
            return;
        }

        page.expandedVolumeName = name;

        if (volume.inspect && !volume.attachedLoading)
            return;

        const server = page.selectedServer;

        page.updateResourceVolume(name, {
            inspectLoading: true,
            inspectError: "",
            attachedLoading: true,
            attachedError: "",
            attachedContainers: []
        });

        DockerApi.inspectVolume(server, name, function (result) {
            if (!page.selectedServer || page.selectedServer.url !== server.url || page.selectedResource !== "Volumes")
                return;

            page.updateResourceVolume(name, {
                inspectLoading: false,
                inspect: result.success ? result.data : null,
                inspectError: result.success ? "" : (result.error || Shared.Strings.couldNotLoadVolumeDetails)
            });
        }, unixSocketBridge);

        DockerApi.containers(server, true, function (result) {
            if (!page.selectedServer || page.selectedServer.url !== server.url || page.selectedResource !== "Volumes")
                return;

            if (!result.success) {
                page.updateResourceVolume(name, {
                    attachedLoading: false,
                    attachedError: result.error || Shared.Strings.couldNotLoadVolumeContainers
                });
                return;
            }

            const containers = result.data || [];

            if (containers.length === 0) {
                page.updateResourceVolume(name, {
                    attachedLoading: false,
                    attachedContainers: []
                });
                return;
            }

            let pending = containers.length;
            const attached = [];

            const finishContainer = function (container, inspect) {
                const mounts = inspect && inspect.Mounts || [];

                for (let j = 0; j < mounts.length; ++j) {
                    const mount = mounts[j];

                    if (mount.Type !== "volume" || (mount.Name !== name && mount.Source !== (volume.Mountpoint || "")))
                        continue;

                    attached.push({
                        Id: container.Id,
                        Name: inspect.Name ? String(inspect.Name).replace(/^\/+/, "") : ((container.Names || []).length ? String(container.Names[0]).replace(/^\/+/, "") : String(container.Id || "").slice(0, 12)),
                        Destination: mount.Destination || "—",
                        RW: mount.RW !== false
                    });

                    break;
                }

                --pending;

                if (pending === 0) {
                    page.updateResourceVolume(name, {
                        attachedLoading: false,
                        attachedContainers: attached
                    });
                }
            };

            for (let i = 0; i < containers.length; ++i) {
                const container = containers[i];

                DockerApi.inspectContainer(server, container.Id, function (inspectResult) {
                    finishContainer(container, inspectResult.success ? inspectResult.data : null);
                }, unixSocketBridge);
            }
        }, unixSocketBridge);
    }

    function updateResourceVolume(name, values) {
        const updated = page.resourceItems.slice();

        for (let i = 0; i < updated.length; ++i) {
            if ((updated[i].Name || updated[i].name) === name) {
                updated[i] = Object.assign({}, updated[i], values);
                page.resourceItems = updated;
                return;
            }
        }
    }

    function toggleImageExpanded(image) {
        if (page.expandedImageId === image.Id) {
            page.expandedImageId = "";
            return;
        }

        page.expandedImageId = image.Id;

        if (image.inspect || image.inspectLoading)
            return;

        const server = page.selectedServer;

        page.updateResourceImage(image.Id, {
            inspectLoading: true,
            inspectError: "",
            historyLoading: true,
            historyError: ""
        });

        DockerApi.inspectImage(server, image.Id, function (result) {
            if (!page.selectedServer || page.selectedServer.url !== server.url || page.selectedResource !== "Images")
                return;

            page.updateResourceImage(image.Id, {
                inspectLoading: false,
                inspect: result.success ? result.data : null,
                inspectError: result.success ? "" : (result.error || Shared.Strings.couldNotLoadImageDetails)
            });
        }, unixSocketBridge);

        DockerApi.imageHistory(server, image.Id, function (result) {
            if (!page.selectedServer || page.selectedServer.url !== server.url || page.selectedResource !== "Images")
                return;

            page.updateResourceImage(image.Id, {
                historyLoading: false,
                history: result.success && Array.isArray(result.data) ? result.data : [],
                historyError: result.success ? "" : (result.error || Shared.Strings.couldNotLoadImageHistory)
            });
        }, unixSocketBridge);
    }

    function updateResourceImage(id, values) {
        const updated = page.resourceItems.slice();

        for (let i = 0; i < updated.length; ++i) {
            if (updated[i].Id === id) {
                updated[i] = Object.assign({}, updated[i], values);
                page.resourceItems = updated;
                return;
            }
        }
    }

    function refreshServerSummary(server, containerList, forceResourceRefresh) {
        if (page.selectedResource === "Logs")
            return;
        const summary = {
            stacks: 0,
            containers: containerList.length,
            images: 0,
            volumes: 0,
            networks: 0,
            events: 0,
            running: 0,
            stopped: 0,
            healthy: 0,
            unhealthy: 0
        };

        const stacks = ({});

        for (let i = 0; i < containerList.length; ++i) {
            const c = containerList[i];
            const labels = c.Labels || {};
            const project = labels["com.docker.compose.project"] || labels["com.docker.stack.namespace"];

            if (project)
                stacks[project] = true;

            if (c.State === "running")
                ++summary.running;
            else
                ++summary.stopped;

            const status = String(c.Status || "").toLowerCase();

            if (status.indexOf("(unhealthy)") >= 0)
                ++summary.unhealthy;
            else if (status.indexOf("(healthy)") >= 0)
                ++summary.healthy;
        }

        summary.stacks = Object.keys(stacks).length;
        page.serverSummary = summary;

        page.requestResourceData(server, "Images", function (result) {
            if (result.success &&
                page.selectedServer &&
                page.selectedServer.url === server.url &&
                page.selectedResource !== "Logs") {
                page.serverSummary = Object.assign({}, page.serverSummary, {
                    images: result.data.length
                });
            }
        }, !!forceResourceRefresh);

        page.requestResourceData(server, "Volumes", function (result) {
            if (result.success &&
                page.selectedServer &&
                page.selectedServer.url === server.url &&
                page.selectedResource !== "Logs") {
                page.serverSummary = Object.assign({}, page.serverSummary, {
                    volumes: result.data.length
                });
            }
        }, !!forceResourceRefresh);

        page.requestResourceData(server, "Networks", function (result) {
            if (result.success &&
                page.selectedServer &&
                page.selectedServer.url === server.url &&
                page.selectedResource !== "Logs") {
                page.serverSummary = Object.assign({}, page.serverSummary, {
                    networks: result.data.length
                });
            }
        }, !!forceResourceRefresh);

        page.requestResourceData(server, "Events", function (result) {
            if (result.success &&
                page.selectedServer &&
                page.selectedServer.url === server.url &&
                page.selectedResource !== "Logs")
                return;

            page.serverSummary = Object.assign({}, page.serverSummary, {
                events: result.data.length
            });
        }, !!forceResourceRefresh);
    }

    function refreshContainers(forceResourceRefresh, refreshStats, refreshSummary) {
        if (!selectedServer)
            return;

        // If the SSH tunnel is disconnected, re-establish it before proceeding.
        if (selectedServer.connectionType === "ssh" && !selectedServer.connectionReady) {
            page.errorText = "Re-establishing SSH tunnel...";
            page.reconnectTunnel(selectedServer.serverId);
            return;
        }

        const shouldRefreshStats = refreshStats !== false;
        const shouldRefreshSummary = refreshSummary !== false;
        const previouslyShown = page.allContainers;

        DockerApi.containers(selectedServer, true, function (result) {
            if (!page.selectedServer || page.selectedServer.url !== selectedServer.url)
                return;
            if (page.selectedResource === "Logs")
                return;

            if (result.success) {
                page.errorText = "";

                const sorted = result.data.slice().sort(function(a, b) {
                    const delta = Number(b.Created || 0) - Number(a.Created || 0);
                    return delta || String(a.Id || "").localeCompare(String(b.Id || ""));
                });
                page.allContainers = sorted.map(function (c) {
                    let previous = null;

                    for (let j = 0; j < previouslyShown.length; ++j) {
                        if (previouslyShown[j].Id === c.Id) {
                            previous = previouslyShown[j];
                            break;
                        }
                    }

                    return Object.assign({}, c, {
                        stats: previous ? previous.stats : null,
                        inspect: previous ? previous.inspect : null,
                        inspectLoading: previous ? previous.inspectLoading : false,
                        logs: previous ? previous.logs : ""
                    });
                });
                page.setContainers(page.allContainers.slice());
                const liveIds = ({});
                for (let i = 0; i < page.allContainers.length; ++i) liveIds[page.selectedServer.serverId + "|" + page.allContainers[i].Id] = true;
                const cache = Object.assign({}, page.statsCache);
                Object.keys(cache).forEach(function(key) { if (key.indexOf(page.selectedServer.serverId + "|") === 0 && !liveIds[key]) delete cache[key]; });
                page.statsCache = cache;
                page.recomputeVisibleContainers(false, false);

                if (page.containerSearchQuery.trim() !== "")
                    page.requestContainerSearch();

                if (shouldRefreshSummary)
                    page.refreshServerSummary(selectedServer, result.data, !!forceResourceRefresh);

                if (!shouldRefreshStats || page.selectedResource !== "")
                    return;
                page.scheduleVisibleStats(true);
            } else {
                page.errorText = result.error || Shared.Strings.couldNotLoadContainers;
            }
        }, unixSocketBridge);
    }

    function stopStatsPolling() {
        page.pendingStatsQueue = [];
        page.statsServer = null;
        page.statsUpdateBuffer = ({});
        page.statsUpdateCount = 0;
    
        statsRefreshTimer.stop();
        listWideStatsTimer.stop();
    }

    function queueStatsRequest(server, id) {
        if (!server || !id ||
            page.selectedResource !== "" ||
            !page.selectedServer ||
            page.selectedServer.url !== server.url) {
            return;
        }

        // Do not queue a request already in progress.
        const active = page.activeStatsRequests.some(function(request) {
            return request.url === server.url && request.id === id;
        });

        if (active)
            return;

        // Do not queue the same container twice.
        const queued = page.pendingStatsQueue.some(function(request) {
            return request.id === id;
        });

        if (queued)
            return;

        page.pendingStatsQueue = page.pendingStatsQueue.concat([{
            id: id
        }]);

        statsRefreshTimer.restart();
    }

    function queueContainerStats(server, containerList) {
        listWideStatsTimer.stop();
        if (!server || page.selectedResource !== "")
            return;

        if (!page.statsServer ||
            page.statsServer.url !== server.url) {
            page.pendingStatsQueue = [];
            page.statsUpdateBuffer = ({});
            page.statsUpdateCount = 0;
            page.statsServer = server;
        }

        const runningContainers = containerList.filter(function(container) {
            return container.State === "running";
        });

        // Select the list-wide refresh interval based on server size.
        page.listWideStatsInterval = runningContainers.length <= 7
                                        ? 5000
                                        : Math.max(
                                            15,
                                            page.configuration.largeServerStatsInterval || 120
                                        ) * 1000;
        for (let i = 0; i < runningContainers.length; ++i)
            page.queueStatsRequest(server, runningContainers[i].Id);
    }

    function flushStatsUpdates() {
        const ids = Object.keys(page.statsUpdateBuffer);

        if (ids.length === 0)
            return;

        const updated = page.containers.slice();

        for (let i = 0; i < updated.length; ++i) {
            const id = updated[i].Id;

            if (page.statsUpdateBuffer[id]) {
                updated[i] = Object.assign({}, updated[i], {
                    stats: page.statsUpdateBuffer[id]
                });
            }
        }

        page.statsUpdateBuffer = ({});
        page.statsUpdateCount = 0;

        page.setContainers(updated);
    }

    function hasActiveStatsRequests(serverUrl) {
        return page.activeStatsRequests.some(function(request) {
            return request.url === serverUrl;
        });
    }

    function requestNextContainerStats() {
        if (!page.selectedServer ||
            page.selectedResource !== "" ||
            !page.statsServer ||
            page.selectedServer.url !== page.statsServer.url) {
    
            page.pendingStatsQueue = [];
            listWideStatsTimer.stop();
            return;
        }
    
        const server = page.statsServer;
    
        // Diagnostic mode: launch every request for the visible page at once.
        while (page.pendingStatsQueue.length > 0) {
            const queued = page.pendingStatsQueue.shift();
            const id = queued.id;
    
            page.activeStatsRequests = page.activeStatsRequests.concat([{
                url: server.url,
                id: id
            }]);
    
            DockerApi.containerStats(server, id, function(result) {
                page.activeStatsRequests = page.activeStatsRequests.filter(function(request) {
                    return request.url !== server.url || request.id !== id;
                });
    
                const stillCurrent =
                    page.selectedServer &&
                    page.selectedServer.url === server.url &&
                    page.selectedResource === "" &&
                    queued.generation === page.statsGeneration &&
                    page.visibleContainers.some(function(c) { return c.Id === id; });
    
                if (result.success && stillCurrent) {
                    const containerExists = page.containers.some(function(container) {
                        return container.Id === id &&
                               container.State === "running";
                    });
    
                    if (containerExists) {
                        const cache = Object.assign({}, page.statsCache);
                        cache[queued.key] = {data: result.data, lastUpdated: Date.now()};
                        page.statsCache = cache;
                        page.applyStats(id, result.data);
                    }
                }
    
                if (!stillCurrent) {
                    return;
                }
    
                // More requests remain: continue filling available slots.
                if (page.pendingStatsQueue.length > 0) {
                    statsRefreshTimer.restart();
                    return;
                }
    
                // No queued requests remain, but other requests may still
                // be in flight.
                if (page.hasActiveStatsRequests(server.url))
                    return;
    
                // The entire cycle has completed. Apply the remaining
                // partial batch before scheduling the next cycle.
            }, unixSocketBridge);
        }
    }
    
    function toggleExpanded(container) {
        if (page.expandedId === container.Id) {
            page.expandedId = "";
            return;
        }

        page.expandedId = container.Id;

        const server = page.selectedServer;

        if (!server)
            return;

        if (container.State !== "running")
            return;

        // Fetch inspect information immediately.
        DockerApi.inspectContainer(server, container.Id, function(result) {
            if (!result.success ||
                !page.selectedServer ||
                page.selectedServer.url !== server.url ||
                page.selectedResource !== "" ||
                page.expandedId !== container.Id) {
                return;
            }

            const updated = page.containers.slice();

            for (let i = 0; i < updated.length; ++i) {
                if (updated[i].Id === container.Id) {
                    updated[i] = Object.assign({}, updated[i], {
                        inspect: result.data
                    });
                    break;
                }
            }

            page.setContainers(updated);
        }, unixSocketBridge);

        // Fetch stats immediately as well.
        page.queueStatsRequest(server, container.Id);
    }


    function setContainerState(container, start, resume) {
        const server = page.selectedServer;

        if (!server)
            return;

        const callback = function (result) {
            if (result.success) {
                page.errorText = "";
                page.noticeText = resume ? Shared.Strings.containerResumed
                                         : start ? Shared.Strings.containerStarted
                                                 : Shared.Strings.containerStopped;
            } else {
                page.noticeText = "";
                page.errorText = result.error || Shared.Strings.actionFailed;
            }

            if (result.success) {
                if (page.selectedResource === "")
                    page.refreshContainers();
                else if (page.selectedResource === "Stacks")
                    page.refreshContainers(false, false, false);
                else
                    page.refreshCurrentResource();
            }
        };

        if (resume)
            DockerApi.unpauseContainer(server, container.Id, callback, unixSocketBridge);
        else if (start)
            DockerApi.startContainer(server, container.Id, callback, unixSocketBridge);
        else
            DockerApi.stopContainer(server, container.Id, callback, unixSocketBridge);
    }

    function pauseContainer(container) {
        const server = page.selectedServer;
        if (!server)
            return;

        DockerApi.pauseContainer(server, container.Id, function (result) {
            if (result.success) {
                page.errorText = "";
                page.noticeText = Shared.Strings.containerPaused;
            } else {
                page.noticeText = "";
                page.errorText = result.error || Shared.Strings.actionFailed;
            }
            if (!result.success)
                return;

            if (page.selectedResource === "")
                page.refreshContainers();
            else if (page.selectedResource === "Stacks")
                page.refreshContainers(false, false, false);
            else
                page.refreshCurrentResource();
        }, unixSocketBridge);
    }

    function restartContainer(container) {
        const server = page.selectedServer;
        if (!server)
            return;

        DockerApi.restartContainer(server, container.Id, function (result) {
            if (result.success) {
                page.errorText = "";
                page.noticeText = Shared.Strings.containerRestarted;
            } else {
                page.noticeText = "";
                page.errorText = result.error || Shared.Strings.actionFailed;
            }
            if (!result.success)
                return;

            if (page.selectedResource === "")
                page.refreshContainers();
            else if (page.selectedResource === "Stacks")
                page.refreshContainers(false, false, false);
            else
                page.refreshCurrentResource();
        }, unixSocketBridge);
    }

    function removeContainer(container) {
        const server = page.selectedServer;
        if (!server)
            return;

        DockerApi.removeContainer(server, container.Id, function (result) {
            if (result.success) {
                page.errorText = "";
                page.noticeText = Shared.Strings.containerRemoved;
            } else {
                page.noticeText = "";
                page.errorText = result.error || Shared.Strings.actionFailed;
            }
            if (!result.success)
                return;

            if (page.selectedResource === "")
                page.refreshContainers();
            else if (page.selectedResource === "Stacks")
                page.refreshContainers(false, false, false);
            else
                page.refreshCurrentResource();
        }, unixSocketBridge, true);
    }

    Timer {
        interval: Math.max(1, page.configuration.updateInterval || 30) * 1000
        running: page.selectedServer !== null
        repeat: true

        onTriggered: {
            if (page.selectedResource === "Logs")
                return;
        
            if (page.selectedResource !== "")
                page.refreshCurrentResource();
        }
    }

    Timer {
        interval: Math.max(1, page.configuration.serverOverviewRefreshInterval || 45) * 1000
        running: page.selectedServer === null
        repeat: true
        onTriggered: page.refreshDashboard()
    }

    Timer {
        interval: Math.max(1, page.configuration.glancesUpdateInterval || 10) * 1000
        running: true
        repeat: true
        onTriggered: page.refreshAllGlances()
    }

    // Refresh container counts independently from the less frequent server overview.
    Timer {
        interval: Math.max(1, page.configuration.tooltipRefreshInterval || 10) * 1000
        running: true
        repeat: true
        onTriggered: page.refreshTooltipData()
    }

    Timer {
        id: searchMetadataTimer
        interval: 700
        repeat: false
        onTriggered: page.loadContainerSearchMetadata()
    }

    Timer {
        id: resourceRequestStartTimer
        interval: 50
        repeat: false

        onTriggered: {
            const pending = page.pendingResourceLoad;
            page.pendingResourceLoad = null;

            if (!pending || !page.selectedServer || page.selectedServer.url !== pending.server.url || page.selectedResource !== pending.resource)
                return;

            page.requestResourceData(pending.server, pending.resource, pending.callback, pending.force);
        }
    }

    // Starts queued stats requests, respecting the global concurrency limit.
    Timer {
        id: statsRefreshTimer
        interval: 50
        repeat: false
        onTriggered: page.requestNextContainerStats()
    }

    // Refresh stats for all running containers.
    Timer {
        id: listWideStatsTimer
    
        interval: page.listWideStatsInterval
        repeat: false
    
        onTriggered: {}
    }

    Connections {
        target: page.configuration

        function onServersChanged() {
            configurationReloadTimer.restart();
        }

        function onConnectionTypeChanged() {
            configurationReloadTimer.restart();
        }

        function onShowServerImagesChanged() {
            page.refreshDashboard();
        }

        function onShowServerVolumesChanged() {
            page.refreshDashboard();
        }
    }

    // Server details and connection types are separate KConfig properties.
    // Plasma may apply them in either order, so reload after both property
    // change notifications have been processed.
    Timer {
        id: configurationReloadTimer
        interval: 0
        repeat: false

        onTriggered: {
            page.selectedServer = null;
            page.selectedResource = "";
            page.expandedId = "";
            page.loadServers();
        }
    }

    Connections {
        target: page

        function onSelectedResourceChanged() {
            if (page.selectedResource !== "") {
                page.stopStatsPolling();
        
                if (page.selectedResource === "Logs") {
                    page.pendingResourceLoad = null;
                    resourceRequestStartTimer.stop();
                }
            }
        }

        function onSelectedServerChanged() {
            page.stopStatsPolling();
        }
    }

    Connections {
        target: page.sshTunnelManager
    
        function onTunnelStarted(serverId, localUrl) {
            console.log("[DockHub SSH] Tunnel ready:", serverId, localUrl);
    
            const updated = page.updateSshServer(serverId, {
                url: localUrl,
                connectionReady: true,
                connectionError: "",
                online: false
            });
    
            if (!updated) {
                // The server was removed while its tunnel was starting.
                page.sshTunnelManager.stopTunnel(serverId);
                return;
            }
    
            // Now the server behaves like a normal HTTP Docker endpoint.
            page.refreshDashboard();
            page.refreshTooltipData();
    
            if (page.selectedServer &&
                page.selectedServer.serverId === serverId) {
                page.refreshContainers(true);
            }
        }
    
        function onTunnelFailed(serverId, error) {
            console.error("[DockHub SSH] Tunnel failed:", serverId, error);
    
            page.updateSshServer(serverId, {
                url: "",
                connectionReady: false,
                connectionError: error,
                online: false
            });
    
            if (page.selectedServer &&
                page.selectedServer.serverId === serverId) {
                page.errorText = error;
            }
        }
    
        function onTunnelStopped(serverId) {
            console.log("[DockHub SSH] Tunnel stopped:", serverId);
        }
    
        function onTunnelOutput(serverId, output) {
            console.log("[DockHub SSH]", serverId, output.trim());
        }
    }
    
    Component.onCompleted: loadServers()
    Component.onDestruction: {
        statsRefreshTimer.stop();
        listWideStatsTimer.stop();

        page.pendingStatsQueue = [];
        page.statsUpdateBuffer = ({});
    }
}
