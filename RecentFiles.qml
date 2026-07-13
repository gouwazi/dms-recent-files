import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Item {
	id: root

	property var pluginService: null
	property string trigger: "rf"
	property int maxResults: 12
	property var recentFiles: []

	signal itemsChanged()

	function decodeXml(value) {
		return value.replace(/&quot;/g, "\"")
			.replace(/&apos;/g, "'")
			.replace(/&lt;/g, "<")
			.replace(/&gt;/g, ">")
			.replace(/&amp;/g, "&");
	}

	function attribute(attributes, name) {
		const match = attributes.match(new RegExp("(?:^|\\s)" + name + "=\"([^\"]*)\""));
		return match ? decodeXml(match[1]) : "";
	}

	function displayName(url) {
		try {
			const path = decodeURIComponent(url.replace(/^file:\/\//, ""));
			const trimmed = path.replace(/\/$/, "");
			return trimmed.substring(trimmed.lastIndexOf("/") + 1) || path;
		} catch (error) {
			return url.substring(url.lastIndexOf("/") + 1);
		}
	}

	function displayPath(url) {
		try {
			return decodeURIComponent(url.replace(/^file:\/\//, ""));
		} catch (error) {
			return url;
		}
	}

	function parseRecentFiles(xml) {
		const entries = [];
		const bookmarkPattern = /<bookmark\s+([^>]*)>([\s\S]*?)<\/bookmark>/g;
		let match;

		while ((match = bookmarkPattern.exec(xml)) !== null) {
			const url = attribute(match[1], "href");
			if (!url.startsWith("file://"))
				continue;

			const timestamp = attribute(match[1], "visited") || attribute(match[1], "modified");
			const mimeMatch = match[2].match(/<mime:mime-type\s+type="([^"]+)"/);
			const mime = mimeMatch ? decodeXml(mimeMatch[1]) : "";
			const path = displayPath(url);

			entries.push({
				name: displayName(url),
				path: path,
				url: url,
				timestamp: timestamp,
				icon: mime === "inode/directory" || path.endsWith("/") ? "folder" : "text-x-generic"
			});
		}

		entries.sort((a, b) => b.timestamp.localeCompare(a.timestamp));
		recentFiles = entries;
		itemsChanged();
	}

	function getItems(query) {
		if (recentFiles.length === 0) {
			const contents = recentFile.text();
			if (contents)
				parseRecentFiles(contents);
		}

		const needle = (query || "").trim().toLowerCase();
		const matches = needle.length === 0 ? recentFiles : recentFiles.filter(entry =>
			entry.name.toLowerCase().includes(needle) || entry.path.toLowerCase().includes(needle));

		return matches.slice(0, maxResults).map(entry => ({
			name: entry.name,
			icon: entry.icon,
			comment: entry.path,
			action: entry.url,
			categories: ["Recent Files"]
		}));
	}

	function executeItem(item) {
		if (item?.action)
			Qt.openUrlExternally(item.action);
	}

	function loadSettings() {
		if (!pluginService)
			return;

		const noTrigger = pluginService.loadPluginData("recentFiles", "noTrigger", false);
		let configuredTrigger = pluginService.loadPluginData("recentFiles", "trigger", "rf");
		if (!noTrigger && (!configuredTrigger || configuredTrigger.trim().length === 0)) {
			configuredTrigger = "rf";
			pluginService.savePluginData("recentFiles", "trigger", configuredTrigger);
		}
		trigger = configuredTrigger || "rf";
		if (SettingsData.getPluginAllowWithoutTrigger("recentFiles") !== noTrigger)
			SettingsData.setPluginAllowWithoutTrigger("recentFiles", noTrigger);
		const configuredMax = Number(pluginService.loadPluginData("recentFiles", "maxResults", 12));
		maxResults = Math.max(1, Math.min(50, configuredMax || 12));
	}

	Component.onCompleted: {
		if (pluginService) {
			const settingsVersion = pluginService.loadPluginData("recentFiles", "settingsVersion", 0);
			if (settingsVersion < 1) {
				pluginService.savePluginData("recentFiles", "trigger", "rf");
				pluginService.savePluginData("recentFiles", "noTrigger", false);
				pluginService.savePluginData("recentFiles", "settingsVersion", 1);
			}
			loadSettings();
		}
		const contents = recentFile.text();
		if (contents)
			parseRecentFiles(contents);
	}

	Connections {
		target: pluginService
		enabled: pluginService !== null

		function onPluginDataChanged(changedPluginId) {
			if (changedPluginId !== "recentFiles")
				return;
			root.loadSettings();
			root.itemsChanged();
		}
	}

	FileView {
		id: recentFile
		path: (Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")) + "/recently-used.xbel"
		blockLoading: true
		watchChanges: true

		onLoaded: root.parseRecentFiles(recentFile.text())
		onFileChanged: reload()
		onLoadFailed: error => console.warn("RecentFiles: failed to load XDG recent files:", error)
	}
}
