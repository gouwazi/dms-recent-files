import QtQuick
import Quickshell
import Quickshell.Io

Item {
	id: root

	property var pluginService: null
	property string trigger: ""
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

		return matches.slice(0, 12).map(entry => ({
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

	Component.onCompleted: {
		if (pluginService) {
			pluginService.savePluginData("recentFiles", "noTrigger", true);
			pluginService.savePluginData("recentFiles", "trigger", "");
		}
		const contents = recentFile.text();
		if (contents)
			parseRecentFiles(contents);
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
