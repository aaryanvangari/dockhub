pragma Singleton

import QtQuick

// Shared translations for the plasmoid and its configuration pages.
// Apply placeholder values at the call site with QString.arg().
QtObject {
    id: strings
    readonly property string general: i18n("General")
    readonly property string servers: i18n("Servers")
    readonly property string backToServer: i18n("Back to server")
    readonly property string backToServers: i18n("Back to servers")
    readonly property string backToList: i18n("Back to list")
    readonly property string dockhub: i18n("DockHub")
    readonly property string refresh: i18n("Refresh")
    readonly property string settings: i18n("Settings")
    readonly property string noEnabledServersConfiguredOpenSettingsToAddOne: i18n("No enabled servers configured. Open Settings to add one.")
    readonly property string noServersConfigured: i18n("No servers configured")
    readonly property string name: i18n("Name")
    readonly property string used: i18n("Used")
    readonly property string unused: i18n("Unused")
    readonly property string forExampleProduction: i18n("For example, Production")
    readonly property string hostUrl: i18n("Host URL")
    readonly property string enabled: i18n("Enabled")
    readonly property string disabled: i18n("Disabled")
    readonly property string deleteServer: i18n("Delete server")
    readonly property string addServer: i18n("Add Server")
    readonly property string refreshDashboardEvery: i18n("Refresh dashboard every")
    readonly property string seconds: i18n(" seconds")
    readonly property string refreshUsageEvery: i18n("Refresh usage every")
    readonly property string server: i18n("Server")
    readonly property string serverOverviewColumns: i18n("Server overview columns")
    readonly property string offlineOrUnreachable: i18n("Offline or unreachable")
    readonly property string stop: i18n("Stop")
    readonly property string start: i18n("Start")
    readonly property string restart: i18n("Restart")
    readonly property string pause: i18n("Pause")
    readonly property string resume: i18n("Resume")
    readonly property string actionDelete: i18n("Delete")
    readonly property string stopContainer: i18n("Stop container")
    readonly property string startContainer: i18n("Start container")
    readonly property string pauseContainer: i18n("Pause container")
    readonly property string resumeContainer: i18n("Resume container")
    readonly property string cpuLabel: i18n("CPU")
    readonly property string memory: i18n("Memory")
    readonly property string swap: i18n("Swap")
    readonly property string gpu: i18n("GPU")
    readonly property string uptime: i18n("Uptime")
    readonly property string idLabel: i18n("ID")
    readonly property string copyShortId: i18n("Copy short ID")
    readonly property string status: i18n("Status")
    readonly property string information: i18n("Information")
    readonly property string logs: i18n("Logs")
    readonly property string shell: i18n("Shell")
    readonly property string shellProxyAccessDenied: i18n("Socket proxy denied shell access. Enable EXEC=1 and POST=1 in the proxy configuration.")
    readonly property string shellAccessCheckFailed: i18n("Could not verify shell access through the Docker endpoint.")
    readonly property string copyContainerName: i18n("Copy container name")
    readonly property string memoryUsage: i18n("Memory Usage")
    readonly property string copyFullContainerId: i18n("Copy full container ID")
    readonly property string copyIPAddress: i18n("Copy IP address")
    readonly property string image: i18n("Image")
    readonly property string copyImageName: i18n("Copy image name")
    readonly property string blockIo: i18n("Block IO")
    readonly property string networkIO: i18n("Network IO")
    readonly property string networkName: i18n("Network Name")
    readonly property string portsMapping: i18n("Ports Mapping")
    readonly property string copyPortMappings: i18n("Copy port mappings")
    readonly property string volumes: i18n("Volumes")
    readonly property string mounts: i18n("Mounts")
    readonly property string copyVolumeMappings: i18n("Copy volume mappings")
    readonly property string loadingLogs: i18n("Loading logs…")
    readonly property string healthyUnhealthyContainers: i18n("Healthy / unhealthy containers")
    readonly property string action: i18n("Action")
    readonly property string couldNotReadSavedServerSettings: i18n("Could not read saved server settings")
    readonly property string runningLower: i18n("running")
    readonly property string runningUpper: i18n("Running")
    readonly property string container: i18n("container")
    readonly property string containersLower: i18n("containers")
    readonly property string containersLabel: i18n("Containers")
    readonly property string couldNotLoadVolumeDetails: i18n("Could not load volume details")
    readonly property string couldNotLoadVolumeContainers: i18n("Could not load volume containers")
    readonly property string couldNotLoadImageDetails: i18n("Could not load image details")
    readonly property string couldNotLoadImageHistory: i18n("Could not load image history")
    readonly property string couldNotLoadContainers: i18n("Could not load containers")
    readonly property string containerStarted: i18n("Container started")
    readonly property string containerResumed: i18n("Container resumed")
    readonly property string containerStopped: i18n("Container stopped")
    readonly property string containerPaused: i18n("Container paused")
    readonly property string containerRestarted: i18n("Container restarted")
    readonly property string containerRemoved: i18n("Container removed")
    readonly property string actionFailed: i18n("Action failed")
    readonly property string driver: i18n("Driver")
    readonly property string loadingVolumeDetails: i18n("Loading volume details…")
    readonly property string volumeInformation: i18n("Volume information")
    readonly property string copyVolumeId: i18n("Copy volume ID")
    readonly property string created: i18n("Created")
    readonly property string mountPath: i18n("Mount path")
    readonly property string containersUsingThisVolume: i18n("Containers using this volume")
    readonly property string loadingContainerMounts: i18n("Loading container mounts…")
    readonly property string noContainersAreUsingThisVolume: i18n("No containers are using this volume")
    readonly property string mountedAt: i18n("Mounted at")
    readonly property string readOnly: i18n("Read only")
    readonly property string no: i18n("No")
    readonly property string yes: i18n("Yes")
    readonly property string previous: i18n("Previous")
    readonly property string next: i18n("Next")
    readonly property string firstPage: i18n("First page")
    readonly property string lastPage: i18n("Last page")
    readonly property string copyFullImageId: i18n("Copy full image ID")
    readonly property string copyNetworkName: i18n("Copy network name")
    readonly property string loadingImageDetails: i18n("Loading image details…")
    readonly property string imageInformation: i18n("Image information")
    readonly property string fullId: i18n("Full ID")
    readonly property string size: i18n("Size")
    readonly property string build: i18n("Build")
    readonly property string command: i18n("Command")
    readonly property string entryPoint: i18n("Entry point")
    readonly property string noLabels: i18n("No labels")
    readonly property string noEnvironmentVariables: i18n("No environment variables")
    readonly property string loadingImageHistory: i18n("Loading image history…")
    readonly property string noImageHistory: i18n("No image history")
    readonly property string layer: i18n("Layer")
    readonly property string copyShortNetworkID: i18n("Copy short network ID")
    readonly property string networkInformation: i18n("Network information")
    readonly property string copyFullNetworkId: i18n("Copy full network ID")
    readonly property string scope: i18n("Scope")
    readonly property string internal: i18n("Internal")
    readonly property string attachable: i18n("Attachable")
    readonly property string ingress: i18n("Ingress")
    readonly property string ipam: i18n("IPAM")
    readonly property string ipv4: i18n("IPv4")
    readonly property string ipv6: i18n("IPv6")
    readonly property string mac: i18n("MAC")
    readonly property string copySubnet: i18n("Copy subnet")
    readonly property string copyGateway: i18n("Copy gateway")
    readonly property string copyIPRange: i18n("Copy IP range")
    readonly property string containersOnThisNetwork: i18n("Containers on this network")
    readonly property string noContainersAttached: i18n("No containers attached")
    readonly property string copyContainerNameIDAndNetworkAddresses: i18n("Copy container name, ID, and network addresses")
    readonly property string stacks: i18n("Stacks")
    readonly property string images: i18n("Images")
    readonly property string networks: i18n("Networks")
    readonly property string running: i18n("Running")
    readonly property string stopped: i18n("Stopped")
    readonly property string paused: i18n("Paused")
    readonly property string restarting: i18n("Restarting")
    readonly property string failed: i18n("Failed")
    readonly property string healthy: i18n("Healthy")
    readonly property string unhealthy: i18n("Unhealthy")
    readonly property string events24h: i18n("Events (24h)")
    readonly property string events: i18n("Events")
    readonly property string searchByNameImagePortOrIP: i18n("Search by name, ID, image, port or IP")
    readonly property string noMatchingContainers: i18n("No containers match your search")
    readonly property string copy: i18n("Copy")
    readonly property string columns: i18n("columns")
    readonly property string cores: i18n("Cores")
    readonly property string totalMemory: i18n("Total Memory")
    readonly property string nodes: i18n("Nodes")
    readonly property string operatingSystem: i18n("OS")
    readonly property string kernelVersion: i18n("Kernel")
    readonly property string architecture: i18n("Arch")
    readonly property string dockerRootDir: i18n("Root Dir")
    readonly property string logDriver: i18n("Log Driver")
    readonly property string serverVersion: i18n("Server")
    readonly property string apiVersion: i18n("API")
    readonly property string minApiVersion: i18n("Min API")
    readonly property string labels: i18n("Labels")
    readonly property string environment: i18n("Environment")
    readonly property string imageHistory: i18n("Image history")
    readonly property string subnet: i18n("Subnet")
    readonly property string gateway: i18n("Gateway")
    readonly property string range: i18n("Range")
    readonly property string couldNotLoad: i18n("Could not load")
    readonly property string loading: i18n("Loading")
    readonly property string found: i18n("found")
    readonly property string of: i18n("of")
    readonly property string showing: i18n("Showing")
    readonly property string more: i18n("More")
    readonly property string textSize: i18n("Text Size")
    readonly property string noServerStatistics: i18n("No server statistics available")
    readonly property string loadingServerStatistics: i18n("Loading server statistics…")
    readonly property string systemMonitoring: i18n("System Monitoring")
    readonly property string loadAverage: i18n("Load")
    readonly property string glances: i18n("Glances")
    readonly property string docker: i18n("Docker")
    readonly property string enableGlances: i18n("Enable Glances")
    readonly property string glancesUrl: i18n("Glances URL")
    readonly property string glancesUrlRequired: i18n("Enter a Glances URL when Glances is enabled.")
    readonly property string glancesConnecting: i18n("Connecting")
    readonly property string glancesConnected: i18n("Connected")
    readonly property string glancesDisconnected: i18n("Disconnected")
    readonly property string glancesError: i18n("Glances error")
    readonly property string glancesConnectionFailed: i18n("Could not connect to Glances")
    readonly property string oneMinute: i18n("1m")
    readonly property string fiveMinutes: i18n("5m")
    readonly property string fifteenMinutes: i18n("15m")
    readonly property string gibibyteUnit: i18n("GiB")
    readonly property string gibihzUnit: i18n("GHz")
    readonly property string percentUnit: i18n("%")
    readonly property string metricUnavailable: i18n("—")
    readonly property string dismissMessage: i18n("Dismiss message")
    readonly property string refreshesIn: i18n("Refreshes in")
    readonly property string pid: i18n("PID")
    readonly property string processName: i18n("Process Name")
    readonly property string cpuPercent: i18n("CPU %")
    readonly property string showProcessList: i18n("Processes")
    readonly property string interfaceName: i18n("Interface")
    readonly property string receivedSentBytes: i18n("R/S Bytes")
    readonly property string receivedSentBytesExpanded: i18n("Received/Sent Bytes")
    readonly property string receivedSentBytesTotal: i18n("R/S Total")
    readonly property string receivedSentBytesTotalExpanded: i18n("Received/Sent Total")
    readonly property string showNetworkList: i18n("Networks")
    readonly property string showDiskIOList: i18n("Disk I/O")
    readonly property string diskName: i18n("Disk Name")
    readonly property string readWriteBytes: i18n("R/W Bytes")
    readonly property string readWriteBytesExpanded: i18n("Read/Write Bytes")
    readonly property string readWriteBytesTotal: i18n("R/W Total")
    readonly property string readWriteBytesTotalExpanded: i18n("Read/Write Total")
    
    function valueLabel(label, value) {
        return label + ": " + String(value);
    }
    function copySection(title) {
        return copy + " " + title;
    }
    function countTitle(title, count) {
        return title + " (" + String(count) + ")";
    }
    function containerCount(count) {
        return String(count) + " " + (count === 1 ? container : containersLower);
    }
    function containerSummary(runningCount, totalCount) {
        return valueLabel(containersLabel, String(runningCount) + "/" + String(totalCount));
    }
    function pageText(current, total) {
        return String(current) + " " + of + " " + String(total);
    }
    function pageInfo(current, total, currentPage, pageCount) {
        return showing + " " + String(current) + " " + of + " " + String(total) + " items (Page "+currentPage+"/"+ pageCount +")";
    }
    function resourceName(resource) {
        switch (String(resource).toLowerCase()) {
        case "stacks":
            return stacks;
        case "volumes":
            return volumes;
        case "images":
            return images;
        case "networks":
            return networks;
        case "events":
            return events;
        default:
            return String(resource);
        }
    }
    function loadingResource(resource) {
        return loading + " " + resourceName(resource).toLowerCase() + "…";
    }
    function emptyResource(resource) {
        return no + " " + resourceName(resource).toLowerCase() + " " + found;
    }
    function resourceError(resource) {
        return couldNotLoad + " " + resourceName(resource).toLowerCase();
    }
    function columnCount(count) {
        return String(count) + " " + columns;
    }
    function serverNumber(number) {
        return server + " " + String(number);
    }
    function historyEntry(sizeValue, layerValue) {
        return valueLabel(size, sizeValue) + "\n" + valueLabel(layer, layerValue);
    }
    function imageDescription(idValue, sizeValue) {
        return valueLabel(idLabel, idValue) + " · " + valueLabel(size, sizeValue);
    }
    function dotSeparated(first, second) {
        return String(first) + " · " + String(second);
    }
    function stackSummary(runningCount, totalCount) {
        return String(runningCount) + " " + runningLower + " · " + containerCount(totalCount);
    }
}
