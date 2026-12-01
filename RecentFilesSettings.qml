import QtQuick
import qs.Common
import qs.Modules.Plugins
import qs.Widgets
import qs.DCommon.Widgets

PluginSettings {
	id: root
	pluginId: "recentFiles"

	StyledText {
		width: parent.width
		text: "Recent Files"
		font.pixelSize: Theme.fontSizeLarge
		font.weight: Font.Bold
		color: Theme.surfaceText
	}

	StyledText {
		width: parent.width
		text: "Configure how recent files appear in the launcher."
		font.pixelSize: Theme.fontSizeSmall
		color: Theme.surfaceVariantText
		wrapMode: Text.WordWrap
	}

	ToggleSetting {
		id: noTriggerToggle
		settingKey: "noTrigger"
		label: "Always Active"
		description: value ? "Show recent files alongside regular search results" : "Require a trigger prefix"
		defaultValue: false
	}

	StringSetting {
		visible: !noTriggerToggle.value
		settingKey: "trigger"
		label: "Trigger Prefix"
		description: "Type this prefix to search recent files"
		placeholder: "rf"
		defaultValue: "rf"
	}

	Column {
		width: parent.width
		spacing: Theme.spacingS

		StyledText {
			text: "Maximum Results"
			font.pixelSize: Theme.fontSizeMedium
			font.weight: Font.Medium
			color: Theme.surfaceText
		}

		StyledText {
			width: parent.width
			text: "Maximum number of recent files shown at once (1-50)"
			font.pixelSize: Theme.fontSizeSmall
			color: Theme.surfaceVariantText
			wrapMode: Text.WordWrap
		}

		DTextField {
			id: maxResultsField
			width: 120
			placeholderText: "12"
			validator: IntValidator {
				bottom: 1
				top: 50
			}
			Component.onCompleted: text = root.loadValue("maxResults", 12).toString()
			onEditingFinished: {
				const parsed = parseInt(text, 10);
				if (isNaN(parsed)) {
					text = root.loadValue("maxResults", 12).toString();
					return;
				}
				const clamped = Math.max(1, Math.min(50, parsed));
				text = clamped.toString();
				root.saveValue("maxResults", clamped);
			}
		}
	}
}
