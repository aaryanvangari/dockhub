.pragma library

// Pure helpers for formatting Docker container and statistics payloads.
// Kept separate from the dashboard controller so components can share them.

function isRunning(container) {
    return container.State === "running";
}

function uptime(container) {
    const state = String(container.State || "").toLowerCase();
    const isActive = state === "running" || state === "paused";
    const startedAt = isActive && container.inspect && container.inspect.State ? container.inspect.State.StartedAt : "";
    const started = Date.parse(startedAt);
    if (isActive && isFinite(started) && started > 0) {
        const seconds = Math.max(0, Math.floor((Date.now() - started) / 1000));
        if (seconds >= 86400)
            return Math.floor(seconds / 86400) + "d";
        if (seconds >= 3600)
            return Math.floor(seconds / 3600) + "h";
        return Math.max(1, Math.floor(seconds / 60)) + "m";
    }

    // Container list responses include uptime for active containers and the
    // time since exit for stopped containers.
    const status = String(container.Status || "");
    let match = status.match(/\bUp\s+(?:about\s+)?(\d+)\s+(second|minute|hour|day|week|month|year)s?\b/i);
    if (!match && !isActive)
        match = status.match(/\b(\d+)\s+(second|minute|hour|day|week|month|year)s?\s+ago\b/i);
    if (!match)
        return "";
    const unit = match[2].toLowerCase();
    const abbreviation = unit.indexOf("second") === 0 ? "s"
                       : unit.indexOf("minute") === 0 ? "m"
                       : unit.indexOf("hour") === 0 ? "h"
                       : unit.indexOf("day") === 0 ? "d"
                       : unit.indexOf("week") === 0 ? "w"
                       : unit.indexOf("month") === 0 ? "mo" : "y";
    return match[1] + abbreviation;
}

function memoryText(container) {
    const stats = container.stats && container.stats.memory_stats;
    if (!stats || stats.usage === undefined || stats.usage === null)
        return "—";
    const bytes = Number(stats.usage);
    if (!isFinite(bytes))
        return "—";
    if (bytes < 1000)
        return bytes.toFixed(1) + " B";
    if (bytes < 1000000)
        return (bytes / 1000).toFixed(1) + " kB";
    if (bytes < 1000000000)
        return (bytes / 1000000).toFixed(1) + " MB";
    return (bytes / 1000000000).toFixed(1) + " GB";
}

function statusText(container, labels) {
    const state = String(container.State || "").toLowerCase();
    if (state === "running") return labels.running;
    if (state === "paused") return labels.paused;
    if (state === "restarting") return labels.restarting;
    if (state === "dead") return labels.failed;
    return labels.stopped;
}

function statusColor(container, configuration, darkTheme) {
    const state = String(container.State || "").toLowerCase();
    const category = state === "running" ? "Running"
                   : state === "paused" ? "Paused"
                   : state === "restarting" ? "Restarting"
                   : state === "dead" ? "Failed"
                   : "Stopped";
    const suffix = darkTheme ? "Dark" : "Light";
    return configuration["status" + category + suffix] || "";
}

function shortId(container) {
    return String(container.Id || "").toUpperCase().slice(0, 12);
}

function containerName(container) {
    if (container.inspect && container.inspect.Name)
        return String(container.inspect.Name).replace(/^\/+/, "");
    const names = container.Names || [];
    return names.length ? String(names[0]).replace(/^\/+/, "") : shortId(container);
}

function formatBytes(bytes) {
    if (bytes === undefined || bytes === null || isNaN(Number(bytes)))
        return "—";
    let value = Number(bytes), unit = "B";
    if (value >= 1000) {
        value /= 1000;
        unit = "kB";
    }
    if (value >= 1000) {
        value /= 1000;
        unit = "MB";
    }
    if (value >= 1000) {
        value /= 1000;
        unit = "GB";
    }
    const digits = unit === "B" ? 0 : 2;
    let formatted = value.toFixed(digits);
    if (digits > 0)
        formatted = formatted.replace(/\.?0+$/, "");
    return formatted + unit;
}

function cpu(container) {
    if (!container.stats || !container.stats.cpu_stats || !container.stats.precpu_stats)
        return "—";
    const stats = container.stats;
    const cpuDelta = stats.cpu_stats.cpu_usage.total_usage - stats.precpu_stats.cpu_usage.total_usage;
    const systemDelta = stats.cpu_stats.system_cpu_usage - stats.precpu_stats.system_cpu_usage;
    const count = stats.cpu_stats.online_cpus || (stats.cpu_stats.cpu_usage.percpu_usage || []).length || 1;
    return systemDelta > 0 ? ((cpuDelta / systemDelta) * count * 100).toFixed(1) + "%" : "—";
}

function memory(container) {
    return container.stats && container.stats.memory_stats ? formatBytes(container.stats.memory_stats.usage) : "—";
}

function memoryUsage(container) {
    const stats = container.stats && container.stats.memory_stats;
    return stats ? formatBytes(stats.usage) + " / " + formatBytes(stats.limit) + " · " + memoryPercent(container) : "—";
}

function memoryPercent(container) {
    const stats = container.stats && container.stats.memory_stats;
    const limit = stats ? Number(stats.limit || 0) : 0;
    return stats && limit > 0 ? (Number(stats.usage || 0) / limit * 100).toFixed(1) + "%" : "—";
}

function ioValues(container, kind) {
    const stats = container.stats || {};
    let first = 0, second = 0;
    if (kind === "block" && stats.blkio_stats) {
        const entries = stats.blkio_stats.io_service_bytes_recursive || stats.blkio_stats.io_serviced_recursive || [];
        for (let i = 0; i < entries.length; ++i) {
            if (entries[i].op === "Read")
                first += entries[i].value || 0;
            if (entries[i].op === "Write")
                second += entries[i].value || 0;
        }
    } else if (kind === "network" && stats.networks) {
        const names = Object.keys(stats.networks);
        for (let i = 0; i < names.length; ++i) {
            first += stats.networks[names[i]].rx_bytes || 0;
            second += stats.networks[names[i]].tx_bytes || 0;
        }
    }
    return formatBytes(first) + " / " + formatBytes(second);
}

function networkNames(container) {
    const settings = container.inspect && container.inspect.NetworkSettings
        ? container.inspect.NetworkSettings : container.NetworkSettings || {};
    const networks = settings.Networks || null;
    return networks ? Object.keys(networks) : [];
}

function containerIPs(container) {
    const settings = container.inspect && container.inspect.NetworkSettings
        ? container.inspect.NetworkSettings : container.NetworkSettings || {};
    const addresses = [];
    function addAddress(value) {
        const address = String(value || "");
        if (address && addresses.indexOf(address) < 0)
            addresses.push(address);
    }
    addAddress(settings.IPAddress);
    addAddress(settings.GlobalIPv6Address);
    const networks = settings.Networks || {};
    const names = Object.keys(networks);
    for (let i = 0; i < names.length; ++i) {
        const network = networks[names[i]] || {};
        addAddress(network.IPAddress);
        addAddress(network.GlobalIPv6Address);
    }
    return addresses.join(", ");
}

function summaryPortMappings(container) {
    const ports = container.Ports || [];
    const result = [];
    const byMapping = {};
    for (let i = 0; i < ports.length; ++i) {
        const port = ports[i] || {};
        if (port.PublicPort === undefined || port.PublicPort === null)
            continue;
        const hostPort = String(port.PublicPort);
        const privatePort = String(port.PrivatePort || "");
        const protocol = String(port.Type || "tcp").toLowerCase();
        const ip = String(port.IP || "");
        const formattedIP = ip.indexOf(":") >= 0 ? "[" + ip + "]" : ip;
        const bindAddress = formattedIP ? formattedIP + ":" + hostPort : ":" + hostPort;
        const suffix = protocol === "tcp" ? "" : "/" + protocol;
        const key = hostPort + "|" + privatePort + "|" + protocol;
        const detail = bindAddress + " -> " + privatePort + "/" + protocol;
        if (byMapping[key]) {
            if (byMapping[key].details.indexOf(detail) < 0)
                byMapping[key].details.push(detail);
        } else {
            const mapping = {
                label: ":" + hostPort + suffix,
                details: [detail]
            };
            byMapping[key] = mapping;
            result.push(mapping);
        }
    }
    for (let i = 0; i < result.length; ++i)
        result[i].copy = result[i].details.join("\n");
    return result;
}

function summaryMounts(container) {
    const mounts = container.Mounts || [];
    return mounts.map(function (mount) {
        const source = mount.Source || mount.Name || "—";
        const destination = mount.Destination || "—";
        return { label: destination, copy: source + " -> " + destination };
    });
}

function portMappings(container) {
    const ports = container.inspect && container.inspect.NetworkSettings ? container.inspect.NetworkSettings.Ports : null;
    const result = [];
    if (!ports)
        return result;
    const keys = Object.keys(ports);
    for (let i = 0; i < keys.length; ++i) {
        const bindings = ports[keys[i]] || [];
        if (bindings.length === 0)
            result.push({ source: "—", target: keys[i] });
        for (let j = 0; j < bindings.length; ++j)
            result.push({ source: (bindings[j].HostIp || "0.0.0.0") + ":" + bindings[j].HostPort, target: keys[i] });
    }
    return result;
}

function portMappingsText(container) {
    return portMappings(container).map(function (mapping) {
        return mapping.source + " -> " + mapping.target;
    }).join("\n") || "—";
}

function volumeMappings(container) {
    const mounts = container.inspect ? container.inspect.Mounts || [] : [];
    return mounts.map(function (mount) {
        return { source: mount.Source || mount.Name || "—", target: mount.Destination || "—" };
    });
}

function volumeMappingsText(container) {
    return volumeMappings(container).map(function (mapping) {
        return mapping.source + " -> " + mapping.target;
    }).join("\n") || "—";
}

function imageName(container) {
    return container.inspect && container.inspect.Config ? field(container.inspect.Config.Image) : field(container.Image);
}

function field(value) {
    return value === undefined || value === null || value === "" ? "—" : String(value);
}
