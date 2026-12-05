import Foundation
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(DeveloperToolsSupport)
import DeveloperToolsSupport
#endif

#if SWIFT_PACKAGE
private let resourceBundle = Foundation.Bundle.module
#else
private class ResourceBundleClass {}
private let resourceBundle = Foundation.Bundle(for: ResourceBundleClass.self)
#endif

// MARK: - Color Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ColorResource {

    /// The "accentColor" asset catalog color resource.
    static let accent = DeveloperToolsSupport.ColorResource(name: "accentColor", bundle: resourceBundle)

    #warning("The \"accentColorColor\" color asset name resolves to the symbol \"accent\" which already exists. Try renaming the asset.")

    /// The "actions" asset catalog color resource.
    static let actions = DeveloperToolsSupport.ColorResource(name: "actions", bundle: resourceBundle)

    /// The "add" asset catalog color resource.
    static let add = DeveloperToolsSupport.ColorResource(name: "add", bundle: resourceBundle)

    /// The "addTemplateName" asset catalog color resource.
    static let addTemplateName = DeveloperToolsSupport.ColorResource(name: "addTemplateName", bundle: resourceBundle)

    /// The "advancedName" asset catalog color resource.
    static let advancedName = DeveloperToolsSupport.ColorResource(name: "advancedName", bundle: resourceBundle)

    /// The "alternateSelectedControlColor" asset catalog color resource.
    static let alternateSelectedControl = DeveloperToolsSupport.ColorResource(name: "alternateSelectedControlColor", bundle: resourceBundle)

    #warning("The \"alternateSelectedControlColorColor\" color asset name resolves to the symbol \"alternateSelectedControl\" which already exists. Try renaming the asset.")

    /// The "alternateSelectedControlTextColor" asset catalog color resource.
    static let alternateSelectedControlText = DeveloperToolsSupport.ColorResource(name: "alternateSelectedControlTextColor", bundle: resourceBundle)

    #warning("The \"alternateSelectedControlTextColorColor\" color asset name resolves to the symbol \"alternateSelectedControlText\" which already exists. Try renaming the asset.")

    /// The "alternatingContentBackgroundColors" asset catalog color resource.
    static let alternatingContentBackgroundColors = DeveloperToolsSupport.ColorResource(name: "alternatingContentBackgroundColors", bundle: resourceBundle)

    /// The "black" asset catalog color resource.
    static let black = DeveloperToolsSupport.ColorResource(name: "black", bundle: resourceBundle)

    /// The "blue" asset catalog color resource.
    static let blue = DeveloperToolsSupport.ColorResource(name: "blue", bundle: resourceBundle)

    /// The "bonjourName" asset catalog color resource.
    static let bonjourName = DeveloperToolsSupport.ColorResource(name: "bonjourName", bundle: resourceBundle)

    /// The "brown" asset catalog color resource.
    static let brown = DeveloperToolsSupport.ColorResource(name: "brown", bundle: resourceBundle)

    /// The "buttonFontSize" asset catalog color resource.
    static let buttonFontSize = DeveloperToolsSupport.ColorResource(name: "buttonFontSize", bundle: resourceBundle)

    /// The "cautionName" asset catalog color resource.
    static let cautionName = DeveloperToolsSupport.ColorResource(name: "cautionName", bundle: resourceBundle)

    /// The "checkmark" asset catalog color resource.
    static let checkmark = DeveloperToolsSupport.ColorResource(name: "checkmark", bundle: resourceBundle)

    /// The "clear" asset catalog color resource.
    static let clear = DeveloperToolsSupport.ColorResource(name: "clear", bundle: resourceBundle)

    /// The "color" asset catalog color resource.
    static let color = DeveloperToolsSupport.ColorResource(name: "color", bundle: resourceBundle)

    /// The "colorPanelName" asset catalog color resource.
    static let colorPanelName = DeveloperToolsSupport.ColorResource(name: "colorPanelName", bundle: resourceBundle)

    /// The "computerName" asset catalog color resource.
    static let computerName = DeveloperToolsSupport.ColorResource(name: "computerName", bundle: resourceBundle)

    /// The "controlAccentColor" asset catalog color resource.
    static let controlAccent = DeveloperToolsSupport.ColorResource(name: "controlAccentColor", bundle: resourceBundle)

    #warning("The \"controlAccentColorColor\" color asset name resolves to the symbol \"controlAccent\" which already exists. Try renaming the asset.")

    /// The "controlAlternatingRowBackgroundColors" asset catalog color resource.
    static let controlAlternatingRowBackgroundColors = DeveloperToolsSupport.ColorResource(name: "controlAlternatingRowBackgroundColors", bundle: resourceBundle)

    /// The "controlBackgroundColor" asset catalog color resource.
    static let controlBackground = DeveloperToolsSupport.ColorResource(name: "controlBackgroundColor", bundle: resourceBundle)

    #warning("The \"controlBackgroundColorColor\" color asset name resolves to the symbol \"controlBackground\" which already exists. Try renaming the asset.")

    /// The "controlColor" asset catalog color resource.
    static let control = DeveloperToolsSupport.ColorResource(name: "controlColor", bundle: resourceBundle)

    #warning("The \"controlColorColor\" color asset name resolves to the symbol \"control\" which already exists. Try renaming the asset.")

    /// The "controlDarkShadowColor" asset catalog color resource.
    static let controlDarkShadow = DeveloperToolsSupport.ColorResource(name: "controlDarkShadowColor", bundle: resourceBundle)

    #warning("The \"controlDarkShadowColorColor\" color asset name resolves to the symbol \"controlDarkShadow\" which already exists. Try renaming the asset.")

    /// The "controlHighlightColor" asset catalog color resource.
    static let controlHighlight = DeveloperToolsSupport.ColorResource(name: "controlHighlightColor", bundle: resourceBundle)

    #warning("The \"controlHighlightColorColor\" color asset name resolves to the symbol \"controlHighlight\" which already exists. Try renaming the asset.")

    /// The "controlLightHighlightColor" asset catalog color resource.
    static let controlLightHighlight = DeveloperToolsSupport.ColorResource(name: "controlLightHighlightColor", bundle: resourceBundle)

    #warning("The \"controlLightHighlightColorColor\" color asset name resolves to the symbol \"controlLightHighlight\" which already exists. Try renaming the asset.")

    /// The "controlShadowColor" asset catalog color resource.
    static let controlShadow = DeveloperToolsSupport.ColorResource(name: "controlShadowColor", bundle: resourceBundle)

    #warning("The \"controlShadowColorColor\" color asset name resolves to the symbol \"controlShadow\" which already exists. Try renaming the asset.")

    /// The "controlTextColor" asset catalog color resource.
    static let controlText = DeveloperToolsSupport.ColorResource(name: "controlTextColor", bundle: resourceBundle)

    #warning("The \"controlTextColorColor\" color asset name resolves to the symbol \"controlText\" which already exists. Try renaming the asset.")

    /// The "currentControlTint" asset catalog color resource.
    static let currentControlTint = DeveloperToolsSupport.ColorResource(name: "currentControlTint", bundle: resourceBundle)

    /// The "cyan" asset catalog color resource.
    static let cyan = DeveloperToolsSupport.ColorResource(name: "cyan", bundle: resourceBundle)

    /// The "darkGray" asset catalog color resource.
    static let darkGray = DeveloperToolsSupport.ColorResource(name: "darkGray", bundle: resourceBundle)

    /// The "darkText" asset catalog color resource.
    static let darkText = DeveloperToolsSupport.ColorResource(name: "darkText", bundle: resourceBundle)

    /// The "disabledControlTextColor" asset catalog color resource.
    static let disabledControlText = DeveloperToolsSupport.ColorResource(name: "disabledControlTextColor", bundle: resourceBundle)

    #warning("The \"disabledControlTextColorColor\" color asset name resolves to the symbol \"disabledControlText\" which already exists. Try renaming the asset.")

    /// The "everyoneName" asset catalog color resource.
    static let everyoneName = DeveloperToolsSupport.ColorResource(name: "everyoneName", bundle: resourceBundle)

    /// The "fV" asset catalog color resource.
    static let fV = DeveloperToolsSupport.ColorResource(name: "fV", bundle: resourceBundle)

    /// The "findHighlightColor" asset catalog color resource.
    static let findHighlight = DeveloperToolsSupport.ColorResource(name: "findHighlightColor", bundle: resourceBundle)

    #warning("The \"findHighlightColorColor\" color asset name resolves to the symbol \"findHighlight\" which already exists. Try renaming the asset.")

    /// The "folderName" asset catalog color resource.
    static let folderName = DeveloperToolsSupport.ColorResource(name: "folderName", bundle: resourceBundle)

    /// The "folderSmartName" asset catalog color resource.
    static let folderSmartName = DeveloperToolsSupport.ColorResource(name: "folderSmartName", bundle: resourceBundle)

    /// The "followLinkFreestandingTemplateName" asset catalog color resource.
    static let followLinkFreestandingTemplateName = DeveloperToolsSupport.ColorResource(name: "followLinkFreestandingTemplateName", bundle: resourceBundle)

    /// The "fontPanelName" asset catalog color resource.
    static let fontPanelName = DeveloperToolsSupport.ColorResource(name: "fontPanelName", bundle: resourceBundle)

    /// The "gray" asset catalog color resource.
    static let gray = DeveloperToolsSupport.ColorResource(name: "gray", bundle: resourceBundle)

    /// The "green" asset catalog color resource.
    static let green = DeveloperToolsSupport.ColorResource(name: "green", bundle: resourceBundle)

    /// The "gridColor" asset catalog color resource.
    static let grid = DeveloperToolsSupport.ColorResource(name: "gridColor", bundle: resourceBundle)

    #warning("The \"gridColorColor\" color asset name resolves to the symbol \"grid\" which already exists. Try renaming the asset.")

    /// The "groupTableViewBackground" asset catalog color resource.
    static let groupTableViewBackground = DeveloperToolsSupport.ColorResource(name: "groupTableViewBackground", bundle: resourceBundle)

    /// The "headerColor" asset catalog color resource.
    static let header = DeveloperToolsSupport.ColorResource(name: "headerColor", bundle: resourceBundle)

    #warning("The \"headerColorColor\" color asset name resolves to the symbol \"header\" which already exists. Try renaming the asset.")

    /// The "headerTextColor" asset catalog color resource.
    static let headerText = DeveloperToolsSupport.ColorResource(name: "headerTextColor", bundle: resourceBundle)

    #warning("The \"headerTextColorColor\" color asset name resolves to the symbol \"headerText\" which already exists. Try renaming the asset.")

    /// The "highlightColor" asset catalog color resource.
    static let highlight = DeveloperToolsSupport.ColorResource(name: "highlightColor", bundle: resourceBundle)

    #warning("The \"highlightColorColor\" color asset name resolves to the symbol \"highlight\" which already exists. Try renaming the asset.")

    /// The "ignoresAlpha" asset catalog color resource.
    static let ignoresAlpha = DeveloperToolsSupport.ColorResource(name: "ignoresAlpha", bundle: resourceBundle)

    /// The "image" asset catalog color resource.
    static let image = DeveloperToolsSupport.ColorResource(name: "image", bundle: resourceBundle)

    /// The "imageTypes" asset catalog color resource.
    static let imageTypes = DeveloperToolsSupport.ColorResource(name: "imageTypes", bundle: resourceBundle)

    /// The "indigo" asset catalog color resource.
    static let indigo = DeveloperToolsSupport.ColorResource(name: "indigo", bundle: resourceBundle)

    /// The "infoName" asset catalog color resource.
    static let infoName = DeveloperToolsSupport.ColorResource(name: "infoName", bundle: resourceBundle)

    /// The "invalidDataFreestandingTemplateName" asset catalog color resource.
    static let invalidDataFreestandingTemplateName = DeveloperToolsSupport.ColorResource(name: "invalidDataFreestandingTemplateName", bundle: resourceBundle)

    /// The "keyboardFocusIndicatorColor" asset catalog color resource.
    static let keyboardFocusIndicator = DeveloperToolsSupport.ColorResource(name: "keyboardFocusIndicatorColor", bundle: resourceBundle)

    #warning("The \"keyboardFocusIndicatorColorColor\" color asset name resolves to the symbol \"keyboardFocusIndicator\" which already exists. Try renaming the asset.")

    /// The "knobColor" asset catalog color resource.
    static let knob = DeveloperToolsSupport.ColorResource(name: "knobColor", bundle: resourceBundle)

    #warning("The \"knobColorColor\" color asset name resolves to the symbol \"knob\" which already exists. Try renaming the asset.")

    /// The "label" asset catalog color resource.
    static let label = DeveloperToolsSupport.ColorResource(name: "label", bundle: resourceBundle)

    #warning("The \"labelColor\" color asset name resolves to the symbol \"label\" which already exists. Try renaming the asset.")

    #warning("The \"labelColorColor\" color asset name resolves to the symbol \"label\" which already exists. Try renaming the asset.")

    /// The "labelFontSize" asset catalog color resource.
    static let labelFontSize = DeveloperToolsSupport.ColorResource(name: "labelFontSize", bundle: resourceBundle)

    /// The "leftFacingTriangleTemplateName" asset catalog color resource.
    static let leftFacingTriangleTemplateName = DeveloperToolsSupport.ColorResource(name: "leftFacingTriangleTemplateName", bundle: resourceBundle)

    /// The "lightGray" asset catalog color resource.
    static let lightGray = DeveloperToolsSupport.ColorResource(name: "lightGray", bundle: resourceBundle)

    /// The "lightText" asset catalog color resource.
    static let lightText = DeveloperToolsSupport.ColorResource(name: "lightText", bundle: resourceBundle)

    /// The "link" asset catalog color resource.
    static let link = DeveloperToolsSupport.ColorResource(name: "link", bundle: resourceBundle)

    #warning("The \"linkColor\" color asset name resolves to the symbol \"link\" which already exists. Try renaming the asset.")

    #warning("The \"linkColorColor\" color asset name resolves to the symbol \"link\" which already exists. Try renaming the asset.")

    /// The "magenta" asset catalog color resource.
    static let magenta = DeveloperToolsSupport.ColorResource(name: "magenta", bundle: resourceBundle)

    /// The "mint" asset catalog color resource.
    static let mint = DeveloperToolsSupport.ColorResource(name: "mint", bundle: resourceBundle)

    /// The "mobileMeName" asset catalog color resource.
    static let mobileMeName = DeveloperToolsSupport.ColorResource(name: "mobileMeName", bundle: resourceBundle)

    /// The "networkName" asset catalog color resource.
    static let networkName = DeveloperToolsSupport.ColorResource(name: "networkName", bundle: resourceBundle)

    /// The "opaqueSeparator" asset catalog color resource.
    static let opaqueSeparator = DeveloperToolsSupport.ColorResource(name: "opaqueSeparator", bundle: resourceBundle)

    /// The "orange" asset catalog color resource.
    static let orange = DeveloperToolsSupport.ColorResource(name: "orange", bundle: resourceBundle)

    /// The "p3" asset catalog color resource.
    static let p3 = DeveloperToolsSupport.ColorResource(name: "p3", bundle: resourceBundle)

    /// The "pink" asset catalog color resource.
    static let pink = DeveloperToolsSupport.ColorResource(name: "pink", bundle: resourceBundle)

    /// The "placeholderText" asset catalog color resource.
    static let placeholderText = DeveloperToolsSupport.ColorResource(name: "placeholderText", bundle: resourceBundle)

    #warning("The \"placeholderTextColor\" color asset name resolves to the symbol \"placeholderText\" which already exists. Try renaming the asset.")

    #warning("The \"placeholderTextColorColor\" color asset name resolves to the symbol \"placeholderText\" which already exists. Try renaming the asset.")

    /// The "primary" asset catalog color resource.
    static let primary = DeveloperToolsSupport.ColorResource(name: "primary", bundle: resourceBundle)

    /// The "purple" asset catalog color resource.
    static let purple = DeveloperToolsSupport.ColorResource(name: "purple", bundle: resourceBundle)

    /// The "quaternaryLabel" asset catalog color resource.
    static let quaternaryLabel = DeveloperToolsSupport.ColorResource(name: "quaternaryLabel", bundle: resourceBundle)

    #warning("The \"quaternaryLabelColor\" color asset name resolves to the symbol \"quaternaryLabel\" which already exists. Try renaming the asset.")

    #warning("The \"quaternaryLabelColorColor\" color asset name resolves to the symbol \"quaternaryLabel\" which already exists. Try renaming the asset.")

    /// The "quaternarySystemFill" asset catalog color resource.
    static let quaternarySystemFill = DeveloperToolsSupport.ColorResource(name: "quaternarySystemFill", bundle: resourceBundle)

    /// The "red" asset catalog color resource.
    static let red = DeveloperToolsSupport.ColorResource(name: "red", bundle: resourceBundle)

    /// The "refreshFreestandingTemplateName" asset catalog color resource.
    static let refreshFreestandingTemplateName = DeveloperToolsSupport.ColorResource(name: "refreshFreestandingTemplateName", bundle: resourceBundle)

    /// The "remove" asset catalog color resource.
    static let remove = DeveloperToolsSupport.ColorResource(name: "remove", bundle: resourceBundle)

    /// The "revealFreestandingTemplateName" asset catalog color resource.
    static let revealFreestandingTemplateName = DeveloperToolsSupport.ColorResource(name: "revealFreestandingTemplateName", bundle: resourceBundle)

    /// The "rightFacingTriangleTemplateName" asset catalog color resource.
    static let rightFacingTriangleTemplateName = DeveloperToolsSupport.ColorResource(name: "rightFacingTriangleTemplateName", bundle: resourceBundle)

    /// The "scrollBarColor" asset catalog color resource.
    static let scrollBar = DeveloperToolsSupport.ColorResource(name: "scrollBarColor", bundle: resourceBundle)

    #warning("The \"scrollBarColorColor\" color asset name resolves to the symbol \"scrollBar\" which already exists. Try renaming the asset.")

    /// The "scrubberTexturedBackground" asset catalog color resource.
    static let scrubberTexturedBackground = DeveloperToolsSupport.ColorResource(name: "scrubberTexturedBackground", bundle: resourceBundle)

    /// The "secondary" asset catalog color resource.
    static let secondary = DeveloperToolsSupport.ColorResource(name: "secondary", bundle: resourceBundle)

    /// The "secondaryLabel" asset catalog color resource.
    static let secondaryLabel = DeveloperToolsSupport.ColorResource(name: "secondaryLabel", bundle: resourceBundle)

    #warning("The \"secondaryLabelColor\" color asset name resolves to the symbol \"secondaryLabel\" which already exists. Try renaming the asset.")

    #warning("The \"secondaryLabelColorColor\" color asset name resolves to the symbol \"secondaryLabel\" which already exists. Try renaming the asset.")

    /// The "secondarySelectedControlColor" asset catalog color resource.
    static let secondarySelectedControl = DeveloperToolsSupport.ColorResource(name: "secondarySelectedControlColor", bundle: resourceBundle)

    #warning("The \"secondarySelectedControlColorColor\" color asset name resolves to the symbol \"secondarySelectedControl\" which already exists. Try renaming the asset.")

    /// The "secondarySystemBackground" asset catalog color resource.
    static let secondarySystemBackground = DeveloperToolsSupport.ColorResource(name: "secondarySystemBackground", bundle: resourceBundle)

    /// The "secondarySystemFill" asset catalog color resource.
    static let secondarySystemFill = DeveloperToolsSupport.ColorResource(name: "secondarySystemFill", bundle: resourceBundle)

    /// The "secondarySystemGroupedBackground" asset catalog color resource.
    static let secondarySystemGroupedBackground = DeveloperToolsSupport.ColorResource(name: "secondarySystemGroupedBackground", bundle: resourceBundle)

    /// The "selectedContentBackgroundColor" asset catalog color resource.
    static let selectedContentBackground = DeveloperToolsSupport.ColorResource(name: "selectedContentBackgroundColor", bundle: resourceBundle)

    #warning("The \"selectedContentBackgroundColorColor\" color asset name resolves to the symbol \"selectedContentBackground\" which already exists. Try renaming the asset.")

    /// The "selectedControlColor" asset catalog color resource.
    static let selectedControl = DeveloperToolsSupport.ColorResource(name: "selectedControlColor", bundle: resourceBundle)

    #warning("The \"selectedControlColorColor\" color asset name resolves to the symbol \"selectedControl\" which already exists. Try renaming the asset.")

    /// The "selectedControlTextColor" asset catalog color resource.
    static let selectedControlText = DeveloperToolsSupport.ColorResource(name: "selectedControlTextColor", bundle: resourceBundle)

    #warning("The \"selectedControlTextColorColor\" color asset name resolves to the symbol \"selectedControlText\" which already exists. Try renaming the asset.")

    /// The "selectedKnobColor" asset catalog color resource.
    static let selectedKnob = DeveloperToolsSupport.ColorResource(name: "selectedKnobColor", bundle: resourceBundle)

    #warning("The \"selectedKnobColorColor\" color asset name resolves to the symbol \"selectedKnob\" which already exists. Try renaming the asset.")

    /// The "selectedMenuItemColor" asset catalog color resource.
    static let selectedMenuItem = DeveloperToolsSupport.ColorResource(name: "selectedMenuItemColor", bundle: resourceBundle)

    #warning("The \"selectedMenuItemColorColor\" color asset name resolves to the symbol \"selectedMenuItem\" which already exists. Try renaming the asset.")

    /// The "selectedMenuItemTextColor" asset catalog color resource.
    static let selectedMenuItemText = DeveloperToolsSupport.ColorResource(name: "selectedMenuItemTextColor", bundle: resourceBundle)

    #warning("The \"selectedMenuItemTextColorColor\" color asset name resolves to the symbol \"selectedMenuItemText\" which already exists. Try renaming the asset.")

    /// The "selectedTextBackgroundColor" asset catalog color resource.
    static let selectedTextBackground = DeveloperToolsSupport.ColorResource(name: "selectedTextBackgroundColor", bundle: resourceBundle)

    #warning("The \"selectedTextBackgroundColorColor\" color asset name resolves to the symbol \"selectedTextBackground\" which already exists. Try renaming the asset.")

    /// The "selectedTextColor" asset catalog color resource.
    static let selectedText = DeveloperToolsSupport.ColorResource(name: "selectedTextColor", bundle: resourceBundle)

    #warning("The \"selectedTextColorColor\" color asset name resolves to the symbol \"selectedText\" which already exists. Try renaming the asset.")

    /// The "separator" asset catalog color resource.
    static let separator = DeveloperToolsSupport.ColorResource(name: "separator", bundle: resourceBundle)

    #warning("The \"separatorColor\" color asset name resolves to the symbol \"separator\" which already exists. Try renaming the asset.")

    #warning("The \"separatorColorColor\" color asset name resolves to the symbol \"separator\" which already exists. Try renaming the asset.")

    /// The "shadowColor" asset catalog color resource.
    static let shadow = DeveloperToolsSupport.ColorResource(name: "shadowColor", bundle: resourceBundle)

    #warning("The \"shadowColorColor\" color asset name resolves to the symbol \"shadow\" which already exists. Try renaming the asset.")

    /// The "smallSystemFontSize" asset catalog color resource.
    static let smallSystemFontSize = DeveloperToolsSupport.ColorResource(name: "smallSystemFontSize", bundle: resourceBundle)

    /// The "statusNoneName" asset catalog color resource.
    static let statusNoneName = DeveloperToolsSupport.ColorResource(name: "statusNoneName", bundle: resourceBundle)

    /// The "statusPartiallyAvailableName" asset catalog color resource.
    static let statusPartiallyAvailableName = DeveloperToolsSupport.ColorResource(name: "statusPartiallyAvailableName", bundle: resourceBundle)

    /// The "stopProgressFreestandingTemplateName" asset catalog color resource.
    static let stopProgressFreestandingTemplateName = DeveloperToolsSupport.ColorResource(name: "stopProgressFreestandingTemplateName", bundle: resourceBundle)

    /// The "systemBackground" asset catalog color resource.
    static let systemBackground = DeveloperToolsSupport.ColorResource(name: "systemBackground", bundle: resourceBundle)

    /// The "systemBlue" asset catalog color resource.
    static let systemBlue = DeveloperToolsSupport.ColorResource(name: "systemBlue", bundle: resourceBundle)

    /// The "systemBrown" asset catalog color resource.
    static let systemBrown = DeveloperToolsSupport.ColorResource(name: "systemBrown", bundle: resourceBundle)

    /// The "systemColorsDidChangeNotification" asset catalog color resource.
    static let systemColorsDidChangeNotification = DeveloperToolsSupport.ColorResource(name: "systemColorsDidChangeNotification", bundle: resourceBundle)

    /// The "systemCyan" asset catalog color resource.
    static let systemCyan = DeveloperToolsSupport.ColorResource(name: "systemCyan", bundle: resourceBundle)

    /// The "systemFill" asset catalog color resource.
    static let systemFill = DeveloperToolsSupport.ColorResource(name: "systemFill", bundle: resourceBundle)

    /// The "systemFontSize" asset catalog color resource.
    static let systemFontSize = DeveloperToolsSupport.ColorResource(name: "systemFontSize", bundle: resourceBundle)

    /// The "systemGray" asset catalog color resource.
    static let systemGray = DeveloperToolsSupport.ColorResource(name: "systemGray", bundle: resourceBundle)

    /// The "systemGray2" asset catalog color resource.
    static let systemGray2 = DeveloperToolsSupport.ColorResource(name: "systemGray2", bundle: resourceBundle)

    /// The "systemGray3" asset catalog color resource.
    static let systemGray3 = DeveloperToolsSupport.ColorResource(name: "systemGray3", bundle: resourceBundle)

    /// The "systemGray4" asset catalog color resource.
    static let systemGray4 = DeveloperToolsSupport.ColorResource(name: "systemGray4", bundle: resourceBundle)

    /// The "systemGray5" asset catalog color resource.
    static let systemGray5 = DeveloperToolsSupport.ColorResource(name: "systemGray5", bundle: resourceBundle)

    /// The "systemGray6" asset catalog color resource.
    static let systemGray6 = DeveloperToolsSupport.ColorResource(name: "systemGray6", bundle: resourceBundle)

    /// The "systemGreen" asset catalog color resource.
    static let systemGreen = DeveloperToolsSupport.ColorResource(name: "systemGreen", bundle: resourceBundle)

    /// The "systemGroupedBackground" asset catalog color resource.
    static let systemGroupedBackground = DeveloperToolsSupport.ColorResource(name: "systemGroupedBackground", bundle: resourceBundle)

    /// The "systemIndigo" asset catalog color resource.
    static let systemIndigo = DeveloperToolsSupport.ColorResource(name: "systemIndigo", bundle: resourceBundle)

    /// The "systemMint" asset catalog color resource.
    static let systemMint = DeveloperToolsSupport.ColorResource(name: "systemMint", bundle: resourceBundle)

    /// The "systemOrange" asset catalog color resource.
    static let systemOrange = DeveloperToolsSupport.ColorResource(name: "systemOrange", bundle: resourceBundle)

    /// The "systemPink" asset catalog color resource.
    static let systemPink = DeveloperToolsSupport.ColorResource(name: "systemPink", bundle: resourceBundle)

    /// The "systemPurple" asset catalog color resource.
    static let systemPurple = DeveloperToolsSupport.ColorResource(name: "systemPurple", bundle: resourceBundle)

    /// The "systemRed" asset catalog color resource.
    static let systemRed = DeveloperToolsSupport.ColorResource(name: "systemRed", bundle: resourceBundle)

    /// The "systemTeal" asset catalog color resource.
    static let systemTeal = DeveloperToolsSupport.ColorResource(name: "systemTeal", bundle: resourceBundle)

    /// The "systemYellow" asset catalog color resource.
    static let systemYellow = DeveloperToolsSupport.ColorResource(name: "systemYellow", bundle: resourceBundle)

    /// The "teal" asset catalog color resource.
    static let teal = DeveloperToolsSupport.ColorResource(name: "teal", bundle: resourceBundle)

    /// The "tertiaryLabel" asset catalog color resource.
    static let tertiaryLabel = DeveloperToolsSupport.ColorResource(name: "tertiaryLabel", bundle: resourceBundle)

    #warning("The \"tertiaryLabelColor\" color asset name resolves to the symbol \"tertiaryLabel\" which already exists. Try renaming the asset.")

    #warning("The \"tertiaryLabelColorColor\" color asset name resolves to the symbol \"tertiaryLabel\" which already exists. Try renaming the asset.")

    /// The "tertiarySystemBackground" asset catalog color resource.
    static let tertiarySystemBackground = DeveloperToolsSupport.ColorResource(name: "tertiarySystemBackground", bundle: resourceBundle)

    /// The "tertiarySystemFill" asset catalog color resource.
    static let tertiarySystemFill = DeveloperToolsSupport.ColorResource(name: "tertiarySystemFill", bundle: resourceBundle)

    /// The "tertiarySystemGroupedBackground" asset catalog color resource.
    static let tertiarySystemGroupedBackground = DeveloperToolsSupport.ColorResource(name: "tertiarySystemGroupedBackground", bundle: resourceBundle)

    /// The "textBackgroundColor" asset catalog color resource.
    static let textBackground = DeveloperToolsSupport.ColorResource(name: "textBackgroundColor", bundle: resourceBundle)

    #warning("The \"textBackgroundColorColor\" color asset name resolves to the symbol \"textBackground\" which already exists. Try renaming the asset.")

    /// The "textColor" asset catalog color resource.
    static let text = DeveloperToolsSupport.ColorResource(name: "textColor", bundle: resourceBundle)

    #warning("The \"textColorColor\" color asset name resolves to the symbol \"text\" which already exists. Try renaming the asset.")

    /// The "tintColor" asset catalog color resource.
    static let tint = DeveloperToolsSupport.ColorResource(name: "tintColor", bundle: resourceBundle)

    #warning("The \"tintColorColor\" color asset name resolves to the symbol \"tint\" which already exists. Try renaming the asset.")

    /// The "touchBarAddDetailTemplateName" asset catalog color resource.
    static let touchBarAddDetailTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarAddDetailTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioInputMuteTemplateName" asset catalog color resource.
    static let touchBarAudioInputMuteTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarAudioInputMuteTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioInputTemplateName" asset catalog color resource.
    static let touchBarAudioInputTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarAudioInputTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputMuteTemplateName" asset catalog color resource.
    static let touchBarAudioOutputMuteTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarAudioOutputMuteTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputVolumeHighTemplateName" asset catalog color resource.
    static let touchBarAudioOutputVolumeHighTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarAudioOutputVolumeHighTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputVolumeLowTemplateName" asset catalog color resource.
    static let touchBarAudioOutputVolumeLowTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarAudioOutputVolumeLowTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputVolumeMediumTemplateName" asset catalog color resource.
    static let touchBarAudioOutputVolumeMediumTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarAudioOutputVolumeMediumTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputVolumeOffTemplateName" asset catalog color resource.
    static let touchBarAudioOutputVolumeOffTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarAudioOutputVolumeOffTemplateName", bundle: resourceBundle)

    /// The "touchBarBookmarksTemplateName" asset catalog color resource.
    static let touchBarBookmarksTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarBookmarksTemplateName", bundle: resourceBundle)

    /// The "touchBarColorPickerStrokeName" asset catalog color resource.
    static let touchBarColorPickerStrokeName = DeveloperToolsSupport.ColorResource(name: "touchBarColorPickerStrokeName", bundle: resourceBundle)

    /// The "touchBarCommunicationAudioTemplateName" asset catalog color resource.
    static let touchBarCommunicationAudioTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarCommunicationAudioTemplateName", bundle: resourceBundle)

    /// The "touchBarCommunicationVideoTemplateName" asset catalog color resource.
    static let touchBarCommunicationVideoTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarCommunicationVideoTemplateName", bundle: resourceBundle)

    /// The "touchBarEnterFullScreenTemplateName" asset catalog color resource.
    static let touchBarEnterFullScreenTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarEnterFullScreenTemplateName", bundle: resourceBundle)

    /// The "touchBarExitFullScreenTemplateName" asset catalog color resource.
    static let touchBarExitFullScreenTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarExitFullScreenTemplateName", bundle: resourceBundle)

    /// The "touchBarFastForwardTemplateName" asset catalog color resource.
    static let touchBarFastForwardTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarFastForwardTemplateName", bundle: resourceBundle)

    /// The "touchBarFolderCopyToTemplateName" asset catalog color resource.
    static let touchBarFolderCopyToTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarFolderCopyToTemplateName", bundle: resourceBundle)

    /// The "touchBarFolderMoveToTemplateName" asset catalog color resource.
    static let touchBarFolderMoveToTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarFolderMoveToTemplateName", bundle: resourceBundle)

    /// The "touchBarGoForwardTemplateName" asset catalog color resource.
    static let touchBarGoForwardTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarGoForwardTemplateName", bundle: resourceBundle)

    /// The "touchBarNewFolderTemplateName" asset catalog color resource.
    static let touchBarNewFolderTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarNewFolderTemplateName", bundle: resourceBundle)

    /// The "touchBarNewMessageTemplateName" asset catalog color resource.
    static let touchBarNewMessageTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarNewMessageTemplateName", bundle: resourceBundle)

    /// The "touchBarOpenInBrowserTemplateName" asset catalog color resource.
    static let touchBarOpenInBrowserTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarOpenInBrowserTemplateName", bundle: resourceBundle)

    /// The "touchBarPlayPauseTemplateName" asset catalog color resource.
    static let touchBarPlayPauseTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarPlayPauseTemplateName", bundle: resourceBundle)

    /// The "touchBarQuickLookTemplateName" asset catalog color resource.
    static let touchBarQuickLookTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarQuickLookTemplateName", bundle: resourceBundle)

    /// The "touchBarRecordStartTemplateName" asset catalog color resource.
    static let touchBarRecordStartTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarRecordStartTemplateName", bundle: resourceBundle)

    /// The "touchBarRecordStopTemplateName" asset catalog color resource.
    static let touchBarRecordStopTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarRecordStopTemplateName", bundle: resourceBundle)

    /// The "touchBarRotateLeftTemplateName" asset catalog color resource.
    static let touchBarRotateLeftTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarRotateLeftTemplateName", bundle: resourceBundle)

    /// The "touchBarRotateRightTemplateName" asset catalog color resource.
    static let touchBarRotateRightTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarRotateRightTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipAhead15SecondsTemplateName" asset catalog color resource.
    static let touchBarSkipAhead15SecondsTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarSkipAhead15SecondsTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipAhead30SecondsTemplateName" asset catalog color resource.
    static let touchBarSkipAhead30SecondsTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarSkipAhead30SecondsTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipAheadTemplateName" asset catalog color resource.
    static let touchBarSkipAheadTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarSkipAheadTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipBack15SecondsTemplateName" asset catalog color resource.
    static let touchBarSkipBack15SecondsTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarSkipBack15SecondsTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipBack30SecondsTemplateName" asset catalog color resource.
    static let touchBarSkipBack30SecondsTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarSkipBack30SecondsTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipToEndTemplateName" asset catalog color resource.
    static let touchBarSkipToEndTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarSkipToEndTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipToStartTemplateName" asset catalog color resource.
    static let touchBarSkipToStartTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarSkipToStartTemplateName", bundle: resourceBundle)

    /// The "touchBarSlideshowTemplateName" asset catalog color resource.
    static let touchBarSlideshowTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarSlideshowTemplateName", bundle: resourceBundle)

    /// The "touchBarTextCenterAlignTemplateName" asset catalog color resource.
    static let touchBarTextCenterAlignTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarTextCenterAlignTemplateName", bundle: resourceBundle)

    /// The "touchBarTextItalicTemplateName" asset catalog color resource.
    static let touchBarTextItalicTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarTextItalicTemplateName", bundle: resourceBundle)

    /// The "touchBarTextJustifiedAlignTemplateName" asset catalog color resource.
    static let touchBarTextJustifiedAlignTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarTextJustifiedAlignTemplateName", bundle: resourceBundle)

    /// The "touchBarTextLeftAlignTemplateName" asset catalog color resource.
    static let touchBarTextLeftAlignTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarTextLeftAlignTemplateName", bundle: resourceBundle)

    /// The "touchBarTextRightAlignTemplateName" asset catalog color resource.
    static let touchBarTextRightAlignTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarTextRightAlignTemplateName", bundle: resourceBundle)

    /// The "touchBarTextStrikethroughTemplateName" asset catalog color resource.
    static let touchBarTextStrikethroughTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarTextStrikethroughTemplateName", bundle: resourceBundle)

    /// The "touchBarTextUnderlineTemplateName" asset catalog color resource.
    static let touchBarTextUnderlineTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarTextUnderlineTemplateName", bundle: resourceBundle)

    /// The "touchBarUserGroupTemplateName" asset catalog color resource.
    static let touchBarUserGroupTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarUserGroupTemplateName", bundle: resourceBundle)

    /// The "touchBarVolumeDownTemplateName" asset catalog color resource.
    static let touchBarVolumeDownTemplateName = DeveloperToolsSupport.ColorResource(name: "touchBarVolumeDownTemplateName", bundle: resourceBundle)

    /// The "transferRepresentation" asset catalog color resource.
    static let transferRepresentation = DeveloperToolsSupport.ColorResource(name: "transferRepresentation", bundle: resourceBundle)

    /// The "trashEmptyName" asset catalog color resource.
    static let trashEmptyName = DeveloperToolsSupport.ColorResource(name: "trashEmptyName", bundle: resourceBundle)

    /// The "trashFullName" asset catalog color resource.
    static let trashFullName = DeveloperToolsSupport.ColorResource(name: "trashFullName", bundle: resourceBundle)

    /// The "underPageBackgroundColor" asset catalog color resource.
    static let underPageBackground = DeveloperToolsSupport.ColorResource(name: "underPageBackgroundColor", bundle: resourceBundle)

    #warning("The \"underPageBackgroundColorColor\" color asset name resolves to the symbol \"underPageBackground\" which already exists. Try renaming the asset.")

    /// The "unemphasizedSelectedContentBackgroundColor" asset catalog color resource.
    static let unemphasizedSelectedContentBackground = DeveloperToolsSupport.ColorResource(name: "unemphasizedSelectedContentBackgroundColor", bundle: resourceBundle)

    #warning("The \"unemphasizedSelectedContentBackgroundColorColor\" color asset name resolves to the symbol \"unemphasizedSelectedContentBackground\" which already exists. Try renaming the asset.")

    /// The "unemphasizedSelectedTextBackgroundColor" asset catalog color resource.
    static let unemphasizedSelectedTextBackground = DeveloperToolsSupport.ColorResource(name: "unemphasizedSelectedTextBackgroundColor", bundle: resourceBundle)

    #warning("The \"unemphasizedSelectedTextBackgroundColorColor\" color asset name resolves to the symbol \"unemphasizedSelectedTextBackground\" which already exists. Try renaming the asset.")

    /// The "unemphasizedSelectedTextColor" asset catalog color resource.
    static let unemphasizedSelectedText = DeveloperToolsSupport.ColorResource(name: "unemphasizedSelectedTextColor", bundle: resourceBundle)

    #warning("The \"unemphasizedSelectedTextColorColor\" color asset name resolves to the symbol \"unemphasizedSelectedText\" which already exists. Try renaming the asset.")

    /// The "userGroupName" asset catalog color resource.
    static let userGroupName = DeveloperToolsSupport.ColorResource(name: "userGroupName", bundle: resourceBundle)

    /// The "userGuestName" asset catalog color resource.
    static let userGuestName = DeveloperToolsSupport.ColorResource(name: "userGuestName", bundle: resourceBundle)

    /// The "userName" asset catalog color resource.
    static let userName = DeveloperToolsSupport.ColorResource(name: "userName", bundle: resourceBundle)

    /// The "white" asset catalog color resource.
    static let white = DeveloperToolsSupport.ColorResource(name: "white", bundle: resourceBundle)

    /// The "windowBackgroundColor" asset catalog color resource.
    static let windowBackground = DeveloperToolsSupport.ColorResource(name: "windowBackgroundColor", bundle: resourceBundle)

    #warning("The \"windowBackgroundColorColor\" color asset name resolves to the symbol \"windowBackground\" which already exists. Try renaming the asset.")

    /// The "windowFrameColor" asset catalog color resource.
    static let windowFrame = DeveloperToolsSupport.ColorResource(name: "windowFrameColor", bundle: resourceBundle)

    #warning("The \"windowFrameColorColor\" color asset name resolves to the symbol \"windowFrame\" which already exists. Try renaming the asset.")

    /// The "windowFrameTextColor" asset catalog color resource.
    static let windowFrameText = DeveloperToolsSupport.ColorResource(name: "windowFrameTextColor", bundle: resourceBundle)

    #warning("The \"windowFrameTextColorColor\" color asset name resolves to the symbol \"windowFrameText\" which already exists. Try renaming the asset.")

    /// The "yellow" asset catalog color resource.
    static let yellow = DeveloperToolsSupport.ColorResource(name: "yellow", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "accentColor" asset catalog image resource.
    static let accent = DeveloperToolsSupport.ImageResource(name: "accentColor", bundle: resourceBundle)

    #warning("The \"accentColorColor\" image asset name resolves to the symbol \"accent\" which already exists. Try renaming the asset.")

    /// The "actions" asset catalog image resource.
    static let actions = DeveloperToolsSupport.ImageResource(name: "actions", bundle: resourceBundle)

    /// The "add" asset catalog image resource.
    static let add = DeveloperToolsSupport.ImageResource(name: "add", bundle: resourceBundle)

    /// The "addTemplateName" asset catalog image resource.
    static let addTemplateName = DeveloperToolsSupport.ImageResource(name: "addTemplateName", bundle: resourceBundle)

    /// The "advancedName" asset catalog image resource.
    static let advancedName = DeveloperToolsSupport.ImageResource(name: "advancedName", bundle: resourceBundle)

    /// The "alternateSelectedControlColor" asset catalog image resource.
    static let alternateSelectedControl = DeveloperToolsSupport.ImageResource(name: "alternateSelectedControlColor", bundle: resourceBundle)

    #warning("The \"alternateSelectedControlColorColor\" image asset name resolves to the symbol \"alternateSelectedControl\" which already exists. Try renaming the asset.")

    /// The "alternateSelectedControlTextColor" asset catalog image resource.
    static let alternateSelectedControlText = DeveloperToolsSupport.ImageResource(name: "alternateSelectedControlTextColor", bundle: resourceBundle)

    #warning("The \"alternateSelectedControlTextColorColor\" image asset name resolves to the symbol \"alternateSelectedControlText\" which already exists. Try renaming the asset.")

    /// The "alternatingContentBackgroundColors" asset catalog image resource.
    static let alternatingContentBackgroundColors = DeveloperToolsSupport.ImageResource(name: "alternatingContentBackgroundColors", bundle: resourceBundle)

    /// The "black" asset catalog image resource.
    static let black = DeveloperToolsSupport.ImageResource(name: "black", bundle: resourceBundle)

    /// The "blue" asset catalog image resource.
    static let blue = DeveloperToolsSupport.ImageResource(name: "blue", bundle: resourceBundle)

    /// The "bonjourName" asset catalog image resource.
    static let bonjourName = DeveloperToolsSupport.ImageResource(name: "bonjourName", bundle: resourceBundle)

    /// The "brown" asset catalog image resource.
    static let brown = DeveloperToolsSupport.ImageResource(name: "brown", bundle: resourceBundle)

    /// The "buttonFontSize" asset catalog image resource.
    static let buttonFontSize = DeveloperToolsSupport.ImageResource(name: "buttonFontSize", bundle: resourceBundle)

    /// The "cautionName" asset catalog image resource.
    static let cautionName = DeveloperToolsSupport.ImageResource(name: "cautionName", bundle: resourceBundle)

    /// The "checkmark" asset catalog image resource.
    static let checkmark = DeveloperToolsSupport.ImageResource(name: "checkmark", bundle: resourceBundle)

    /// The "clear" asset catalog image resource.
    static let clear = DeveloperToolsSupport.ImageResource(name: "clear", bundle: resourceBundle)

    /// The "color" asset catalog image resource.
    static let color = DeveloperToolsSupport.ImageResource(name: "color", bundle: resourceBundle)

    /// The "colorPanelName" asset catalog image resource.
    static let colorPanelName = DeveloperToolsSupport.ImageResource(name: "colorPanelName", bundle: resourceBundle)

    /// The "computerName" asset catalog image resource.
    static let computerName = DeveloperToolsSupport.ImageResource(name: "computerName", bundle: resourceBundle)

    /// The "controlAccentColor" asset catalog image resource.
    static let controlAccent = DeveloperToolsSupport.ImageResource(name: "controlAccentColor", bundle: resourceBundle)

    #warning("The \"controlAccentColorColor\" image asset name resolves to the symbol \"controlAccent\" which already exists. Try renaming the asset.")

    /// The "controlAlternatingRowBackgroundColors" asset catalog image resource.
    static let controlAlternatingRowBackgroundColors = DeveloperToolsSupport.ImageResource(name: "controlAlternatingRowBackgroundColors", bundle: resourceBundle)

    /// The "controlBackgroundColor" asset catalog image resource.
    static let controlBackground = DeveloperToolsSupport.ImageResource(name: "controlBackgroundColor", bundle: resourceBundle)

    #warning("The \"controlBackgroundColorColor\" image asset name resolves to the symbol \"controlBackground\" which already exists. Try renaming the asset.")

    /// The "controlColor" asset catalog image resource.
    static let control = DeveloperToolsSupport.ImageResource(name: "controlColor", bundle: resourceBundle)

    #warning("The \"controlColorColor\" image asset name resolves to the symbol \"control\" which already exists. Try renaming the asset.")

    /// The "controlDarkShadowColor" asset catalog image resource.
    static let controlDarkShadow = DeveloperToolsSupport.ImageResource(name: "controlDarkShadowColor", bundle: resourceBundle)

    #warning("The \"controlDarkShadowColorColor\" image asset name resolves to the symbol \"controlDarkShadow\" which already exists. Try renaming the asset.")

    /// The "controlHighlightColor" asset catalog image resource.
    static let controlHighlight = DeveloperToolsSupport.ImageResource(name: "controlHighlightColor", bundle: resourceBundle)

    #warning("The \"controlHighlightColorColor\" image asset name resolves to the symbol \"controlHighlight\" which already exists. Try renaming the asset.")

    /// The "controlLightHighlightColor" asset catalog image resource.
    static let controlLightHighlight = DeveloperToolsSupport.ImageResource(name: "controlLightHighlightColor", bundle: resourceBundle)

    #warning("The \"controlLightHighlightColorColor\" image asset name resolves to the symbol \"controlLightHighlight\" which already exists. Try renaming the asset.")

    /// The "controlShadowColor" asset catalog image resource.
    static let controlShadow = DeveloperToolsSupport.ImageResource(name: "controlShadowColor", bundle: resourceBundle)

    #warning("The \"controlShadowColorColor\" image asset name resolves to the symbol \"controlShadow\" which already exists. Try renaming the asset.")

    /// The "controlTextColor" asset catalog image resource.
    static let controlText = DeveloperToolsSupport.ImageResource(name: "controlTextColor", bundle: resourceBundle)

    #warning("The \"controlTextColorColor\" image asset name resolves to the symbol \"controlText\" which already exists. Try renaming the asset.")

    /// The "currentControlTint" asset catalog image resource.
    static let currentControlTint = DeveloperToolsSupport.ImageResource(name: "currentControlTint", bundle: resourceBundle)

    /// The "cyan" asset catalog image resource.
    static let cyan = DeveloperToolsSupport.ImageResource(name: "cyan", bundle: resourceBundle)

    /// The "darkGray" asset catalog image resource.
    static let darkGray = DeveloperToolsSupport.ImageResource(name: "darkGray", bundle: resourceBundle)

    /// The "darkText" asset catalog image resource.
    static let darkText = DeveloperToolsSupport.ImageResource(name: "darkText", bundle: resourceBundle)

    /// The "disabledControlTextColor" asset catalog image resource.
    static let disabledControlText = DeveloperToolsSupport.ImageResource(name: "disabledControlTextColor", bundle: resourceBundle)

    #warning("The \"disabledControlTextColorColor\" image asset name resolves to the symbol \"disabledControlText\" which already exists. Try renaming the asset.")

    /// The "everyoneName" asset catalog image resource.
    static let everyoneName = DeveloperToolsSupport.ImageResource(name: "everyoneName", bundle: resourceBundle)

    /// The "fV" asset catalog image resource.
    static let fV = DeveloperToolsSupport.ImageResource(name: "fV", bundle: resourceBundle)

    /// The "findHighlightColor" asset catalog image resource.
    static let findHighlight = DeveloperToolsSupport.ImageResource(name: "findHighlightColor", bundle: resourceBundle)

    #warning("The \"findHighlightColorColor\" image asset name resolves to the symbol \"findHighlight\" which already exists. Try renaming the asset.")

    /// The "folderName" asset catalog image resource.
    static let folderName = DeveloperToolsSupport.ImageResource(name: "folderName", bundle: resourceBundle)

    /// The "folderSmartName" asset catalog image resource.
    static let folderSmartName = DeveloperToolsSupport.ImageResource(name: "folderSmartName", bundle: resourceBundle)

    /// The "followLinkFreestandingTemplateName" asset catalog image resource.
    static let followLinkFreestandingTemplateName = DeveloperToolsSupport.ImageResource(name: "followLinkFreestandingTemplateName", bundle: resourceBundle)

    /// The "fontPanelName" asset catalog image resource.
    static let fontPanelName = DeveloperToolsSupport.ImageResource(name: "fontPanelName", bundle: resourceBundle)

    /// The "gray" asset catalog image resource.
    static let gray = DeveloperToolsSupport.ImageResource(name: "gray", bundle: resourceBundle)

    /// The "green" asset catalog image resource.
    static let green = DeveloperToolsSupport.ImageResource(name: "green", bundle: resourceBundle)

    /// The "gridColor" asset catalog image resource.
    static let grid = DeveloperToolsSupport.ImageResource(name: "gridColor", bundle: resourceBundle)

    #warning("The \"gridColorColor\" image asset name resolves to the symbol \"grid\" which already exists. Try renaming the asset.")

    /// The "groupTableViewBackground" asset catalog image resource.
    static let groupTableViewBackground = DeveloperToolsSupport.ImageResource(name: "groupTableViewBackground", bundle: resourceBundle)

    /// The "headerColor" asset catalog image resource.
    static let header = DeveloperToolsSupport.ImageResource(name: "headerColor", bundle: resourceBundle)

    #warning("The \"headerColorColor\" image asset name resolves to the symbol \"header\" which already exists. Try renaming the asset.")

    /// The "headerTextColor" asset catalog image resource.
    static let headerText = DeveloperToolsSupport.ImageResource(name: "headerTextColor", bundle: resourceBundle)

    #warning("The \"headerTextColorColor\" image asset name resolves to the symbol \"headerText\" which already exists. Try renaming the asset.")

    /// The "highlightColor" asset catalog image resource.
    static let highlight = DeveloperToolsSupport.ImageResource(name: "highlightColor", bundle: resourceBundle)

    #warning("The \"highlightColorColor\" image asset name resolves to the symbol \"highlight\" which already exists. Try renaming the asset.")

    /// The "ignoresAlpha" asset catalog image resource.
    static let ignoresAlpha = DeveloperToolsSupport.ImageResource(name: "ignoresAlpha", bundle: resourceBundle)

    /// The "image" asset catalog image resource.
    static let image = DeveloperToolsSupport.ImageResource(name: "image", bundle: resourceBundle)

    /// The "imageTypes" asset catalog image resource.
    static let imageTypes = DeveloperToolsSupport.ImageResource(name: "imageTypes", bundle: resourceBundle)

    /// The "indigo" asset catalog image resource.
    static let indigo = DeveloperToolsSupport.ImageResource(name: "indigo", bundle: resourceBundle)

    /// The "infoName" asset catalog image resource.
    static let infoName = DeveloperToolsSupport.ImageResource(name: "infoName", bundle: resourceBundle)

    /// The "invalidDataFreestandingTemplateName" asset catalog image resource.
    static let invalidDataFreestandingTemplateName = DeveloperToolsSupport.ImageResource(name: "invalidDataFreestandingTemplateName", bundle: resourceBundle)

    /// The "keyboardFocusIndicatorColor" asset catalog image resource.
    static let keyboardFocusIndicator = DeveloperToolsSupport.ImageResource(name: "keyboardFocusIndicatorColor", bundle: resourceBundle)

    #warning("The \"keyboardFocusIndicatorColorColor\" image asset name resolves to the symbol \"keyboardFocusIndicator\" which already exists. Try renaming the asset.")

    /// The "knobColor" asset catalog image resource.
    static let knob = DeveloperToolsSupport.ImageResource(name: "knobColor", bundle: resourceBundle)

    #warning("The \"knobColorColor\" image asset name resolves to the symbol \"knob\" which already exists. Try renaming the asset.")

    /// The "label" asset catalog image resource.
    static let label = DeveloperToolsSupport.ImageResource(name: "label", bundle: resourceBundle)

    #warning("The \"labelColor\" image asset name resolves to the symbol \"label\" which already exists. Try renaming the asset.")

    #warning("The \"labelColorColor\" image asset name resolves to the symbol \"label\" which already exists. Try renaming the asset.")

    /// The "labelFontSize" asset catalog image resource.
    static let labelFontSize = DeveloperToolsSupport.ImageResource(name: "labelFontSize", bundle: resourceBundle)

    /// The "leftFacingTriangleTemplateName" asset catalog image resource.
    static let leftFacingTriangleTemplateName = DeveloperToolsSupport.ImageResource(name: "leftFacingTriangleTemplateName", bundle: resourceBundle)

    /// The "lightGray" asset catalog image resource.
    static let lightGray = DeveloperToolsSupport.ImageResource(name: "lightGray", bundle: resourceBundle)

    /// The "lightText" asset catalog image resource.
    static let lightText = DeveloperToolsSupport.ImageResource(name: "lightText", bundle: resourceBundle)

    /// The "link" asset catalog image resource.
    static let link = DeveloperToolsSupport.ImageResource(name: "link", bundle: resourceBundle)

    #warning("The \"linkColor\" image asset name resolves to the symbol \"link\" which already exists. Try renaming the asset.")

    #warning("The \"linkColorColor\" image asset name resolves to the symbol \"link\" which already exists. Try renaming the asset.")

    /// The "magenta" asset catalog image resource.
    static let magenta = DeveloperToolsSupport.ImageResource(name: "magenta", bundle: resourceBundle)

    /// The "mint" asset catalog image resource.
    static let mint = DeveloperToolsSupport.ImageResource(name: "mint", bundle: resourceBundle)

    /// The "mobileMeName" asset catalog image resource.
    static let mobileMeName = DeveloperToolsSupport.ImageResource(name: "mobileMeName", bundle: resourceBundle)

    /// The "networkName" asset catalog image resource.
    static let networkName = DeveloperToolsSupport.ImageResource(name: "networkName", bundle: resourceBundle)

    /// The "opaqueSeparator" asset catalog image resource.
    static let opaqueSeparator = DeveloperToolsSupport.ImageResource(name: "opaqueSeparator", bundle: resourceBundle)

    /// The "orange" asset catalog image resource.
    static let orange = DeveloperToolsSupport.ImageResource(name: "orange", bundle: resourceBundle)

    /// The "p3" asset catalog image resource.
    static let p3 = DeveloperToolsSupport.ImageResource(name: "p3", bundle: resourceBundle)

    /// The "pink" asset catalog image resource.
    static let pink = DeveloperToolsSupport.ImageResource(name: "pink", bundle: resourceBundle)

    /// The "placeholderText" asset catalog image resource.
    static let placeholderText = DeveloperToolsSupport.ImageResource(name: "placeholderText", bundle: resourceBundle)

    #warning("The \"placeholderTextColor\" image asset name resolves to the symbol \"placeholderText\" which already exists. Try renaming the asset.")

    #warning("The \"placeholderTextColorColor\" image asset name resolves to the symbol \"placeholderText\" which already exists. Try renaming the asset.")

    /// The "primary" asset catalog image resource.
    static let primary = DeveloperToolsSupport.ImageResource(name: "primary", bundle: resourceBundle)

    /// The "purple" asset catalog image resource.
    static let purple = DeveloperToolsSupport.ImageResource(name: "purple", bundle: resourceBundle)

    /// The "quaternaryLabel" asset catalog image resource.
    static let quaternaryLabel = DeveloperToolsSupport.ImageResource(name: "quaternaryLabel", bundle: resourceBundle)

    #warning("The \"quaternaryLabelColor\" image asset name resolves to the symbol \"quaternaryLabel\" which already exists. Try renaming the asset.")

    #warning("The \"quaternaryLabelColorColor\" image asset name resolves to the symbol \"quaternaryLabel\" which already exists. Try renaming the asset.")

    /// The "quaternarySystemFill" asset catalog image resource.
    static let quaternarySystemFill = DeveloperToolsSupport.ImageResource(name: "quaternarySystemFill", bundle: resourceBundle)

    /// The "red" asset catalog image resource.
    static let red = DeveloperToolsSupport.ImageResource(name: "red", bundle: resourceBundle)

    /// The "refreshFreestandingTemplateName" asset catalog image resource.
    static let refreshFreestandingTemplateName = DeveloperToolsSupport.ImageResource(name: "refreshFreestandingTemplateName", bundle: resourceBundle)

    /// The "remove" asset catalog image resource.
    static let remove = DeveloperToolsSupport.ImageResource(name: "remove", bundle: resourceBundle)

    /// The "revealFreestandingTemplateName" asset catalog image resource.
    static let revealFreestandingTemplateName = DeveloperToolsSupport.ImageResource(name: "revealFreestandingTemplateName", bundle: resourceBundle)

    /// The "rightFacingTriangleTemplateName" asset catalog image resource.
    static let rightFacingTriangleTemplateName = DeveloperToolsSupport.ImageResource(name: "rightFacingTriangleTemplateName", bundle: resourceBundle)

    /// The "scrollBarColor" asset catalog image resource.
    static let scrollBar = DeveloperToolsSupport.ImageResource(name: "scrollBarColor", bundle: resourceBundle)

    #warning("The \"scrollBarColorColor\" image asset name resolves to the symbol \"scrollBar\" which already exists. Try renaming the asset.")

    /// The "scrubberTexturedBackground" asset catalog image resource.
    static let scrubberTexturedBackground = DeveloperToolsSupport.ImageResource(name: "scrubberTexturedBackground", bundle: resourceBundle)

    /// The "secondary" asset catalog image resource.
    static let secondary = DeveloperToolsSupport.ImageResource(name: "secondary", bundle: resourceBundle)

    /// The "secondaryLabel" asset catalog image resource.
    static let secondaryLabel = DeveloperToolsSupport.ImageResource(name: "secondaryLabel", bundle: resourceBundle)

    #warning("The \"secondaryLabelColor\" image asset name resolves to the symbol \"secondaryLabel\" which already exists. Try renaming the asset.")

    #warning("The \"secondaryLabelColorColor\" image asset name resolves to the symbol \"secondaryLabel\" which already exists. Try renaming the asset.")

    /// The "secondarySelectedControlColor" asset catalog image resource.
    static let secondarySelectedControl = DeveloperToolsSupport.ImageResource(name: "secondarySelectedControlColor", bundle: resourceBundle)

    #warning("The \"secondarySelectedControlColorColor\" image asset name resolves to the symbol \"secondarySelectedControl\" which already exists. Try renaming the asset.")

    /// The "secondarySystemBackground" asset catalog image resource.
    static let secondarySystemBackground = DeveloperToolsSupport.ImageResource(name: "secondarySystemBackground", bundle: resourceBundle)

    /// The "secondarySystemFill" asset catalog image resource.
    static let secondarySystemFill = DeveloperToolsSupport.ImageResource(name: "secondarySystemFill", bundle: resourceBundle)

    /// The "secondarySystemGroupedBackground" asset catalog image resource.
    static let secondarySystemGroupedBackground = DeveloperToolsSupport.ImageResource(name: "secondarySystemGroupedBackground", bundle: resourceBundle)

    /// The "selectedContentBackgroundColor" asset catalog image resource.
    static let selectedContentBackground = DeveloperToolsSupport.ImageResource(name: "selectedContentBackgroundColor", bundle: resourceBundle)

    #warning("The \"selectedContentBackgroundColorColor\" image asset name resolves to the symbol \"selectedContentBackground\" which already exists. Try renaming the asset.")

    /// The "selectedControlColor" asset catalog image resource.
    static let selectedControl = DeveloperToolsSupport.ImageResource(name: "selectedControlColor", bundle: resourceBundle)

    #warning("The \"selectedControlColorColor\" image asset name resolves to the symbol \"selectedControl\" which already exists. Try renaming the asset.")

    /// The "selectedControlTextColor" asset catalog image resource.
    static let selectedControlText = DeveloperToolsSupport.ImageResource(name: "selectedControlTextColor", bundle: resourceBundle)

    #warning("The \"selectedControlTextColorColor\" image asset name resolves to the symbol \"selectedControlText\" which already exists. Try renaming the asset.")

    /// The "selectedKnobColor" asset catalog image resource.
    static let selectedKnob = DeveloperToolsSupport.ImageResource(name: "selectedKnobColor", bundle: resourceBundle)

    #warning("The \"selectedKnobColorColor\" image asset name resolves to the symbol \"selectedKnob\" which already exists. Try renaming the asset.")

    /// The "selectedMenuItemColor" asset catalog image resource.
    static let selectedMenuItem = DeveloperToolsSupport.ImageResource(name: "selectedMenuItemColor", bundle: resourceBundle)

    #warning("The \"selectedMenuItemColorColor\" image asset name resolves to the symbol \"selectedMenuItem\" which already exists. Try renaming the asset.")

    /// The "selectedMenuItemTextColor" asset catalog image resource.
    static let selectedMenuItemText = DeveloperToolsSupport.ImageResource(name: "selectedMenuItemTextColor", bundle: resourceBundle)

    #warning("The \"selectedMenuItemTextColorColor\" image asset name resolves to the symbol \"selectedMenuItemText\" which already exists. Try renaming the asset.")

    /// The "selectedTextBackgroundColor" asset catalog image resource.
    static let selectedTextBackground = DeveloperToolsSupport.ImageResource(name: "selectedTextBackgroundColor", bundle: resourceBundle)

    #warning("The \"selectedTextBackgroundColorColor\" image asset name resolves to the symbol \"selectedTextBackground\" which already exists. Try renaming the asset.")

    /// The "selectedTextColor" asset catalog image resource.
    static let selectedText = DeveloperToolsSupport.ImageResource(name: "selectedTextColor", bundle: resourceBundle)

    #warning("The \"selectedTextColorColor\" image asset name resolves to the symbol \"selectedText\" which already exists. Try renaming the asset.")

    /// The "separator" asset catalog image resource.
    static let separator = DeveloperToolsSupport.ImageResource(name: "separator", bundle: resourceBundle)

    #warning("The \"separatorColor\" image asset name resolves to the symbol \"separator\" which already exists. Try renaming the asset.")

    #warning("The \"separatorColorColor\" image asset name resolves to the symbol \"separator\" which already exists. Try renaming the asset.")

    /// The "shadowColor" asset catalog image resource.
    static let shadow = DeveloperToolsSupport.ImageResource(name: "shadowColor", bundle: resourceBundle)

    #warning("The \"shadowColorColor\" image asset name resolves to the symbol \"shadow\" which already exists. Try renaming the asset.")

    /// The "smallSystemFontSize" asset catalog image resource.
    static let smallSystemFontSize = DeveloperToolsSupport.ImageResource(name: "smallSystemFontSize", bundle: resourceBundle)

    /// The "statusNoneName" asset catalog image resource.
    static let statusNoneName = DeveloperToolsSupport.ImageResource(name: "statusNoneName", bundle: resourceBundle)

    /// The "statusPartiallyAvailableName" asset catalog image resource.
    static let statusPartiallyAvailableName = DeveloperToolsSupport.ImageResource(name: "statusPartiallyAvailableName", bundle: resourceBundle)

    /// The "stopProgressFreestandingTemplateName" asset catalog image resource.
    static let stopProgressFreestandingTemplateName = DeveloperToolsSupport.ImageResource(name: "stopProgressFreestandingTemplateName", bundle: resourceBundle)

    /// The "systemBackground" asset catalog image resource.
    static let systemBackground = DeveloperToolsSupport.ImageResource(name: "systemBackground", bundle: resourceBundle)

    /// The "systemBlue" asset catalog image resource.
    static let systemBlue = DeveloperToolsSupport.ImageResource(name: "systemBlue", bundle: resourceBundle)

    /// The "systemBrown" asset catalog image resource.
    static let systemBrown = DeveloperToolsSupport.ImageResource(name: "systemBrown", bundle: resourceBundle)

    /// The "systemColorsDidChangeNotification" asset catalog image resource.
    static let systemColorsDidChangeNotification = DeveloperToolsSupport.ImageResource(name: "systemColorsDidChangeNotification", bundle: resourceBundle)

    /// The "systemCyan" asset catalog image resource.
    static let systemCyan = DeveloperToolsSupport.ImageResource(name: "systemCyan", bundle: resourceBundle)

    /// The "systemFill" asset catalog image resource.
    static let systemFill = DeveloperToolsSupport.ImageResource(name: "systemFill", bundle: resourceBundle)

    /// The "systemFontSize" asset catalog image resource.
    static let systemFontSize = DeveloperToolsSupport.ImageResource(name: "systemFontSize", bundle: resourceBundle)

    /// The "systemGray" asset catalog image resource.
    static let systemGray = DeveloperToolsSupport.ImageResource(name: "systemGray", bundle: resourceBundle)

    /// The "systemGray2" asset catalog image resource.
    static let systemGray2 = DeveloperToolsSupport.ImageResource(name: "systemGray2", bundle: resourceBundle)

    /// The "systemGray3" asset catalog image resource.
    static let systemGray3 = DeveloperToolsSupport.ImageResource(name: "systemGray3", bundle: resourceBundle)

    /// The "systemGray4" asset catalog image resource.
    static let systemGray4 = DeveloperToolsSupport.ImageResource(name: "systemGray4", bundle: resourceBundle)

    /// The "systemGray5" asset catalog image resource.
    static let systemGray5 = DeveloperToolsSupport.ImageResource(name: "systemGray5", bundle: resourceBundle)

    /// The "systemGray6" asset catalog image resource.
    static let systemGray6 = DeveloperToolsSupport.ImageResource(name: "systemGray6", bundle: resourceBundle)

    /// The "systemGreen" asset catalog image resource.
    static let systemGreen = DeveloperToolsSupport.ImageResource(name: "systemGreen", bundle: resourceBundle)

    /// The "systemGroupedBackground" asset catalog image resource.
    static let systemGroupedBackground = DeveloperToolsSupport.ImageResource(name: "systemGroupedBackground", bundle: resourceBundle)

    /// The "systemIndigo" asset catalog image resource.
    static let systemIndigo = DeveloperToolsSupport.ImageResource(name: "systemIndigo", bundle: resourceBundle)

    /// The "systemMint" asset catalog image resource.
    static let systemMint = DeveloperToolsSupport.ImageResource(name: "systemMint", bundle: resourceBundle)

    /// The "systemOrange" asset catalog image resource.
    static let systemOrange = DeveloperToolsSupport.ImageResource(name: "systemOrange", bundle: resourceBundle)

    /// The "systemPink" asset catalog image resource.
    static let systemPink = DeveloperToolsSupport.ImageResource(name: "systemPink", bundle: resourceBundle)

    /// The "systemPurple" asset catalog image resource.
    static let systemPurple = DeveloperToolsSupport.ImageResource(name: "systemPurple", bundle: resourceBundle)

    /// The "systemRed" asset catalog image resource.
    static let systemRed = DeveloperToolsSupport.ImageResource(name: "systemRed", bundle: resourceBundle)

    /// The "systemTeal" asset catalog image resource.
    static let systemTeal = DeveloperToolsSupport.ImageResource(name: "systemTeal", bundle: resourceBundle)

    /// The "systemYellow" asset catalog image resource.
    static let systemYellow = DeveloperToolsSupport.ImageResource(name: "systemYellow", bundle: resourceBundle)

    /// The "teal" asset catalog image resource.
    static let teal = DeveloperToolsSupport.ImageResource(name: "teal", bundle: resourceBundle)

    /// The "tertiaryLabel" asset catalog image resource.
    static let tertiaryLabel = DeveloperToolsSupport.ImageResource(name: "tertiaryLabel", bundle: resourceBundle)

    #warning("The \"tertiaryLabelColor\" image asset name resolves to the symbol \"tertiaryLabel\" which already exists. Try renaming the asset.")

    #warning("The \"tertiaryLabelColorColor\" image asset name resolves to the symbol \"tertiaryLabel\" which already exists. Try renaming the asset.")

    /// The "tertiarySystemBackground" asset catalog image resource.
    static let tertiarySystemBackground = DeveloperToolsSupport.ImageResource(name: "tertiarySystemBackground", bundle: resourceBundle)

    /// The "tertiarySystemFill" asset catalog image resource.
    static let tertiarySystemFill = DeveloperToolsSupport.ImageResource(name: "tertiarySystemFill", bundle: resourceBundle)

    /// The "tertiarySystemGroupedBackground" asset catalog image resource.
    static let tertiarySystemGroupedBackground = DeveloperToolsSupport.ImageResource(name: "tertiarySystemGroupedBackground", bundle: resourceBundle)

    /// The "textBackgroundColor" asset catalog image resource.
    static let textBackground = DeveloperToolsSupport.ImageResource(name: "textBackgroundColor", bundle: resourceBundle)

    #warning("The \"textBackgroundColorColor\" image asset name resolves to the symbol \"textBackground\" which already exists. Try renaming the asset.")

    /// The "textColor" asset catalog image resource.
    static let text = DeveloperToolsSupport.ImageResource(name: "textColor", bundle: resourceBundle)

    #warning("The \"textColorColor\" image asset name resolves to the symbol \"text\" which already exists. Try renaming the asset.")

    /// The "tintColor" asset catalog image resource.
    static let tint = DeveloperToolsSupport.ImageResource(name: "tintColor", bundle: resourceBundle)

    #warning("The \"tintColorColor\" image asset name resolves to the symbol \"tint\" which already exists. Try renaming the asset.")

    /// The "touchBarAddDetailTemplateName" asset catalog image resource.
    static let touchBarAddDetailTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarAddDetailTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioInputMuteTemplateName" asset catalog image resource.
    static let touchBarAudioInputMuteTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarAudioInputMuteTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioInputTemplateName" asset catalog image resource.
    static let touchBarAudioInputTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarAudioInputTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputMuteTemplateName" asset catalog image resource.
    static let touchBarAudioOutputMuteTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarAudioOutputMuteTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputVolumeHighTemplateName" asset catalog image resource.
    static let touchBarAudioOutputVolumeHighTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarAudioOutputVolumeHighTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputVolumeLowTemplateName" asset catalog image resource.
    static let touchBarAudioOutputVolumeLowTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarAudioOutputVolumeLowTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputVolumeMediumTemplateName" asset catalog image resource.
    static let touchBarAudioOutputVolumeMediumTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarAudioOutputVolumeMediumTemplateName", bundle: resourceBundle)

    /// The "touchBarAudioOutputVolumeOffTemplateName" asset catalog image resource.
    static let touchBarAudioOutputVolumeOffTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarAudioOutputVolumeOffTemplateName", bundle: resourceBundle)

    /// The "touchBarBookmarksTemplateName" asset catalog image resource.
    static let touchBarBookmarksTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarBookmarksTemplateName", bundle: resourceBundle)

    /// The "touchBarColorPickerStrokeName" asset catalog image resource.
    static let touchBarColorPickerStrokeName = DeveloperToolsSupport.ImageResource(name: "touchBarColorPickerStrokeName", bundle: resourceBundle)

    /// The "touchBarCommunicationAudioTemplateName" asset catalog image resource.
    static let touchBarCommunicationAudioTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarCommunicationAudioTemplateName", bundle: resourceBundle)

    /// The "touchBarCommunicationVideoTemplateName" asset catalog image resource.
    static let touchBarCommunicationVideoTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarCommunicationVideoTemplateName", bundle: resourceBundle)

    /// The "touchBarEnterFullScreenTemplateName" asset catalog image resource.
    static let touchBarEnterFullScreenTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarEnterFullScreenTemplateName", bundle: resourceBundle)

    /// The "touchBarExitFullScreenTemplateName" asset catalog image resource.
    static let touchBarExitFullScreenTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarExitFullScreenTemplateName", bundle: resourceBundle)

    /// The "touchBarFastForwardTemplateName" asset catalog image resource.
    static let touchBarFastForwardTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarFastForwardTemplateName", bundle: resourceBundle)

    /// The "touchBarFolderCopyToTemplateName" asset catalog image resource.
    static let touchBarFolderCopyToTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarFolderCopyToTemplateName", bundle: resourceBundle)

    /// The "touchBarFolderMoveToTemplateName" asset catalog image resource.
    static let touchBarFolderMoveToTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarFolderMoveToTemplateName", bundle: resourceBundle)

    /// The "touchBarGoForwardTemplateName" asset catalog image resource.
    static let touchBarGoForwardTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarGoForwardTemplateName", bundle: resourceBundle)

    /// The "touchBarNewFolderTemplateName" asset catalog image resource.
    static let touchBarNewFolderTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarNewFolderTemplateName", bundle: resourceBundle)

    /// The "touchBarNewMessageTemplateName" asset catalog image resource.
    static let touchBarNewMessageTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarNewMessageTemplateName", bundle: resourceBundle)

    /// The "touchBarOpenInBrowserTemplateName" asset catalog image resource.
    static let touchBarOpenInBrowserTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarOpenInBrowserTemplateName", bundle: resourceBundle)

    /// The "touchBarPlayPauseTemplateName" asset catalog image resource.
    static let touchBarPlayPauseTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarPlayPauseTemplateName", bundle: resourceBundle)

    /// The "touchBarQuickLookTemplateName" asset catalog image resource.
    static let touchBarQuickLookTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarQuickLookTemplateName", bundle: resourceBundle)

    /// The "touchBarRecordStartTemplateName" asset catalog image resource.
    static let touchBarRecordStartTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarRecordStartTemplateName", bundle: resourceBundle)

    /// The "touchBarRecordStopTemplateName" asset catalog image resource.
    static let touchBarRecordStopTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarRecordStopTemplateName", bundle: resourceBundle)

    /// The "touchBarRotateLeftTemplateName" asset catalog image resource.
    static let touchBarRotateLeftTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarRotateLeftTemplateName", bundle: resourceBundle)

    /// The "touchBarRotateRightTemplateName" asset catalog image resource.
    static let touchBarRotateRightTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarRotateRightTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipAhead15SecondsTemplateName" asset catalog image resource.
    static let touchBarSkipAhead15SecondsTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarSkipAhead15SecondsTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipAhead30SecondsTemplateName" asset catalog image resource.
    static let touchBarSkipAhead30SecondsTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarSkipAhead30SecondsTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipAheadTemplateName" asset catalog image resource.
    static let touchBarSkipAheadTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarSkipAheadTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipBack15SecondsTemplateName" asset catalog image resource.
    static let touchBarSkipBack15SecondsTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarSkipBack15SecondsTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipBack30SecondsTemplateName" asset catalog image resource.
    static let touchBarSkipBack30SecondsTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarSkipBack30SecondsTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipToEndTemplateName" asset catalog image resource.
    static let touchBarSkipToEndTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarSkipToEndTemplateName", bundle: resourceBundle)

    /// The "touchBarSkipToStartTemplateName" asset catalog image resource.
    static let touchBarSkipToStartTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarSkipToStartTemplateName", bundle: resourceBundle)

    /// The "touchBarSlideshowTemplateName" asset catalog image resource.
    static let touchBarSlideshowTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarSlideshowTemplateName", bundle: resourceBundle)

    /// The "touchBarTextCenterAlignTemplateName" asset catalog image resource.
    static let touchBarTextCenterAlignTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarTextCenterAlignTemplateName", bundle: resourceBundle)

    /// The "touchBarTextItalicTemplateName" asset catalog image resource.
    static let touchBarTextItalicTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarTextItalicTemplateName", bundle: resourceBundle)

    /// The "touchBarTextJustifiedAlignTemplateName" asset catalog image resource.
    static let touchBarTextJustifiedAlignTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarTextJustifiedAlignTemplateName", bundle: resourceBundle)

    /// The "touchBarTextLeftAlignTemplateName" asset catalog image resource.
    static let touchBarTextLeftAlignTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarTextLeftAlignTemplateName", bundle: resourceBundle)

    /// The "touchBarTextRightAlignTemplateName" asset catalog image resource.
    static let touchBarTextRightAlignTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarTextRightAlignTemplateName", bundle: resourceBundle)

    /// The "touchBarTextStrikethroughTemplateName" asset catalog image resource.
    static let touchBarTextStrikethroughTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarTextStrikethroughTemplateName", bundle: resourceBundle)

    /// The "touchBarTextUnderlineTemplateName" asset catalog image resource.
    static let touchBarTextUnderlineTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarTextUnderlineTemplateName", bundle: resourceBundle)

    /// The "touchBarUserGroupTemplateName" asset catalog image resource.
    static let touchBarUserGroupTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarUserGroupTemplateName", bundle: resourceBundle)

    /// The "touchBarVolumeDownTemplateName" asset catalog image resource.
    static let touchBarVolumeDownTemplateName = DeveloperToolsSupport.ImageResource(name: "touchBarVolumeDownTemplateName", bundle: resourceBundle)

    /// The "transferRepresentation" asset catalog image resource.
    static let transferRepresentation = DeveloperToolsSupport.ImageResource(name: "transferRepresentation", bundle: resourceBundle)

    /// The "trashEmptyName" asset catalog image resource.
    static let trashEmptyName = DeveloperToolsSupport.ImageResource(name: "trashEmptyName", bundle: resourceBundle)

    /// The "trashFullName" asset catalog image resource.
    static let trashFullName = DeveloperToolsSupport.ImageResource(name: "trashFullName", bundle: resourceBundle)

    /// The "underPageBackgroundColor" asset catalog image resource.
    static let underPageBackground = DeveloperToolsSupport.ImageResource(name: "underPageBackgroundColor", bundle: resourceBundle)

    #warning("The \"underPageBackgroundColorColor\" image asset name resolves to the symbol \"underPageBackground\" which already exists. Try renaming the asset.")

    /// The "unemphasizedSelectedContentBackgroundColor" asset catalog image resource.
    static let unemphasizedSelectedContentBackground = DeveloperToolsSupport.ImageResource(name: "unemphasizedSelectedContentBackgroundColor", bundle: resourceBundle)

    #warning("The \"unemphasizedSelectedContentBackgroundColorColor\" image asset name resolves to the symbol \"unemphasizedSelectedContentBackground\" which already exists. Try renaming the asset.")

    /// The "unemphasizedSelectedTextBackgroundColor" asset catalog image resource.
    static let unemphasizedSelectedTextBackground = DeveloperToolsSupport.ImageResource(name: "unemphasizedSelectedTextBackgroundColor", bundle: resourceBundle)

    #warning("The \"unemphasizedSelectedTextBackgroundColorColor\" image asset name resolves to the symbol \"unemphasizedSelectedTextBackground\" which already exists. Try renaming the asset.")

    /// The "unemphasizedSelectedTextColor" asset catalog image resource.
    static let unemphasizedSelectedText = DeveloperToolsSupport.ImageResource(name: "unemphasizedSelectedTextColor", bundle: resourceBundle)

    #warning("The \"unemphasizedSelectedTextColorColor\" image asset name resolves to the symbol \"unemphasizedSelectedText\" which already exists. Try renaming the asset.")

    /// The "userGroupName" asset catalog image resource.
    static let userGroupName = DeveloperToolsSupport.ImageResource(name: "userGroupName", bundle: resourceBundle)

    /// The "userGuestName" asset catalog image resource.
    static let userGuestName = DeveloperToolsSupport.ImageResource(name: "userGuestName", bundle: resourceBundle)

    /// The "userName" asset catalog image resource.
    static let userName = DeveloperToolsSupport.ImageResource(name: "userName", bundle: resourceBundle)

    /// The "white" asset catalog image resource.
    static let white = DeveloperToolsSupport.ImageResource(name: "white", bundle: resourceBundle)

    /// The "windowBackgroundColor" asset catalog image resource.
    static let windowBackground = DeveloperToolsSupport.ImageResource(name: "windowBackgroundColor", bundle: resourceBundle)

    #warning("The \"windowBackgroundColorColor\" image asset name resolves to the symbol \"windowBackground\" which already exists. Try renaming the asset.")

    /// The "windowFrameColor" asset catalog image resource.
    static let windowFrame = DeveloperToolsSupport.ImageResource(name: "windowFrameColor", bundle: resourceBundle)

    #warning("The \"windowFrameColorColor\" image asset name resolves to the symbol \"windowFrame\" which already exists. Try renaming the asset.")

    /// The "windowFrameTextColor" asset catalog image resource.
    static let windowFrameText = DeveloperToolsSupport.ImageResource(name: "windowFrameTextColor", bundle: resourceBundle)

    #warning("The \"windowFrameTextColorColor\" image asset name resolves to the symbol \"windowFrameText\" which already exists. Try renaming the asset.")

    /// The "yellow" asset catalog image resource.
    static let yellow = DeveloperToolsSupport.ImageResource(name: "yellow", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// The "accentColor" asset catalog color.
    static var accent: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .accent)
#else
        .init()
#endif
    }

    /// The "actions" asset catalog color.
    static var actions: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .actions)
#else
        .init()
#endif
    }

    /// The "add" asset catalog color.
    static var add: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .add)
#else
        .init()
#endif
    }

    /// The "addTemplateName" asset catalog color.
    static var addTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .addTemplateName)
#else
        .init()
#endif
    }

    /// The "advancedName" asset catalog color.
    static var advancedName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .advancedName)
#else
        .init()
#endif
    }

    /// The "alternateSelectedControlColor" asset catalog color.
    static var alternateSelectedControl: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .alternateSelectedControl)
#else
        .init()
#endif
    }

    /// The "alternateSelectedControlTextColor" asset catalog color.
    static var alternateSelectedControlText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .alternateSelectedControlText)
#else
        .init()
#endif
    }

    #warning("The \"alternatingContentBackgroundColors\" color asset name resolves to a conflicting NSColor symbol \"alternatingContentBackgroundColors\". Try renaming the asset.")

    #warning("The \"black\" color asset name resolves to a conflicting NSColor symbol \"black\". Try renaming the asset.")

    #warning("The \"blue\" color asset name resolves to a conflicting NSColor symbol \"blue\". Try renaming the asset.")

    /// The "bonjourName" asset catalog color.
    static var bonjourName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .bonjourName)
#else
        .init()
#endif
    }

    #warning("The \"brown\" color asset name resolves to a conflicting NSColor symbol \"brown\". Try renaming the asset.")

    /// The "buttonFontSize" asset catalog color.
    static var buttonFontSize: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .buttonFontSize)
#else
        .init()
#endif
    }

    /// The "cautionName" asset catalog color.
    static var cautionName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .cautionName)
#else
        .init()
#endif
    }

    /// The "checkmark" asset catalog color.
    static var checkmark: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .checkmark)
#else
        .init()
#endif
    }

    #warning("The \"clear\" color asset name resolves to a conflicting NSColor symbol \"clear\". Try renaming the asset.")

    /// The "color" asset catalog color.
    static var color: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .color)
#else
        .init()
#endif
    }

    /// The "colorPanelName" asset catalog color.
    static var colorPanelName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .colorPanelName)
#else
        .init()
#endif
    }

    /// The "computerName" asset catalog color.
    static var computerName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .computerName)
#else
        .init()
#endif
    }

    /// The "controlAccentColor" asset catalog color.
    static var controlAccent: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlAccent)
#else
        .init()
#endif
    }

    #warning("The \"controlAlternatingRowBackgroundColors\" color asset name resolves to a conflicting NSColor symbol \"controlAlternatingRowBackgroundColors\". Try renaming the asset.")

    /// The "controlBackgroundColor" asset catalog color.
    static var controlBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlBackground)
#else
        .init()
#endif
    }

    /// The "controlColor" asset catalog color.
    static var control: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .control)
#else
        .init()
#endif
    }

    /// The "controlDarkShadowColor" asset catalog color.
    static var controlDarkShadow: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlDarkShadow)
#else
        .init()
#endif
    }

    /// The "controlHighlightColor" asset catalog color.
    static var controlHighlight: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlHighlight)
#else
        .init()
#endif
    }

    /// The "controlLightHighlightColor" asset catalog color.
    static var controlLightHighlight: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlLightHighlight)
#else
        .init()
#endif
    }

    /// The "controlShadowColor" asset catalog color.
    static var controlShadow: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlShadow)
#else
        .init()
#endif
    }

    /// The "controlTextColor" asset catalog color.
    static var controlText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlText)
#else
        .init()
#endif
    }

    #warning("The \"currentControlTint\" color asset name resolves to a conflicting NSColor symbol \"currentControlTint\". Try renaming the asset.")

    #warning("The \"cyan\" color asset name resolves to a conflicting NSColor symbol \"cyan\". Try renaming the asset.")

    #warning("The \"darkGray\" color asset name resolves to a conflicting NSColor symbol \"darkGray\". Try renaming the asset.")

    /// The "darkText" asset catalog color.
    static var darkText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .darkText)
#else
        .init()
#endif
    }

    /// The "disabledControlTextColor" asset catalog color.
    static var disabledControlText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .disabledControlText)
#else
        .init()
#endif
    }

    /// The "everyoneName" asset catalog color.
    static var everyoneName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .everyoneName)
#else
        .init()
#endif
    }

    /// The "fV" asset catalog color.
    static var fV: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .fV)
#else
        .init()
#endif
    }

    /// The "findHighlightColor" asset catalog color.
    static var findHighlight: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .findHighlight)
#else
        .init()
#endif
    }

    /// The "folderName" asset catalog color.
    static var folderName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .folderName)
#else
        .init()
#endif
    }

    /// The "folderSmartName" asset catalog color.
    static var folderSmartName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .folderSmartName)
#else
        .init()
#endif
    }

    /// The "followLinkFreestandingTemplateName" asset catalog color.
    static var followLinkFreestandingTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .followLinkFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "fontPanelName" asset catalog color.
    static var fontPanelName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .fontPanelName)
#else
        .init()
#endif
    }

    #warning("The \"gray\" color asset name resolves to a conflicting NSColor symbol \"gray\". Try renaming the asset.")

    #warning("The \"green\" color asset name resolves to a conflicting NSColor symbol \"green\". Try renaming the asset.")

    /// The "gridColor" asset catalog color.
    static var grid: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .grid)
#else
        .init()
#endif
    }

    /// The "groupTableViewBackground" asset catalog color.
    static var groupTableViewBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .groupTableViewBackground)
#else
        .init()
#endif
    }

    /// The "headerColor" asset catalog color.
    static var header: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .header)
#else
        .init()
#endif
    }

    /// The "headerTextColor" asset catalog color.
    static var headerText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .headerText)
#else
        .init()
#endif
    }

    /// The "highlightColor" asset catalog color.
    static var highlight: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .highlight)
#else
        .init()
#endif
    }

    #warning("The \"ignoresAlpha\" color asset name resolves to a conflicting NSColor symbol \"ignoresAlpha\". Try renaming the asset.")

    /// The "image" asset catalog color.
    static var image: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .image)
#else
        .init()
#endif
    }

    /// The "imageTypes" asset catalog color.
    static var imageTypes: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .imageTypes)
#else
        .init()
#endif
    }

    /// The "indigo" asset catalog color.
    static var indigo: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .indigo)
#else
        .init()
#endif
    }

    /// The "infoName" asset catalog color.
    static var infoName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .infoName)
#else
        .init()
#endif
    }

    /// The "invalidDataFreestandingTemplateName" asset catalog color.
    static var invalidDataFreestandingTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .invalidDataFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "keyboardFocusIndicatorColor" asset catalog color.
    static var keyboardFocusIndicator: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .keyboardFocusIndicator)
#else
        .init()
#endif
    }

    /// The "knobColor" asset catalog color.
    static var knob: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .knob)
#else
        .init()
#endif
    }

    /// The "label" asset catalog color.
    static var label: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .label)
#else
        .init()
#endif
    }

    /// The "labelFontSize" asset catalog color.
    static var labelFontSize: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .labelFontSize)
#else
        .init()
#endif
    }

    /// The "leftFacingTriangleTemplateName" asset catalog color.
    static var leftFacingTriangleTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .leftFacingTriangleTemplateName)
#else
        .init()
#endif
    }

    #warning("The \"lightGray\" color asset name resolves to a conflicting NSColor symbol \"lightGray\". Try renaming the asset.")

    /// The "lightText" asset catalog color.
    static var lightText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .lightText)
#else
        .init()
#endif
    }

    /// The "link" asset catalog color.
    static var link: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .link)
#else
        .init()
#endif
    }

    #warning("The \"magenta\" color asset name resolves to a conflicting NSColor symbol \"magenta\". Try renaming the asset.")

    /// The "mint" asset catalog color.
    static var mint: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .mint)
#else
        .init()
#endif
    }

    /// The "mobileMeName" asset catalog color.
    static var mobileMeName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .mobileMeName)
#else
        .init()
#endif
    }

    /// The "networkName" asset catalog color.
    static var networkName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .networkName)
#else
        .init()
#endif
    }

    /// The "opaqueSeparator" asset catalog color.
    static var opaqueSeparator: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .opaqueSeparator)
#else
        .init()
#endif
    }

    #warning("The \"orange\" color asset name resolves to a conflicting NSColor symbol \"orange\". Try renaming the asset.")

    /// The "p3" asset catalog color.
    static var p3: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .p3)
#else
        .init()
#endif
    }

    /// The "pink" asset catalog color.
    static var pink: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .pink)
#else
        .init()
#endif
    }

    /// The "placeholderText" asset catalog color.
    static var placeholderText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .placeholderText)
#else
        .init()
#endif
    }

    /// The "primary" asset catalog color.
    static var primary: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .primary)
#else
        .init()
#endif
    }

    #warning("The \"purple\" color asset name resolves to a conflicting NSColor symbol \"purple\". Try renaming the asset.")

    /// The "quaternaryLabel" asset catalog color.
    static var quaternaryLabel: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .quaternaryLabel)
#else
        .init()
#endif
    }

    /// The "quaternarySystemFill" asset catalog color.
    static var quaternarySystemFill: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .quaternarySystemFill)
#else
        .init()
#endif
    }

    #warning("The \"red\" color asset name resolves to a conflicting NSColor symbol \"red\". Try renaming the asset.")

    /// The "refreshFreestandingTemplateName" asset catalog color.
    static var refreshFreestandingTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .refreshFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "remove" asset catalog color.
    static var remove: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .remove)
#else
        .init()
#endif
    }

    /// The "revealFreestandingTemplateName" asset catalog color.
    static var revealFreestandingTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .revealFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "rightFacingTriangleTemplateName" asset catalog color.
    static var rightFacingTriangleTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .rightFacingTriangleTemplateName)
#else
        .init()
#endif
    }

    /// The "scrollBarColor" asset catalog color.
    static var scrollBar: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .scrollBar)
#else
        .init()
#endif
    }

    #warning("The \"scrubberTexturedBackground\" color asset name resolves to a conflicting NSColor symbol \"scrubberTexturedBackground\". Try renaming the asset.")

    /// The "secondary" asset catalog color.
    static var secondary: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondary)
#else
        .init()
#endif
    }

    /// The "secondaryLabel" asset catalog color.
    static var secondaryLabel: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondaryLabel)
#else
        .init()
#endif
    }

    /// The "secondarySelectedControlColor" asset catalog color.
    static var secondarySelectedControl: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondarySelectedControl)
#else
        .init()
#endif
    }

    /// The "secondarySystemBackground" asset catalog color.
    static var secondarySystemBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondarySystemBackground)
#else
        .init()
#endif
    }

    /// The "secondarySystemFill" asset catalog color.
    static var secondarySystemFill: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondarySystemFill)
#else
        .init()
#endif
    }

    /// The "secondarySystemGroupedBackground" asset catalog color.
    static var secondarySystemGroupedBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondarySystemGroupedBackground)
#else
        .init()
#endif
    }

    /// The "selectedContentBackgroundColor" asset catalog color.
    static var selectedContentBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedContentBackground)
#else
        .init()
#endif
    }

    /// The "selectedControlColor" asset catalog color.
    static var selectedControl: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedControl)
#else
        .init()
#endif
    }

    /// The "selectedControlTextColor" asset catalog color.
    static var selectedControlText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedControlText)
#else
        .init()
#endif
    }

    /// The "selectedKnobColor" asset catalog color.
    static var selectedKnob: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedKnob)
#else
        .init()
#endif
    }

    /// The "selectedMenuItemColor" asset catalog color.
    static var selectedMenuItem: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedMenuItem)
#else
        .init()
#endif
    }

    /// The "selectedMenuItemTextColor" asset catalog color.
    static var selectedMenuItemText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedMenuItemText)
#else
        .init()
#endif
    }

    /// The "selectedTextBackgroundColor" asset catalog color.
    static var selectedTextBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedTextBackground)
#else
        .init()
#endif
    }

    /// The "selectedTextColor" asset catalog color.
    static var selectedText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedText)
#else
        .init()
#endif
    }

    /// The "separator" asset catalog color.
    static var separator: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .separator)
#else
        .init()
#endif
    }

    /// The "shadowColor" asset catalog color.
    static var shadow: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .shadow)
#else
        .init()
#endif
    }

    /// The "smallSystemFontSize" asset catalog color.
    static var smallSystemFontSize: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .smallSystemFontSize)
#else
        .init()
#endif
    }

    /// The "statusNoneName" asset catalog color.
    static var statusNoneName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .statusNoneName)
#else
        .init()
#endif
    }

    /// The "statusPartiallyAvailableName" asset catalog color.
    static var statusPartiallyAvailableName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .statusPartiallyAvailableName)
#else
        .init()
#endif
    }

    /// The "stopProgressFreestandingTemplateName" asset catalog color.
    static var stopProgressFreestandingTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .stopProgressFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "systemBackground" asset catalog color.
    static var systemBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemBackground)
#else
        .init()
#endif
    }

    #warning("The \"systemBlue\" color asset name resolves to a conflicting NSColor symbol \"systemBlue\". Try renaming the asset.")

    #warning("The \"systemBrown\" color asset name resolves to a conflicting NSColor symbol \"systemBrown\". Try renaming the asset.")

    #warning("The \"systemColorsDidChangeNotification\" color asset name resolves to a conflicting NSColor symbol \"systemColorsDidChangeNotification\". Try renaming the asset.")

    #warning("The \"systemCyan\" color asset name resolves to a conflicting NSColor symbol \"systemCyan\". Try renaming the asset.")

    /// The "systemFill" asset catalog color.
    static var systemFill: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemFill)
#else
        .init()
#endif
    }

    /// The "systemFontSize" asset catalog color.
    static var systemFontSize: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemFontSize)
#else
        .init()
#endif
    }

    #warning("The \"systemGray\" color asset name resolves to a conflicting NSColor symbol \"systemGray\". Try renaming the asset.")

    /// The "systemGray2" asset catalog color.
    static var systemGray2: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray2)
#else
        .init()
#endif
    }

    /// The "systemGray3" asset catalog color.
    static var systemGray3: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray3)
#else
        .init()
#endif
    }

    /// The "systemGray4" asset catalog color.
    static var systemGray4: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray4)
#else
        .init()
#endif
    }

    /// The "systemGray5" asset catalog color.
    static var systemGray5: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray5)
#else
        .init()
#endif
    }

    /// The "systemGray6" asset catalog color.
    static var systemGray6: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray6)
#else
        .init()
#endif
    }

    #warning("The \"systemGreen\" color asset name resolves to a conflicting NSColor symbol \"systemGreen\". Try renaming the asset.")

    /// The "systemGroupedBackground" asset catalog color.
    static var systemGroupedBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGroupedBackground)
#else
        .init()
#endif
    }

    #warning("The \"systemIndigo\" color asset name resolves to a conflicting NSColor symbol \"systemIndigo\". Try renaming the asset.")

    #warning("The \"systemMint\" color asset name resolves to a conflicting NSColor symbol \"systemMint\". Try renaming the asset.")

    #warning("The \"systemOrange\" color asset name resolves to a conflicting NSColor symbol \"systemOrange\". Try renaming the asset.")

    #warning("The \"systemPink\" color asset name resolves to a conflicting NSColor symbol \"systemPink\". Try renaming the asset.")

    #warning("The \"systemPurple\" color asset name resolves to a conflicting NSColor symbol \"systemPurple\". Try renaming the asset.")

    #warning("The \"systemRed\" color asset name resolves to a conflicting NSColor symbol \"systemRed\". Try renaming the asset.")

    #warning("The \"systemTeal\" color asset name resolves to a conflicting NSColor symbol \"systemTeal\". Try renaming the asset.")

    #warning("The \"systemYellow\" color asset name resolves to a conflicting NSColor symbol \"systemYellow\". Try renaming the asset.")

    /// The "teal" asset catalog color.
    static var teal: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .teal)
#else
        .init()
#endif
    }

    /// The "tertiaryLabel" asset catalog color.
    static var tertiaryLabel: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tertiaryLabel)
#else
        .init()
#endif
    }

    /// The "tertiarySystemBackground" asset catalog color.
    static var tertiarySystemBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tertiarySystemBackground)
#else
        .init()
#endif
    }

    /// The "tertiarySystemFill" asset catalog color.
    static var tertiarySystemFill: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tertiarySystemFill)
#else
        .init()
#endif
    }

    /// The "tertiarySystemGroupedBackground" asset catalog color.
    static var tertiarySystemGroupedBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tertiarySystemGroupedBackground)
#else
        .init()
#endif
    }

    /// The "textBackgroundColor" asset catalog color.
    static var textBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .textBackground)
#else
        .init()
#endif
    }

    /// The "textColor" asset catalog color.
    static var text: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .text)
#else
        .init()
#endif
    }

    /// The "tintColor" asset catalog color.
    static var tint: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tint)
#else
        .init()
#endif
    }

    /// The "touchBarAddDetailTemplateName" asset catalog color.
    static var touchBarAddDetailTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarAddDetailTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioInputMuteTemplateName" asset catalog color.
    static var touchBarAudioInputMuteTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarAudioInputMuteTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioInputTemplateName" asset catalog color.
    static var touchBarAudioInputTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarAudioInputTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputMuteTemplateName" asset catalog color.
    static var touchBarAudioOutputMuteTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarAudioOutputMuteTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeHighTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeHighTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarAudioOutputVolumeHighTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeLowTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeLowTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarAudioOutputVolumeLowTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeMediumTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeMediumTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarAudioOutputVolumeMediumTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeOffTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeOffTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarAudioOutputVolumeOffTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarBookmarksTemplateName" asset catalog color.
    static var touchBarBookmarksTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarBookmarksTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarColorPickerStrokeName" asset catalog color.
    static var touchBarColorPickerStrokeName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarColorPickerStrokeName)
#else
        .init()
#endif
    }

    /// The "touchBarCommunicationAudioTemplateName" asset catalog color.
    static var touchBarCommunicationAudioTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarCommunicationAudioTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarCommunicationVideoTemplateName" asset catalog color.
    static var touchBarCommunicationVideoTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarCommunicationVideoTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarEnterFullScreenTemplateName" asset catalog color.
    static var touchBarEnterFullScreenTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarEnterFullScreenTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarExitFullScreenTemplateName" asset catalog color.
    static var touchBarExitFullScreenTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarExitFullScreenTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFastForwardTemplateName" asset catalog color.
    static var touchBarFastForwardTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarFastForwardTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFolderCopyToTemplateName" asset catalog color.
    static var touchBarFolderCopyToTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarFolderCopyToTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFolderMoveToTemplateName" asset catalog color.
    static var touchBarFolderMoveToTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarFolderMoveToTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarGoForwardTemplateName" asset catalog color.
    static var touchBarGoForwardTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarGoForwardTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarNewFolderTemplateName" asset catalog color.
    static var touchBarNewFolderTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarNewFolderTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarNewMessageTemplateName" asset catalog color.
    static var touchBarNewMessageTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarNewMessageTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarOpenInBrowserTemplateName" asset catalog color.
    static var touchBarOpenInBrowserTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarOpenInBrowserTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarPlayPauseTemplateName" asset catalog color.
    static var touchBarPlayPauseTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarPlayPauseTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarQuickLookTemplateName" asset catalog color.
    static var touchBarQuickLookTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarQuickLookTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRecordStartTemplateName" asset catalog color.
    static var touchBarRecordStartTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarRecordStartTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRecordStopTemplateName" asset catalog color.
    static var touchBarRecordStopTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarRecordStopTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRotateLeftTemplateName" asset catalog color.
    static var touchBarRotateLeftTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarRotateLeftTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRotateRightTemplateName" asset catalog color.
    static var touchBarRotateRightTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarRotateRightTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAhead15SecondsTemplateName" asset catalog color.
    static var touchBarSkipAhead15SecondsTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarSkipAhead15SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAhead30SecondsTemplateName" asset catalog color.
    static var touchBarSkipAhead30SecondsTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarSkipAhead30SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAheadTemplateName" asset catalog color.
    static var touchBarSkipAheadTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarSkipAheadTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipBack15SecondsTemplateName" asset catalog color.
    static var touchBarSkipBack15SecondsTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarSkipBack15SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipBack30SecondsTemplateName" asset catalog color.
    static var touchBarSkipBack30SecondsTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarSkipBack30SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipToEndTemplateName" asset catalog color.
    static var touchBarSkipToEndTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarSkipToEndTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipToStartTemplateName" asset catalog color.
    static var touchBarSkipToStartTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarSkipToStartTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSlideshowTemplateName" asset catalog color.
    static var touchBarSlideshowTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarSlideshowTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextCenterAlignTemplateName" asset catalog color.
    static var touchBarTextCenterAlignTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarTextCenterAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextItalicTemplateName" asset catalog color.
    static var touchBarTextItalicTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarTextItalicTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextJustifiedAlignTemplateName" asset catalog color.
    static var touchBarTextJustifiedAlignTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarTextJustifiedAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextLeftAlignTemplateName" asset catalog color.
    static var touchBarTextLeftAlignTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarTextLeftAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextRightAlignTemplateName" asset catalog color.
    static var touchBarTextRightAlignTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarTextRightAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextStrikethroughTemplateName" asset catalog color.
    static var touchBarTextStrikethroughTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarTextStrikethroughTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextUnderlineTemplateName" asset catalog color.
    static var touchBarTextUnderlineTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarTextUnderlineTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarUserGroupTemplateName" asset catalog color.
    static var touchBarUserGroupTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarUserGroupTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarVolumeDownTemplateName" asset catalog color.
    static var touchBarVolumeDownTemplateName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .touchBarVolumeDownTemplateName)
#else
        .init()
#endif
    }

    /// The "transferRepresentation" asset catalog color.
    static var transferRepresentation: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .transferRepresentation)
#else
        .init()
#endif
    }

    /// The "trashEmptyName" asset catalog color.
    static var trashEmptyName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .trashEmptyName)
#else
        .init()
#endif
    }

    /// The "trashFullName" asset catalog color.
    static var trashFullName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .trashFullName)
#else
        .init()
#endif
    }

    /// The "underPageBackgroundColor" asset catalog color.
    static var underPageBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .underPageBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedContentBackgroundColor" asset catalog color.
    static var unemphasizedSelectedContentBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .unemphasizedSelectedContentBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedTextBackgroundColor" asset catalog color.
    static var unemphasizedSelectedTextBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .unemphasizedSelectedTextBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedTextColor" asset catalog color.
    static var unemphasizedSelectedText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .unemphasizedSelectedText)
#else
        .init()
#endif
    }

    /// The "userGroupName" asset catalog color.
    static var userGroupName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .userGroupName)
#else
        .init()
#endif
    }

    /// The "userGuestName" asset catalog color.
    static var userGuestName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .userGuestName)
#else
        .init()
#endif
    }

    /// The "userName" asset catalog color.
    static var userName: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .userName)
#else
        .init()
#endif
    }

    #warning("The \"white\" color asset name resolves to a conflicting NSColor symbol \"white\". Try renaming the asset.")

    /// The "windowBackgroundColor" asset catalog color.
    static var windowBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .windowBackground)
#else
        .init()
#endif
    }

    /// The "windowFrameColor" asset catalog color.
    static var windowFrame: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .windowFrame)
#else
        .init()
#endif
    }

    /// The "windowFrameTextColor" asset catalog color.
    static var windowFrameText: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .windowFrameText)
#else
        .init()
#endif
    }

    #warning("The \"yellow\" color asset name resolves to a conflicting NSColor symbol \"yellow\". Try renaming the asset.")

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    /// The "accentColor" asset catalog color.
    static var accent: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .accent)
#else
        .init()
#endif
    }

    /// The "actions" asset catalog color.
    static var actions: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .actions)
#else
        .init()
#endif
    }

    /// The "add" asset catalog color.
    static var add: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .add)
#else
        .init()
#endif
    }

    /// The "addTemplateName" asset catalog color.
    static var addTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .addTemplateName)
#else
        .init()
#endif
    }

    /// The "advancedName" asset catalog color.
    static var advancedName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .advancedName)
#else
        .init()
#endif
    }

    /// The "alternateSelectedControlColor" asset catalog color.
    static var alternateSelectedControl: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .alternateSelectedControl)
#else
        .init()
#endif
    }

    /// The "alternateSelectedControlTextColor" asset catalog color.
    static var alternateSelectedControlText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .alternateSelectedControlText)
#else
        .init()
#endif
    }

    /// The "alternatingContentBackgroundColors" asset catalog color.
    static var alternatingContentBackgroundColors: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .alternatingContentBackgroundColors)
#else
        .init()
#endif
    }

    #warning("The \"black\" color asset name resolves to a conflicting UIColor symbol \"black\". Try renaming the asset.")

    #warning("The \"blue\" color asset name resolves to a conflicting UIColor symbol \"blue\". Try renaming the asset.")

    /// The "bonjourName" asset catalog color.
    static var bonjourName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .bonjourName)
#else
        .init()
#endif
    }

    #warning("The \"brown\" color asset name resolves to a conflicting UIColor symbol \"brown\". Try renaming the asset.")

    #warning("The \"buttonFontSize\" color asset name resolves to a conflicting UIColor symbol \"buttonFontSize\". Try renaming the asset.")

    /// The "cautionName" asset catalog color.
    static var cautionName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .cautionName)
#else
        .init()
#endif
    }

    /// The "checkmark" asset catalog color.
    static var checkmark: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .checkmark)
#else
        .init()
#endif
    }

    #warning("The \"clear\" color asset name resolves to a conflicting UIColor symbol \"clear\". Try renaming the asset.")

    /// The "color" asset catalog color.
    static var color: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .color)
#else
        .init()
#endif
    }

    /// The "colorPanelName" asset catalog color.
    static var colorPanelName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .colorPanelName)
#else
        .init()
#endif
    }

    /// The "computerName" asset catalog color.
    static var computerName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .computerName)
#else
        .init()
#endif
    }

    /// The "controlAccentColor" asset catalog color.
    static var controlAccent: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .controlAccent)
#else
        .init()
#endif
    }

    /// The "controlAlternatingRowBackgroundColors" asset catalog color.
    static var controlAlternatingRowBackgroundColors: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .controlAlternatingRowBackgroundColors)
#else
        .init()
#endif
    }

    /// The "controlBackgroundColor" asset catalog color.
    static var controlBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .controlBackground)
#else
        .init()
#endif
    }

    /// The "controlColor" asset catalog color.
    static var control: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .control)
#else
        .init()
#endif
    }

    /// The "controlDarkShadowColor" asset catalog color.
    static var controlDarkShadow: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .controlDarkShadow)
#else
        .init()
#endif
    }

    /// The "controlHighlightColor" asset catalog color.
    static var controlHighlight: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .controlHighlight)
#else
        .init()
#endif
    }

    /// The "controlLightHighlightColor" asset catalog color.
    static var controlLightHighlight: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .controlLightHighlight)
#else
        .init()
#endif
    }

    /// The "controlShadowColor" asset catalog color.
    static var controlShadow: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .controlShadow)
#else
        .init()
#endif
    }

    /// The "controlTextColor" asset catalog color.
    static var controlText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .controlText)
#else
        .init()
#endif
    }

    /// The "currentControlTint" asset catalog color.
    static var currentControlTint: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .currentControlTint)
#else
        .init()
#endif
    }

    #warning("The \"cyan\" color asset name resolves to a conflicting UIColor symbol \"cyan\". Try renaming the asset.")

    #warning("The \"darkGray\" color asset name resolves to a conflicting UIColor symbol \"darkGray\". Try renaming the asset.")

    #warning("The \"darkText\" color asset name resolves to a conflicting UIColor symbol \"darkText\". Try renaming the asset.")

    /// The "disabledControlTextColor" asset catalog color.
    static var disabledControlText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .disabledControlText)
#else
        .init()
#endif
    }

    /// The "everyoneName" asset catalog color.
    static var everyoneName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .everyoneName)
#else
        .init()
#endif
    }

    /// The "fV" asset catalog color.
    static var fV: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .fV)
#else
        .init()
#endif
    }

    /// The "findHighlightColor" asset catalog color.
    static var findHighlight: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .findHighlight)
#else
        .init()
#endif
    }

    /// The "folderName" asset catalog color.
    static var folderName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .folderName)
#else
        .init()
#endif
    }

    /// The "folderSmartName" asset catalog color.
    static var folderSmartName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .folderSmartName)
#else
        .init()
#endif
    }

    /// The "followLinkFreestandingTemplateName" asset catalog color.
    static var followLinkFreestandingTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .followLinkFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "fontPanelName" asset catalog color.
    static var fontPanelName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .fontPanelName)
#else
        .init()
#endif
    }

    #warning("The \"gray\" color asset name resolves to a conflicting UIColor symbol \"gray\". Try renaming the asset.")

    #warning("The \"green\" color asset name resolves to a conflicting UIColor symbol \"green\". Try renaming the asset.")

    /// The "gridColor" asset catalog color.
    static var grid: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .grid)
#else
        .init()
#endif
    }

    #warning("The \"groupTableViewBackground\" color asset name resolves to a conflicting UIColor symbol \"groupTableViewBackground\". Try renaming the asset.")

    /// The "headerColor" asset catalog color.
    static var header: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .header)
#else
        .init()
#endif
    }

    /// The "headerTextColor" asset catalog color.
    static var headerText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .headerText)
#else
        .init()
#endif
    }

    /// The "highlightColor" asset catalog color.
    static var highlight: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .highlight)
#else
        .init()
#endif
    }

    /// The "ignoresAlpha" asset catalog color.
    static var ignoresAlpha: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .ignoresAlpha)
#else
        .init()
#endif
    }

    /// The "image" asset catalog color.
    static var image: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .image)
#else
        .init()
#endif
    }

    /// The "imageTypes" asset catalog color.
    static var imageTypes: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .imageTypes)
#else
        .init()
#endif
    }

    /// The "indigo" asset catalog color.
    static var indigo: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .indigo)
#else
        .init()
#endif
    }

    /// The "infoName" asset catalog color.
    static var infoName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .infoName)
#else
        .init()
#endif
    }

    /// The "invalidDataFreestandingTemplateName" asset catalog color.
    static var invalidDataFreestandingTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .invalidDataFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "keyboardFocusIndicatorColor" asset catalog color.
    static var keyboardFocusIndicator: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .keyboardFocusIndicator)
#else
        .init()
#endif
    }

    /// The "knobColor" asset catalog color.
    static var knob: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .knob)
#else
        .init()
#endif
    }

    #warning("The \"label\" color asset name resolves to a conflicting UIColor symbol \"label\". Try renaming the asset.")

    #warning("The \"labelFontSize\" color asset name resolves to a conflicting UIColor symbol \"labelFontSize\". Try renaming the asset.")

    /// The "leftFacingTriangleTemplateName" asset catalog color.
    static var leftFacingTriangleTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .leftFacingTriangleTemplateName)
#else
        .init()
#endif
    }

    #warning("The \"lightGray\" color asset name resolves to a conflicting UIColor symbol \"lightGray\". Try renaming the asset.")

    #warning("The \"lightText\" color asset name resolves to a conflicting UIColor symbol \"lightText\". Try renaming the asset.")

    #warning("The \"link\" color asset name resolves to a conflicting UIColor symbol \"link\". Try renaming the asset.")

    #warning("The \"magenta\" color asset name resolves to a conflicting UIColor symbol \"magenta\". Try renaming the asset.")

    /// The "mint" asset catalog color.
    static var mint: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .mint)
#else
        .init()
#endif
    }

    /// The "mobileMeName" asset catalog color.
    static var mobileMeName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .mobileMeName)
#else
        .init()
#endif
    }

    /// The "networkName" asset catalog color.
    static var networkName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .networkName)
#else
        .init()
#endif
    }

    #warning("The \"opaqueSeparator\" color asset name resolves to a conflicting UIColor symbol \"opaqueSeparator\". Try renaming the asset.")

    #warning("The \"orange\" color asset name resolves to a conflicting UIColor symbol \"orange\". Try renaming the asset.")

    /// The "p3" asset catalog color.
    static var p3: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .p3)
#else
        .init()
#endif
    }

    /// The "pink" asset catalog color.
    static var pink: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .pink)
#else
        .init()
#endif
    }

    #warning("The \"placeholderText\" color asset name resolves to a conflicting UIColor symbol \"placeholderText\". Try renaming the asset.")

    /// The "primary" asset catalog color.
    static var primary: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .primary)
#else
        .init()
#endif
    }

    #warning("The \"purple\" color asset name resolves to a conflicting UIColor symbol \"purple\". Try renaming the asset.")

    #warning("The \"quaternaryLabel\" color asset name resolves to a conflicting UIColor symbol \"quaternaryLabel\". Try renaming the asset.")

    #warning("The \"quaternarySystemFill\" color asset name resolves to a conflicting UIColor symbol \"quaternarySystemFill\". Try renaming the asset.")

    #warning("The \"red\" color asset name resolves to a conflicting UIColor symbol \"red\". Try renaming the asset.")

    /// The "refreshFreestandingTemplateName" asset catalog color.
    static var refreshFreestandingTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .refreshFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "remove" asset catalog color.
    static var remove: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .remove)
#else
        .init()
#endif
    }

    /// The "revealFreestandingTemplateName" asset catalog color.
    static var revealFreestandingTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .revealFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "rightFacingTriangleTemplateName" asset catalog color.
    static var rightFacingTriangleTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .rightFacingTriangleTemplateName)
#else
        .init()
#endif
    }

    /// The "scrollBarColor" asset catalog color.
    static var scrollBar: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .scrollBar)
#else
        .init()
#endif
    }

    /// The "scrubberTexturedBackground" asset catalog color.
    static var scrubberTexturedBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .scrubberTexturedBackground)
#else
        .init()
#endif
    }

    /// The "secondary" asset catalog color.
    static var secondary: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .secondary)
#else
        .init()
#endif
    }

    #warning("The \"secondaryLabel\" color asset name resolves to a conflicting UIColor symbol \"secondaryLabel\". Try renaming the asset.")

    /// The "secondarySelectedControlColor" asset catalog color.
    static var secondarySelectedControl: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .secondarySelectedControl)
#else
        .init()
#endif
    }

    #warning("The \"secondarySystemBackground\" color asset name resolves to a conflicting UIColor symbol \"secondarySystemBackground\". Try renaming the asset.")

    #warning("The \"secondarySystemFill\" color asset name resolves to a conflicting UIColor symbol \"secondarySystemFill\". Try renaming the asset.")

    #warning("The \"secondarySystemGroupedBackground\" color asset name resolves to a conflicting UIColor symbol \"secondarySystemGroupedBackground\". Try renaming the asset.")

    /// The "selectedContentBackgroundColor" asset catalog color.
    static var selectedContentBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .selectedContentBackground)
#else
        .init()
#endif
    }

    /// The "selectedControlColor" asset catalog color.
    static var selectedControl: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .selectedControl)
#else
        .init()
#endif
    }

    /// The "selectedControlTextColor" asset catalog color.
    static var selectedControlText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .selectedControlText)
#else
        .init()
#endif
    }

    /// The "selectedKnobColor" asset catalog color.
    static var selectedKnob: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .selectedKnob)
#else
        .init()
#endif
    }

    /// The "selectedMenuItemColor" asset catalog color.
    static var selectedMenuItem: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .selectedMenuItem)
#else
        .init()
#endif
    }

    /// The "selectedMenuItemTextColor" asset catalog color.
    static var selectedMenuItemText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .selectedMenuItemText)
#else
        .init()
#endif
    }

    /// The "selectedTextBackgroundColor" asset catalog color.
    static var selectedTextBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .selectedTextBackground)
#else
        .init()
#endif
    }

    /// The "selectedTextColor" asset catalog color.
    static var selectedText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .selectedText)
#else
        .init()
#endif
    }

    #warning("The \"separator\" color asset name resolves to a conflicting UIColor symbol \"separator\". Try renaming the asset.")

    /// The "shadowColor" asset catalog color.
    static var shadow: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .shadow)
#else
        .init()
#endif
    }

    #warning("The \"smallSystemFontSize\" color asset name resolves to a conflicting UIColor symbol \"smallSystemFontSize\". Try renaming the asset.")

    /// The "statusNoneName" asset catalog color.
    static var statusNoneName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .statusNoneName)
#else
        .init()
#endif
    }

    /// The "statusPartiallyAvailableName" asset catalog color.
    static var statusPartiallyAvailableName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .statusPartiallyAvailableName)
#else
        .init()
#endif
    }

    /// The "stopProgressFreestandingTemplateName" asset catalog color.
    static var stopProgressFreestandingTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .stopProgressFreestandingTemplateName)
#else
        .init()
#endif
    }

    #warning("The \"systemBackground\" color asset name resolves to a conflicting UIColor symbol \"systemBackground\". Try renaming the asset.")

    #warning("The \"systemBlue\" color asset name resolves to a conflicting UIColor symbol \"systemBlue\". Try renaming the asset.")

    #warning("The \"systemBrown\" color asset name resolves to a conflicting UIColor symbol \"systemBrown\". Try renaming the asset.")

    /// The "systemColorsDidChangeNotification" asset catalog color.
    static var systemColorsDidChangeNotification: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .systemColorsDidChangeNotification)
#else
        .init()
#endif
    }

    #warning("The \"systemCyan\" color asset name resolves to a conflicting UIColor symbol \"systemCyan\". Try renaming the asset.")

    #warning("The \"systemFill\" color asset name resolves to a conflicting UIColor symbol \"systemFill\". Try renaming the asset.")

    #warning("The \"systemFontSize\" color asset name resolves to a conflicting UIColor symbol \"systemFontSize\". Try renaming the asset.")

    #warning("The \"systemGray\" color asset name resolves to a conflicting UIColor symbol \"systemGray\". Try renaming the asset.")

    #warning("The \"systemGray2\" color asset name resolves to a conflicting UIColor symbol \"systemGray2\". Try renaming the asset.")

    #warning("The \"systemGray3\" color asset name resolves to a conflicting UIColor symbol \"systemGray3\". Try renaming the asset.")

    #warning("The \"systemGray4\" color asset name resolves to a conflicting UIColor symbol \"systemGray4\". Try renaming the asset.")

    #warning("The \"systemGray5\" color asset name resolves to a conflicting UIColor symbol \"systemGray5\". Try renaming the asset.")

    #warning("The \"systemGray6\" color asset name resolves to a conflicting UIColor symbol \"systemGray6\". Try renaming the asset.")

    #warning("The \"systemGreen\" color asset name resolves to a conflicting UIColor symbol \"systemGreen\". Try renaming the asset.")

    #warning("The \"systemGroupedBackground\" color asset name resolves to a conflicting UIColor symbol \"systemGroupedBackground\". Try renaming the asset.")

    #warning("The \"systemIndigo\" color asset name resolves to a conflicting UIColor symbol \"systemIndigo\". Try renaming the asset.")

    #warning("The \"systemMint\" color asset name resolves to a conflicting UIColor symbol \"systemMint\". Try renaming the asset.")

    #warning("The \"systemOrange\" color asset name resolves to a conflicting UIColor symbol \"systemOrange\". Try renaming the asset.")

    #warning("The \"systemPink\" color asset name resolves to a conflicting UIColor symbol \"systemPink\". Try renaming the asset.")

    #warning("The \"systemPurple\" color asset name resolves to a conflicting UIColor symbol \"systemPurple\". Try renaming the asset.")

    #warning("The \"systemRed\" color asset name resolves to a conflicting UIColor symbol \"systemRed\". Try renaming the asset.")

    #warning("The \"systemTeal\" color asset name resolves to a conflicting UIColor symbol \"systemTeal\". Try renaming the asset.")

    #warning("The \"systemYellow\" color asset name resolves to a conflicting UIColor symbol \"systemYellow\". Try renaming the asset.")

    /// The "teal" asset catalog color.
    static var teal: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .teal)
#else
        .init()
#endif
    }

    #warning("The \"tertiaryLabel\" color asset name resolves to a conflicting UIColor symbol \"tertiaryLabel\". Try renaming the asset.")

    #warning("The \"tertiarySystemBackground\" color asset name resolves to a conflicting UIColor symbol \"tertiarySystemBackground\". Try renaming the asset.")

    #warning("The \"tertiarySystemFill\" color asset name resolves to a conflicting UIColor symbol \"tertiarySystemFill\". Try renaming the asset.")

    #warning("The \"tertiarySystemGroupedBackground\" color asset name resolves to a conflicting UIColor symbol \"tertiarySystemGroupedBackground\". Try renaming the asset.")

    /// The "textBackgroundColor" asset catalog color.
    static var textBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .textBackground)
#else
        .init()
#endif
    }

    /// The "textColor" asset catalog color.
    static var text: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .text)
#else
        .init()
#endif
    }

    /// The "tintColor" asset catalog color.
    static var tint: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .tint)
#else
        .init()
#endif
    }

    /// The "touchBarAddDetailTemplateName" asset catalog color.
    static var touchBarAddDetailTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarAddDetailTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioInputMuteTemplateName" asset catalog color.
    static var touchBarAudioInputMuteTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarAudioInputMuteTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioInputTemplateName" asset catalog color.
    static var touchBarAudioInputTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarAudioInputTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputMuteTemplateName" asset catalog color.
    static var touchBarAudioOutputMuteTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputMuteTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeHighTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeHighTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputVolumeHighTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeLowTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeLowTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputVolumeLowTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeMediumTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeMediumTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputVolumeMediumTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeOffTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeOffTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputVolumeOffTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarBookmarksTemplateName" asset catalog color.
    static var touchBarBookmarksTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarBookmarksTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarColorPickerStrokeName" asset catalog color.
    static var touchBarColorPickerStrokeName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarColorPickerStrokeName)
#else
        .init()
#endif
    }

    /// The "touchBarCommunicationAudioTemplateName" asset catalog color.
    static var touchBarCommunicationAudioTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarCommunicationAudioTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarCommunicationVideoTemplateName" asset catalog color.
    static var touchBarCommunicationVideoTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarCommunicationVideoTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarEnterFullScreenTemplateName" asset catalog color.
    static var touchBarEnterFullScreenTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarEnterFullScreenTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarExitFullScreenTemplateName" asset catalog color.
    static var touchBarExitFullScreenTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarExitFullScreenTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFastForwardTemplateName" asset catalog color.
    static var touchBarFastForwardTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarFastForwardTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFolderCopyToTemplateName" asset catalog color.
    static var touchBarFolderCopyToTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarFolderCopyToTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFolderMoveToTemplateName" asset catalog color.
    static var touchBarFolderMoveToTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarFolderMoveToTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarGoForwardTemplateName" asset catalog color.
    static var touchBarGoForwardTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarGoForwardTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarNewFolderTemplateName" asset catalog color.
    static var touchBarNewFolderTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarNewFolderTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarNewMessageTemplateName" asset catalog color.
    static var touchBarNewMessageTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarNewMessageTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarOpenInBrowserTemplateName" asset catalog color.
    static var touchBarOpenInBrowserTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarOpenInBrowserTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarPlayPauseTemplateName" asset catalog color.
    static var touchBarPlayPauseTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarPlayPauseTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarQuickLookTemplateName" asset catalog color.
    static var touchBarQuickLookTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarQuickLookTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRecordStartTemplateName" asset catalog color.
    static var touchBarRecordStartTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarRecordStartTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRecordStopTemplateName" asset catalog color.
    static var touchBarRecordStopTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarRecordStopTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRotateLeftTemplateName" asset catalog color.
    static var touchBarRotateLeftTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarRotateLeftTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRotateRightTemplateName" asset catalog color.
    static var touchBarRotateRightTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarRotateRightTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAhead15SecondsTemplateName" asset catalog color.
    static var touchBarSkipAhead15SecondsTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarSkipAhead15SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAhead30SecondsTemplateName" asset catalog color.
    static var touchBarSkipAhead30SecondsTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarSkipAhead30SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAheadTemplateName" asset catalog color.
    static var touchBarSkipAheadTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarSkipAheadTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipBack15SecondsTemplateName" asset catalog color.
    static var touchBarSkipBack15SecondsTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarSkipBack15SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipBack30SecondsTemplateName" asset catalog color.
    static var touchBarSkipBack30SecondsTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarSkipBack30SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipToEndTemplateName" asset catalog color.
    static var touchBarSkipToEndTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarSkipToEndTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipToStartTemplateName" asset catalog color.
    static var touchBarSkipToStartTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarSkipToStartTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSlideshowTemplateName" asset catalog color.
    static var touchBarSlideshowTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarSlideshowTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextCenterAlignTemplateName" asset catalog color.
    static var touchBarTextCenterAlignTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarTextCenterAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextItalicTemplateName" asset catalog color.
    static var touchBarTextItalicTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarTextItalicTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextJustifiedAlignTemplateName" asset catalog color.
    static var touchBarTextJustifiedAlignTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarTextJustifiedAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextLeftAlignTemplateName" asset catalog color.
    static var touchBarTextLeftAlignTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarTextLeftAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextRightAlignTemplateName" asset catalog color.
    static var touchBarTextRightAlignTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarTextRightAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextStrikethroughTemplateName" asset catalog color.
    static var touchBarTextStrikethroughTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarTextStrikethroughTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextUnderlineTemplateName" asset catalog color.
    static var touchBarTextUnderlineTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarTextUnderlineTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarUserGroupTemplateName" asset catalog color.
    static var touchBarUserGroupTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarUserGroupTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarVolumeDownTemplateName" asset catalog color.
    static var touchBarVolumeDownTemplateName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .touchBarVolumeDownTemplateName)
#else
        .init()
#endif
    }

    /// The "transferRepresentation" asset catalog color.
    static var transferRepresentation: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .transferRepresentation)
#else
        .init()
#endif
    }

    /// The "trashEmptyName" asset catalog color.
    static var trashEmptyName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .trashEmptyName)
#else
        .init()
#endif
    }

    /// The "trashFullName" asset catalog color.
    static var trashFullName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .trashFullName)
#else
        .init()
#endif
    }

    /// The "underPageBackgroundColor" asset catalog color.
    static var underPageBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .underPageBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedContentBackgroundColor" asset catalog color.
    static var unemphasizedSelectedContentBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .unemphasizedSelectedContentBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedTextBackgroundColor" asset catalog color.
    static var unemphasizedSelectedTextBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .unemphasizedSelectedTextBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedTextColor" asset catalog color.
    static var unemphasizedSelectedText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .unemphasizedSelectedText)
#else
        .init()
#endif
    }

    /// The "userGroupName" asset catalog color.
    static var userGroupName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .userGroupName)
#else
        .init()
#endif
    }

    /// The "userGuestName" asset catalog color.
    static var userGuestName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .userGuestName)
#else
        .init()
#endif
    }

    /// The "userName" asset catalog color.
    static var userName: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .userName)
#else
        .init()
#endif
    }

    #warning("The \"white\" color asset name resolves to a conflicting UIColor symbol \"white\". Try renaming the asset.")

    /// The "windowBackgroundColor" asset catalog color.
    static var windowBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .windowBackground)
#else
        .init()
#endif
    }

    /// The "windowFrameColor" asset catalog color.
    static var windowFrame: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .windowFrame)
#else
        .init()
#endif
    }

    /// The "windowFrameTextColor" asset catalog color.
    static var windowFrameText: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .windowFrameText)
#else
        .init()
#endif
    }

    #warning("The \"yellow\" color asset name resolves to a conflicting UIColor symbol \"yellow\". Try renaming the asset.")

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    /// The "accentColor" asset catalog color.
    static var accent: SwiftUI.Color { .init(.accent) }

    /// The "actions" asset catalog color.
    static var actions: SwiftUI.Color { .init(.actions) }

    /// The "add" asset catalog color.
    static var add: SwiftUI.Color { .init(.add) }

    /// The "addTemplateName" asset catalog color.
    static var addTemplateName: SwiftUI.Color { .init(.addTemplateName) }

    /// The "advancedName" asset catalog color.
    static var advancedName: SwiftUI.Color { .init(.advancedName) }

    /// The "alternateSelectedControlColor" asset catalog color.
    static var alternateSelectedControl: SwiftUI.Color { .init(.alternateSelectedControl) }

    /// The "alternateSelectedControlTextColor" asset catalog color.
    static var alternateSelectedControlText: SwiftUI.Color { .init(.alternateSelectedControlText) }

    /// The "alternatingContentBackgroundColors" asset catalog color.
    static var alternatingContentBackgroundColors: SwiftUI.Color { .init(.alternatingContentBackgroundColors) }

    #warning("The \"black\" color asset name resolves to a conflicting Color symbol \"black\". Try renaming the asset.")

    #warning("The \"blue\" color asset name resolves to a conflicting Color symbol \"blue\". Try renaming the asset.")

    /// The "bonjourName" asset catalog color.
    static var bonjourName: SwiftUI.Color { .init(.bonjourName) }

    #warning("The \"brown\" color asset name resolves to a conflicting Color symbol \"brown\". Try renaming the asset.")

    /// The "buttonFontSize" asset catalog color.
    static var buttonFontSize: SwiftUI.Color { .init(.buttonFontSize) }

    /// The "cautionName" asset catalog color.
    static var cautionName: SwiftUI.Color { .init(.cautionName) }

    /// The "checkmark" asset catalog color.
    static var checkmark: SwiftUI.Color { .init(.checkmark) }

    #warning("The \"clear\" color asset name resolves to a conflicting Color symbol \"clear\". Try renaming the asset.")

    /// The "color" asset catalog color.
    static var color: SwiftUI.Color { .init(.color) }

    /// The "colorPanelName" asset catalog color.
    static var colorPanelName: SwiftUI.Color { .init(.colorPanelName) }

    /// The "computerName" asset catalog color.
    static var computerName: SwiftUI.Color { .init(.computerName) }

    /// The "controlAccentColor" asset catalog color.
    static var controlAccent: SwiftUI.Color { .init(.controlAccent) }

    /// The "controlAlternatingRowBackgroundColors" asset catalog color.
    static var controlAlternatingRowBackgroundColors: SwiftUI.Color { .init(.controlAlternatingRowBackgroundColors) }

    /// The "controlBackgroundColor" asset catalog color.
    static var controlBackground: SwiftUI.Color { .init(.controlBackground) }

    /// The "controlColor" asset catalog color.
    static var control: SwiftUI.Color { .init(.control) }

    /// The "controlDarkShadowColor" asset catalog color.
    static var controlDarkShadow: SwiftUI.Color { .init(.controlDarkShadow) }

    /// The "controlHighlightColor" asset catalog color.
    static var controlHighlight: SwiftUI.Color { .init(.controlHighlight) }

    /// The "controlLightHighlightColor" asset catalog color.
    static var controlLightHighlight: SwiftUI.Color { .init(.controlLightHighlight) }

    /// The "controlShadowColor" asset catalog color.
    static var controlShadow: SwiftUI.Color { .init(.controlShadow) }

    /// The "controlTextColor" asset catalog color.
    static var controlText: SwiftUI.Color { .init(.controlText) }

    /// The "currentControlTint" asset catalog color.
    static var currentControlTint: SwiftUI.Color { .init(.currentControlTint) }

    #warning("The \"cyan\" color asset name resolves to a conflicting Color symbol \"cyan\". Try renaming the asset.")

    /// The "darkGray" asset catalog color.
    static var darkGray: SwiftUI.Color { .init(.darkGray) }

    /// The "darkText" asset catalog color.
    static var darkText: SwiftUI.Color { .init(.darkText) }

    /// The "disabledControlTextColor" asset catalog color.
    static var disabledControlText: SwiftUI.Color { .init(.disabledControlText) }

    /// The "everyoneName" asset catalog color.
    static var everyoneName: SwiftUI.Color { .init(.everyoneName) }

    /// The "fV" asset catalog color.
    static var fV: SwiftUI.Color { .init(.fV) }

    /// The "findHighlightColor" asset catalog color.
    static var findHighlight: SwiftUI.Color { .init(.findHighlight) }

    /// The "folderName" asset catalog color.
    static var folderName: SwiftUI.Color { .init(.folderName) }

    /// The "folderSmartName" asset catalog color.
    static var folderSmartName: SwiftUI.Color { .init(.folderSmartName) }

    /// The "followLinkFreestandingTemplateName" asset catalog color.
    static var followLinkFreestandingTemplateName: SwiftUI.Color { .init(.followLinkFreestandingTemplateName) }

    /// The "fontPanelName" asset catalog color.
    static var fontPanelName: SwiftUI.Color { .init(.fontPanelName) }

    #warning("The \"gray\" color asset name resolves to a conflicting Color symbol \"gray\". Try renaming the asset.")

    #warning("The \"green\" color asset name resolves to a conflicting Color symbol \"green\". Try renaming the asset.")

    /// The "gridColor" asset catalog color.
    static var grid: SwiftUI.Color { .init(.grid) }

    /// The "groupTableViewBackground" asset catalog color.
    static var groupTableViewBackground: SwiftUI.Color { .init(.groupTableViewBackground) }

    /// The "headerColor" asset catalog color.
    static var header: SwiftUI.Color { .init(.header) }

    /// The "headerTextColor" asset catalog color.
    static var headerText: SwiftUI.Color { .init(.headerText) }

    /// The "highlightColor" asset catalog color.
    static var highlight: SwiftUI.Color { .init(.highlight) }

    /// The "ignoresAlpha" asset catalog color.
    static var ignoresAlpha: SwiftUI.Color { .init(.ignoresAlpha) }

    /// The "image" asset catalog color.
    static var image: SwiftUI.Color { .init(.image) }

    /// The "imageTypes" asset catalog color.
    static var imageTypes: SwiftUI.Color { .init(.imageTypes) }

    #warning("The \"indigo\" color asset name resolves to a conflicting Color symbol \"indigo\". Try renaming the asset.")

    /// The "infoName" asset catalog color.
    static var infoName: SwiftUI.Color { .init(.infoName) }

    /// The "invalidDataFreestandingTemplateName" asset catalog color.
    static var invalidDataFreestandingTemplateName: SwiftUI.Color { .init(.invalidDataFreestandingTemplateName) }

    /// The "keyboardFocusIndicatorColor" asset catalog color.
    static var keyboardFocusIndicator: SwiftUI.Color { .init(.keyboardFocusIndicator) }

    /// The "knobColor" asset catalog color.
    static var knob: SwiftUI.Color { .init(.knob) }

    /// The "label" asset catalog color.
    static var label: SwiftUI.Color { .init(.label) }

    /// The "labelFontSize" asset catalog color.
    static var labelFontSize: SwiftUI.Color { .init(.labelFontSize) }

    /// The "leftFacingTriangleTemplateName" asset catalog color.
    static var leftFacingTriangleTemplateName: SwiftUI.Color { .init(.leftFacingTriangleTemplateName) }

    /// The "lightGray" asset catalog color.
    static var lightGray: SwiftUI.Color { .init(.lightGray) }

    /// The "lightText" asset catalog color.
    static var lightText: SwiftUI.Color { .init(.lightText) }

    /// The "link" asset catalog color.
    static var link: SwiftUI.Color { .init(.link) }

    /// The "magenta" asset catalog color.
    static var magenta: SwiftUI.Color { .init(.magenta) }

    #warning("The \"mint\" color asset name resolves to a conflicting Color symbol \"mint\". Try renaming the asset.")

    /// The "mobileMeName" asset catalog color.
    static var mobileMeName: SwiftUI.Color { .init(.mobileMeName) }

    /// The "networkName" asset catalog color.
    static var networkName: SwiftUI.Color { .init(.networkName) }

    /// The "opaqueSeparator" asset catalog color.
    static var opaqueSeparator: SwiftUI.Color { .init(.opaqueSeparator) }

    #warning("The \"orange\" color asset name resolves to a conflicting Color symbol \"orange\". Try renaming the asset.")

    /// The "p3" asset catalog color.
    static var p3: SwiftUI.Color { .init(.p3) }

    #warning("The \"pink\" color asset name resolves to a conflicting Color symbol \"pink\". Try renaming the asset.")

    /// The "placeholderText" asset catalog color.
    static var placeholderText: SwiftUI.Color { .init(.placeholderText) }

    #warning("The \"primary\" color asset name resolves to a conflicting Color symbol \"primary\". Try renaming the asset.")

    #warning("The \"purple\" color asset name resolves to a conflicting Color symbol \"purple\". Try renaming the asset.")

    /// The "quaternaryLabel" asset catalog color.
    static var quaternaryLabel: SwiftUI.Color { .init(.quaternaryLabel) }

    /// The "quaternarySystemFill" asset catalog color.
    static var quaternarySystemFill: SwiftUI.Color { .init(.quaternarySystemFill) }

    #warning("The \"red\" color asset name resolves to a conflicting Color symbol \"red\". Try renaming the asset.")

    /// The "refreshFreestandingTemplateName" asset catalog color.
    static var refreshFreestandingTemplateName: SwiftUI.Color { .init(.refreshFreestandingTemplateName) }

    /// The "remove" asset catalog color.
    static var remove: SwiftUI.Color { .init(.remove) }

    /// The "revealFreestandingTemplateName" asset catalog color.
    static var revealFreestandingTemplateName: SwiftUI.Color { .init(.revealFreestandingTemplateName) }

    /// The "rightFacingTriangleTemplateName" asset catalog color.
    static var rightFacingTriangleTemplateName: SwiftUI.Color { .init(.rightFacingTriangleTemplateName) }

    /// The "scrollBarColor" asset catalog color.
    static var scrollBar: SwiftUI.Color { .init(.scrollBar) }

    /// The "scrubberTexturedBackground" asset catalog color.
    static var scrubberTexturedBackground: SwiftUI.Color { .init(.scrubberTexturedBackground) }

    #warning("The \"secondary\" color asset name resolves to a conflicting Color symbol \"secondary\". Try renaming the asset.")

    /// The "secondaryLabel" asset catalog color.
    static var secondaryLabel: SwiftUI.Color { .init(.secondaryLabel) }

    /// The "secondarySelectedControlColor" asset catalog color.
    static var secondarySelectedControl: SwiftUI.Color { .init(.secondarySelectedControl) }

    /// The "secondarySystemBackground" asset catalog color.
    static var secondarySystemBackground: SwiftUI.Color { .init(.secondarySystemBackground) }

    /// The "secondarySystemFill" asset catalog color.
    static var secondarySystemFill: SwiftUI.Color { .init(.secondarySystemFill) }

    /// The "secondarySystemGroupedBackground" asset catalog color.
    static var secondarySystemGroupedBackground: SwiftUI.Color { .init(.secondarySystemGroupedBackground) }

    /// The "selectedContentBackgroundColor" asset catalog color.
    static var selectedContentBackground: SwiftUI.Color { .init(.selectedContentBackground) }

    /// The "selectedControlColor" asset catalog color.
    static var selectedControl: SwiftUI.Color { .init(.selectedControl) }

    /// The "selectedControlTextColor" asset catalog color.
    static var selectedControlText: SwiftUI.Color { .init(.selectedControlText) }

    /// The "selectedKnobColor" asset catalog color.
    static var selectedKnob: SwiftUI.Color { .init(.selectedKnob) }

    /// The "selectedMenuItemColor" asset catalog color.
    static var selectedMenuItem: SwiftUI.Color { .init(.selectedMenuItem) }

    /// The "selectedMenuItemTextColor" asset catalog color.
    static var selectedMenuItemText: SwiftUI.Color { .init(.selectedMenuItemText) }

    /// The "selectedTextBackgroundColor" asset catalog color.
    static var selectedTextBackground: SwiftUI.Color { .init(.selectedTextBackground) }

    /// The "selectedTextColor" asset catalog color.
    static var selectedText: SwiftUI.Color { .init(.selectedText) }

    /// The "separator" asset catalog color.
    static var separator: SwiftUI.Color { .init(.separator) }

    /// The "shadowColor" asset catalog color.
    static var shadow: SwiftUI.Color { .init(.shadow) }

    /// The "smallSystemFontSize" asset catalog color.
    static var smallSystemFontSize: SwiftUI.Color { .init(.smallSystemFontSize) }

    /// The "statusNoneName" asset catalog color.
    static var statusNoneName: SwiftUI.Color { .init(.statusNoneName) }

    /// The "statusPartiallyAvailableName" asset catalog color.
    static var statusPartiallyAvailableName: SwiftUI.Color { .init(.statusPartiallyAvailableName) }

    /// The "stopProgressFreestandingTemplateName" asset catalog color.
    static var stopProgressFreestandingTemplateName: SwiftUI.Color { .init(.stopProgressFreestandingTemplateName) }

    /// The "systemBackground" asset catalog color.
    static var systemBackground: SwiftUI.Color { .init(.systemBackground) }

    /// The "systemBlue" asset catalog color.
    static var systemBlue: SwiftUI.Color { .init(.systemBlue) }

    /// The "systemBrown" asset catalog color.
    static var systemBrown: SwiftUI.Color { .init(.systemBrown) }

    /// The "systemColorsDidChangeNotification" asset catalog color.
    static var systemColorsDidChangeNotification: SwiftUI.Color { .init(.systemColorsDidChangeNotification) }

    /// The "systemCyan" asset catalog color.
    static var systemCyan: SwiftUI.Color { .init(.systemCyan) }

    /// The "systemFill" asset catalog color.
    static var systemFill: SwiftUI.Color { .init(.systemFill) }

    /// The "systemFontSize" asset catalog color.
    static var systemFontSize: SwiftUI.Color { .init(.systemFontSize) }

    /// The "systemGray" asset catalog color.
    static var systemGray: SwiftUI.Color { .init(.systemGray) }

    /// The "systemGray2" asset catalog color.
    static var systemGray2: SwiftUI.Color { .init(.systemGray2) }

    /// The "systemGray3" asset catalog color.
    static var systemGray3: SwiftUI.Color { .init(.systemGray3) }

    /// The "systemGray4" asset catalog color.
    static var systemGray4: SwiftUI.Color { .init(.systemGray4) }

    /// The "systemGray5" asset catalog color.
    static var systemGray5: SwiftUI.Color { .init(.systemGray5) }

    /// The "systemGray6" asset catalog color.
    static var systemGray6: SwiftUI.Color { .init(.systemGray6) }

    /// The "systemGreen" asset catalog color.
    static var systemGreen: SwiftUI.Color { .init(.systemGreen) }

    /// The "systemGroupedBackground" asset catalog color.
    static var systemGroupedBackground: SwiftUI.Color { .init(.systemGroupedBackground) }

    /// The "systemIndigo" asset catalog color.
    static var systemIndigo: SwiftUI.Color { .init(.systemIndigo) }

    /// The "systemMint" asset catalog color.
    static var systemMint: SwiftUI.Color { .init(.systemMint) }

    /// The "systemOrange" asset catalog color.
    static var systemOrange: SwiftUI.Color { .init(.systemOrange) }

    /// The "systemPink" asset catalog color.
    static var systemPink: SwiftUI.Color { .init(.systemPink) }

    /// The "systemPurple" asset catalog color.
    static var systemPurple: SwiftUI.Color { .init(.systemPurple) }

    /// The "systemRed" asset catalog color.
    static var systemRed: SwiftUI.Color { .init(.systemRed) }

    /// The "systemTeal" asset catalog color.
    static var systemTeal: SwiftUI.Color { .init(.systemTeal) }

    /// The "systemYellow" asset catalog color.
    static var systemYellow: SwiftUI.Color { .init(.systemYellow) }

    #warning("The \"teal\" color asset name resolves to a conflicting Color symbol \"teal\". Try renaming the asset.")

    /// The "tertiaryLabel" asset catalog color.
    static var tertiaryLabel: SwiftUI.Color { .init(.tertiaryLabel) }

    /// The "tertiarySystemBackground" asset catalog color.
    static var tertiarySystemBackground: SwiftUI.Color { .init(.tertiarySystemBackground) }

    /// The "tertiarySystemFill" asset catalog color.
    static var tertiarySystemFill: SwiftUI.Color { .init(.tertiarySystemFill) }

    /// The "tertiarySystemGroupedBackground" asset catalog color.
    static var tertiarySystemGroupedBackground: SwiftUI.Color { .init(.tertiarySystemGroupedBackground) }

    /// The "textBackgroundColor" asset catalog color.
    static var textBackground: SwiftUI.Color { .init(.textBackground) }

    /// The "textColor" asset catalog color.
    static var text: SwiftUI.Color { .init(.text) }

    /// The "tintColor" asset catalog color.
    static var tint: SwiftUI.Color { .init(.tint) }

    /// The "touchBarAddDetailTemplateName" asset catalog color.
    static var touchBarAddDetailTemplateName: SwiftUI.Color { .init(.touchBarAddDetailTemplateName) }

    /// The "touchBarAudioInputMuteTemplateName" asset catalog color.
    static var touchBarAudioInputMuteTemplateName: SwiftUI.Color { .init(.touchBarAudioInputMuteTemplateName) }

    /// The "touchBarAudioInputTemplateName" asset catalog color.
    static var touchBarAudioInputTemplateName: SwiftUI.Color { .init(.touchBarAudioInputTemplateName) }

    /// The "touchBarAudioOutputMuteTemplateName" asset catalog color.
    static var touchBarAudioOutputMuteTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputMuteTemplateName) }

    /// The "touchBarAudioOutputVolumeHighTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeHighTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputVolumeHighTemplateName) }

    /// The "touchBarAudioOutputVolumeLowTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeLowTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputVolumeLowTemplateName) }

    /// The "touchBarAudioOutputVolumeMediumTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeMediumTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputVolumeMediumTemplateName) }

    /// The "touchBarAudioOutputVolumeOffTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeOffTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputVolumeOffTemplateName) }

    /// The "touchBarBookmarksTemplateName" asset catalog color.
    static var touchBarBookmarksTemplateName: SwiftUI.Color { .init(.touchBarBookmarksTemplateName) }

    /// The "touchBarColorPickerStrokeName" asset catalog color.
    static var touchBarColorPickerStrokeName: SwiftUI.Color { .init(.touchBarColorPickerStrokeName) }

    /// The "touchBarCommunicationAudioTemplateName" asset catalog color.
    static var touchBarCommunicationAudioTemplateName: SwiftUI.Color { .init(.touchBarCommunicationAudioTemplateName) }

    /// The "touchBarCommunicationVideoTemplateName" asset catalog color.
    static var touchBarCommunicationVideoTemplateName: SwiftUI.Color { .init(.touchBarCommunicationVideoTemplateName) }

    /// The "touchBarEnterFullScreenTemplateName" asset catalog color.
    static var touchBarEnterFullScreenTemplateName: SwiftUI.Color { .init(.touchBarEnterFullScreenTemplateName) }

    /// The "touchBarExitFullScreenTemplateName" asset catalog color.
    static var touchBarExitFullScreenTemplateName: SwiftUI.Color { .init(.touchBarExitFullScreenTemplateName) }

    /// The "touchBarFastForwardTemplateName" asset catalog color.
    static var touchBarFastForwardTemplateName: SwiftUI.Color { .init(.touchBarFastForwardTemplateName) }

    /// The "touchBarFolderCopyToTemplateName" asset catalog color.
    static var touchBarFolderCopyToTemplateName: SwiftUI.Color { .init(.touchBarFolderCopyToTemplateName) }

    /// The "touchBarFolderMoveToTemplateName" asset catalog color.
    static var touchBarFolderMoveToTemplateName: SwiftUI.Color { .init(.touchBarFolderMoveToTemplateName) }

    /// The "touchBarGoForwardTemplateName" asset catalog color.
    static var touchBarGoForwardTemplateName: SwiftUI.Color { .init(.touchBarGoForwardTemplateName) }

    /// The "touchBarNewFolderTemplateName" asset catalog color.
    static var touchBarNewFolderTemplateName: SwiftUI.Color { .init(.touchBarNewFolderTemplateName) }

    /// The "touchBarNewMessageTemplateName" asset catalog color.
    static var touchBarNewMessageTemplateName: SwiftUI.Color { .init(.touchBarNewMessageTemplateName) }

    /// The "touchBarOpenInBrowserTemplateName" asset catalog color.
    static var touchBarOpenInBrowserTemplateName: SwiftUI.Color { .init(.touchBarOpenInBrowserTemplateName) }

    /// The "touchBarPlayPauseTemplateName" asset catalog color.
    static var touchBarPlayPauseTemplateName: SwiftUI.Color { .init(.touchBarPlayPauseTemplateName) }

    /// The "touchBarQuickLookTemplateName" asset catalog color.
    static var touchBarQuickLookTemplateName: SwiftUI.Color { .init(.touchBarQuickLookTemplateName) }

    /// The "touchBarRecordStartTemplateName" asset catalog color.
    static var touchBarRecordStartTemplateName: SwiftUI.Color { .init(.touchBarRecordStartTemplateName) }

    /// The "touchBarRecordStopTemplateName" asset catalog color.
    static var touchBarRecordStopTemplateName: SwiftUI.Color { .init(.touchBarRecordStopTemplateName) }

    /// The "touchBarRotateLeftTemplateName" asset catalog color.
    static var touchBarRotateLeftTemplateName: SwiftUI.Color { .init(.touchBarRotateLeftTemplateName) }

    /// The "touchBarRotateRightTemplateName" asset catalog color.
    static var touchBarRotateRightTemplateName: SwiftUI.Color { .init(.touchBarRotateRightTemplateName) }

    /// The "touchBarSkipAhead15SecondsTemplateName" asset catalog color.
    static var touchBarSkipAhead15SecondsTemplateName: SwiftUI.Color { .init(.touchBarSkipAhead15SecondsTemplateName) }

    /// The "touchBarSkipAhead30SecondsTemplateName" asset catalog color.
    static var touchBarSkipAhead30SecondsTemplateName: SwiftUI.Color { .init(.touchBarSkipAhead30SecondsTemplateName) }

    /// The "touchBarSkipAheadTemplateName" asset catalog color.
    static var touchBarSkipAheadTemplateName: SwiftUI.Color { .init(.touchBarSkipAheadTemplateName) }

    /// The "touchBarSkipBack15SecondsTemplateName" asset catalog color.
    static var touchBarSkipBack15SecondsTemplateName: SwiftUI.Color { .init(.touchBarSkipBack15SecondsTemplateName) }

    /// The "touchBarSkipBack30SecondsTemplateName" asset catalog color.
    static var touchBarSkipBack30SecondsTemplateName: SwiftUI.Color { .init(.touchBarSkipBack30SecondsTemplateName) }

    /// The "touchBarSkipToEndTemplateName" asset catalog color.
    static var touchBarSkipToEndTemplateName: SwiftUI.Color { .init(.touchBarSkipToEndTemplateName) }

    /// The "touchBarSkipToStartTemplateName" asset catalog color.
    static var touchBarSkipToStartTemplateName: SwiftUI.Color { .init(.touchBarSkipToStartTemplateName) }

    /// The "touchBarSlideshowTemplateName" asset catalog color.
    static var touchBarSlideshowTemplateName: SwiftUI.Color { .init(.touchBarSlideshowTemplateName) }

    /// The "touchBarTextCenterAlignTemplateName" asset catalog color.
    static var touchBarTextCenterAlignTemplateName: SwiftUI.Color { .init(.touchBarTextCenterAlignTemplateName) }

    /// The "touchBarTextItalicTemplateName" asset catalog color.
    static var touchBarTextItalicTemplateName: SwiftUI.Color { .init(.touchBarTextItalicTemplateName) }

    /// The "touchBarTextJustifiedAlignTemplateName" asset catalog color.
    static var touchBarTextJustifiedAlignTemplateName: SwiftUI.Color { .init(.touchBarTextJustifiedAlignTemplateName) }

    /// The "touchBarTextLeftAlignTemplateName" asset catalog color.
    static var touchBarTextLeftAlignTemplateName: SwiftUI.Color { .init(.touchBarTextLeftAlignTemplateName) }

    /// The "touchBarTextRightAlignTemplateName" asset catalog color.
    static var touchBarTextRightAlignTemplateName: SwiftUI.Color { .init(.touchBarTextRightAlignTemplateName) }

    /// The "touchBarTextStrikethroughTemplateName" asset catalog color.
    static var touchBarTextStrikethroughTemplateName: SwiftUI.Color { .init(.touchBarTextStrikethroughTemplateName) }

    /// The "touchBarTextUnderlineTemplateName" asset catalog color.
    static var touchBarTextUnderlineTemplateName: SwiftUI.Color { .init(.touchBarTextUnderlineTemplateName) }

    /// The "touchBarUserGroupTemplateName" asset catalog color.
    static var touchBarUserGroupTemplateName: SwiftUI.Color { .init(.touchBarUserGroupTemplateName) }

    /// The "touchBarVolumeDownTemplateName" asset catalog color.
    static var touchBarVolumeDownTemplateName: SwiftUI.Color { .init(.touchBarVolumeDownTemplateName) }

    #warning("The \"transferRepresentation\" color asset name resolves to a conflicting Color symbol \"transferRepresentation\". Try renaming the asset.")

    /// The "trashEmptyName" asset catalog color.
    static var trashEmptyName: SwiftUI.Color { .init(.trashEmptyName) }

    /// The "trashFullName" asset catalog color.
    static var trashFullName: SwiftUI.Color { .init(.trashFullName) }

    /// The "underPageBackgroundColor" asset catalog color.
    static var underPageBackground: SwiftUI.Color { .init(.underPageBackground) }

    /// The "unemphasizedSelectedContentBackgroundColor" asset catalog color.
    static var unemphasizedSelectedContentBackground: SwiftUI.Color { .init(.unemphasizedSelectedContentBackground) }

    /// The "unemphasizedSelectedTextBackgroundColor" asset catalog color.
    static var unemphasizedSelectedTextBackground: SwiftUI.Color { .init(.unemphasizedSelectedTextBackground) }

    /// The "unemphasizedSelectedTextColor" asset catalog color.
    static var unemphasizedSelectedText: SwiftUI.Color { .init(.unemphasizedSelectedText) }

    /// The "userGroupName" asset catalog color.
    static var userGroupName: SwiftUI.Color { .init(.userGroupName) }

    /// The "userGuestName" asset catalog color.
    static var userGuestName: SwiftUI.Color { .init(.userGuestName) }

    /// The "userName" asset catalog color.
    static var userName: SwiftUI.Color { .init(.userName) }

    #warning("The \"white\" color asset name resolves to a conflicting Color symbol \"white\". Try renaming the asset.")

    /// The "windowBackgroundColor" asset catalog color.
    static var windowBackground: SwiftUI.Color { .init(.windowBackground) }

    /// The "windowFrameColor" asset catalog color.
    static var windowFrame: SwiftUI.Color { .init(.windowFrame) }

    /// The "windowFrameTextColor" asset catalog color.
    static var windowFrameText: SwiftUI.Color { .init(.windowFrameText) }

    #warning("The \"yellow\" color asset name resolves to a conflicting Color symbol \"yellow\". Try renaming the asset.")

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    /// The "accentColor" asset catalog color.
    static var accent: SwiftUI.Color { .init(.accent) }

    /// The "actions" asset catalog color.
    static var actions: SwiftUI.Color { .init(.actions) }

    /// The "add" asset catalog color.
    static var add: SwiftUI.Color { .init(.add) }

    /// The "addTemplateName" asset catalog color.
    static var addTemplateName: SwiftUI.Color { .init(.addTemplateName) }

    /// The "advancedName" asset catalog color.
    static var advancedName: SwiftUI.Color { .init(.advancedName) }

    /// The "alternateSelectedControlColor" asset catalog color.
    static var alternateSelectedControl: SwiftUI.Color { .init(.alternateSelectedControl) }

    /// The "alternateSelectedControlTextColor" asset catalog color.
    static var alternateSelectedControlText: SwiftUI.Color { .init(.alternateSelectedControlText) }

    /// The "alternatingContentBackgroundColors" asset catalog color.
    static var alternatingContentBackgroundColors: SwiftUI.Color { .init(.alternatingContentBackgroundColors) }

    /// The "bonjourName" asset catalog color.
    static var bonjourName: SwiftUI.Color { .init(.bonjourName) }

    /// The "buttonFontSize" asset catalog color.
    static var buttonFontSize: SwiftUI.Color { .init(.buttonFontSize) }

    /// The "cautionName" asset catalog color.
    static var cautionName: SwiftUI.Color { .init(.cautionName) }

    /// The "checkmark" asset catalog color.
    static var checkmark: SwiftUI.Color { .init(.checkmark) }

    /// The "color" asset catalog color.
    static var color: SwiftUI.Color { .init(.color) }

    /// The "colorPanelName" asset catalog color.
    static var colorPanelName: SwiftUI.Color { .init(.colorPanelName) }

    /// The "computerName" asset catalog color.
    static var computerName: SwiftUI.Color { .init(.computerName) }

    /// The "controlAccentColor" asset catalog color.
    static var controlAccent: SwiftUI.Color { .init(.controlAccent) }

    /// The "controlAlternatingRowBackgroundColors" asset catalog color.
    static var controlAlternatingRowBackgroundColors: SwiftUI.Color { .init(.controlAlternatingRowBackgroundColors) }

    /// The "controlBackgroundColor" asset catalog color.
    static var controlBackground: SwiftUI.Color { .init(.controlBackground) }

    /// The "controlColor" asset catalog color.
    static var control: SwiftUI.Color { .init(.control) }

    /// The "controlDarkShadowColor" asset catalog color.
    static var controlDarkShadow: SwiftUI.Color { .init(.controlDarkShadow) }

    /// The "controlHighlightColor" asset catalog color.
    static var controlHighlight: SwiftUI.Color { .init(.controlHighlight) }

    /// The "controlLightHighlightColor" asset catalog color.
    static var controlLightHighlight: SwiftUI.Color { .init(.controlLightHighlight) }

    /// The "controlShadowColor" asset catalog color.
    static var controlShadow: SwiftUI.Color { .init(.controlShadow) }

    /// The "controlTextColor" asset catalog color.
    static var controlText: SwiftUI.Color { .init(.controlText) }

    /// The "currentControlTint" asset catalog color.
    static var currentControlTint: SwiftUI.Color { .init(.currentControlTint) }

    /// The "darkGray" asset catalog color.
    static var darkGray: SwiftUI.Color { .init(.darkGray) }

    /// The "darkText" asset catalog color.
    static var darkText: SwiftUI.Color { .init(.darkText) }

    /// The "disabledControlTextColor" asset catalog color.
    static var disabledControlText: SwiftUI.Color { .init(.disabledControlText) }

    /// The "everyoneName" asset catalog color.
    static var everyoneName: SwiftUI.Color { .init(.everyoneName) }

    /// The "fV" asset catalog color.
    static var fV: SwiftUI.Color { .init(.fV) }

    /// The "findHighlightColor" asset catalog color.
    static var findHighlight: SwiftUI.Color { .init(.findHighlight) }

    /// The "folderName" asset catalog color.
    static var folderName: SwiftUI.Color { .init(.folderName) }

    /// The "folderSmartName" asset catalog color.
    static var folderSmartName: SwiftUI.Color { .init(.folderSmartName) }

    /// The "followLinkFreestandingTemplateName" asset catalog color.
    static var followLinkFreestandingTemplateName: SwiftUI.Color { .init(.followLinkFreestandingTemplateName) }

    /// The "fontPanelName" asset catalog color.
    static var fontPanelName: SwiftUI.Color { .init(.fontPanelName) }

    /// The "gridColor" asset catalog color.
    static var grid: SwiftUI.Color { .init(.grid) }

    /// The "groupTableViewBackground" asset catalog color.
    static var groupTableViewBackground: SwiftUI.Color { .init(.groupTableViewBackground) }

    /// The "headerColor" asset catalog color.
    static var header: SwiftUI.Color { .init(.header) }

    /// The "headerTextColor" asset catalog color.
    static var headerText: SwiftUI.Color { .init(.headerText) }

    /// The "highlightColor" asset catalog color.
    static var highlight: SwiftUI.Color { .init(.highlight) }

    /// The "ignoresAlpha" asset catalog color.
    static var ignoresAlpha: SwiftUI.Color { .init(.ignoresAlpha) }

    /// The "image" asset catalog color.
    static var image: SwiftUI.Color { .init(.image) }

    /// The "imageTypes" asset catalog color.
    static var imageTypes: SwiftUI.Color { .init(.imageTypes) }

    /// The "infoName" asset catalog color.
    static var infoName: SwiftUI.Color { .init(.infoName) }

    /// The "invalidDataFreestandingTemplateName" asset catalog color.
    static var invalidDataFreestandingTemplateName: SwiftUI.Color { .init(.invalidDataFreestandingTemplateName) }

    /// The "keyboardFocusIndicatorColor" asset catalog color.
    static var keyboardFocusIndicator: SwiftUI.Color { .init(.keyboardFocusIndicator) }

    /// The "knobColor" asset catalog color.
    static var knob: SwiftUI.Color { .init(.knob) }

    /// The "label" asset catalog color.
    static var label: SwiftUI.Color { .init(.label) }

    /// The "labelFontSize" asset catalog color.
    static var labelFontSize: SwiftUI.Color { .init(.labelFontSize) }

    /// The "leftFacingTriangleTemplateName" asset catalog color.
    static var leftFacingTriangleTemplateName: SwiftUI.Color { .init(.leftFacingTriangleTemplateName) }

    /// The "lightGray" asset catalog color.
    static var lightGray: SwiftUI.Color { .init(.lightGray) }

    /// The "lightText" asset catalog color.
    static var lightText: SwiftUI.Color { .init(.lightText) }

    /// The "link" asset catalog color.
    static var link: SwiftUI.Color { .init(.link) }

    /// The "magenta" asset catalog color.
    static var magenta: SwiftUI.Color { .init(.magenta) }

    /// The "mobileMeName" asset catalog color.
    static var mobileMeName: SwiftUI.Color { .init(.mobileMeName) }

    /// The "networkName" asset catalog color.
    static var networkName: SwiftUI.Color { .init(.networkName) }

    /// The "opaqueSeparator" asset catalog color.
    static var opaqueSeparator: SwiftUI.Color { .init(.opaqueSeparator) }

    /// The "p3" asset catalog color.
    static var p3: SwiftUI.Color { .init(.p3) }

    /// The "placeholderText" asset catalog color.
    static var placeholderText: SwiftUI.Color { .init(.placeholderText) }

    /// The "quaternaryLabel" asset catalog color.
    static var quaternaryLabel: SwiftUI.Color { .init(.quaternaryLabel) }

    /// The "quaternarySystemFill" asset catalog color.
    static var quaternarySystemFill: SwiftUI.Color { .init(.quaternarySystemFill) }

    /// The "refreshFreestandingTemplateName" asset catalog color.
    static var refreshFreestandingTemplateName: SwiftUI.Color { .init(.refreshFreestandingTemplateName) }

    /// The "remove" asset catalog color.
    static var remove: SwiftUI.Color { .init(.remove) }

    /// The "revealFreestandingTemplateName" asset catalog color.
    static var revealFreestandingTemplateName: SwiftUI.Color { .init(.revealFreestandingTemplateName) }

    /// The "rightFacingTriangleTemplateName" asset catalog color.
    static var rightFacingTriangleTemplateName: SwiftUI.Color { .init(.rightFacingTriangleTemplateName) }

    /// The "scrollBarColor" asset catalog color.
    static var scrollBar: SwiftUI.Color { .init(.scrollBar) }

    /// The "scrubberTexturedBackground" asset catalog color.
    static var scrubberTexturedBackground: SwiftUI.Color { .init(.scrubberTexturedBackground) }

    /// The "secondaryLabel" asset catalog color.
    static var secondaryLabel: SwiftUI.Color { .init(.secondaryLabel) }

    /// The "secondarySelectedControlColor" asset catalog color.
    static var secondarySelectedControl: SwiftUI.Color { .init(.secondarySelectedControl) }

    /// The "secondarySystemBackground" asset catalog color.
    static var secondarySystemBackground: SwiftUI.Color { .init(.secondarySystemBackground) }

    /// The "secondarySystemFill" asset catalog color.
    static var secondarySystemFill: SwiftUI.Color { .init(.secondarySystemFill) }

    /// The "secondarySystemGroupedBackground" asset catalog color.
    static var secondarySystemGroupedBackground: SwiftUI.Color { .init(.secondarySystemGroupedBackground) }

    /// The "selectedContentBackgroundColor" asset catalog color.
    static var selectedContentBackground: SwiftUI.Color { .init(.selectedContentBackground) }

    /// The "selectedControlColor" asset catalog color.
    static var selectedControl: SwiftUI.Color { .init(.selectedControl) }

    /// The "selectedControlTextColor" asset catalog color.
    static var selectedControlText: SwiftUI.Color { .init(.selectedControlText) }

    /// The "selectedKnobColor" asset catalog color.
    static var selectedKnob: SwiftUI.Color { .init(.selectedKnob) }

    /// The "selectedMenuItemColor" asset catalog color.
    static var selectedMenuItem: SwiftUI.Color { .init(.selectedMenuItem) }

    /// The "selectedMenuItemTextColor" asset catalog color.
    static var selectedMenuItemText: SwiftUI.Color { .init(.selectedMenuItemText) }

    /// The "selectedTextBackgroundColor" asset catalog color.
    static var selectedTextBackground: SwiftUI.Color { .init(.selectedTextBackground) }

    /// The "selectedTextColor" asset catalog color.
    static var selectedText: SwiftUI.Color { .init(.selectedText) }

    /// The "separator" asset catalog color.
    static var separator: SwiftUI.Color { .init(.separator) }

    /// The "shadowColor" asset catalog color.
    static var shadow: SwiftUI.Color { .init(.shadow) }

    /// The "smallSystemFontSize" asset catalog color.
    static var smallSystemFontSize: SwiftUI.Color { .init(.smallSystemFontSize) }

    /// The "statusNoneName" asset catalog color.
    static var statusNoneName: SwiftUI.Color { .init(.statusNoneName) }

    /// The "statusPartiallyAvailableName" asset catalog color.
    static var statusPartiallyAvailableName: SwiftUI.Color { .init(.statusPartiallyAvailableName) }

    /// The "stopProgressFreestandingTemplateName" asset catalog color.
    static var stopProgressFreestandingTemplateName: SwiftUI.Color { .init(.stopProgressFreestandingTemplateName) }

    /// The "systemBackground" asset catalog color.
    static var systemBackground: SwiftUI.Color { .init(.systemBackground) }

    /// The "systemBlue" asset catalog color.
    static var systemBlue: SwiftUI.Color { .init(.systemBlue) }

    /// The "systemBrown" asset catalog color.
    static var systemBrown: SwiftUI.Color { .init(.systemBrown) }

    /// The "systemColorsDidChangeNotification" asset catalog color.
    static var systemColorsDidChangeNotification: SwiftUI.Color { .init(.systemColorsDidChangeNotification) }

    /// The "systemCyan" asset catalog color.
    static var systemCyan: SwiftUI.Color { .init(.systemCyan) }

    /// The "systemFill" asset catalog color.
    static var systemFill: SwiftUI.Color { .init(.systemFill) }

    /// The "systemFontSize" asset catalog color.
    static var systemFontSize: SwiftUI.Color { .init(.systemFontSize) }

    /// The "systemGray" asset catalog color.
    static var systemGray: SwiftUI.Color { .init(.systemGray) }

    /// The "systemGray2" asset catalog color.
    static var systemGray2: SwiftUI.Color { .init(.systemGray2) }

    /// The "systemGray3" asset catalog color.
    static var systemGray3: SwiftUI.Color { .init(.systemGray3) }

    /// The "systemGray4" asset catalog color.
    static var systemGray4: SwiftUI.Color { .init(.systemGray4) }

    /// The "systemGray5" asset catalog color.
    static var systemGray5: SwiftUI.Color { .init(.systemGray5) }

    /// The "systemGray6" asset catalog color.
    static var systemGray6: SwiftUI.Color { .init(.systemGray6) }

    /// The "systemGreen" asset catalog color.
    static var systemGreen: SwiftUI.Color { .init(.systemGreen) }

    /// The "systemGroupedBackground" asset catalog color.
    static var systemGroupedBackground: SwiftUI.Color { .init(.systemGroupedBackground) }

    /// The "systemIndigo" asset catalog color.
    static var systemIndigo: SwiftUI.Color { .init(.systemIndigo) }

    /// The "systemMint" asset catalog color.
    static var systemMint: SwiftUI.Color { .init(.systemMint) }

    /// The "systemOrange" asset catalog color.
    static var systemOrange: SwiftUI.Color { .init(.systemOrange) }

    /// The "systemPink" asset catalog color.
    static var systemPink: SwiftUI.Color { .init(.systemPink) }

    /// The "systemPurple" asset catalog color.
    static var systemPurple: SwiftUI.Color { .init(.systemPurple) }

    /// The "systemRed" asset catalog color.
    static var systemRed: SwiftUI.Color { .init(.systemRed) }

    /// The "systemTeal" asset catalog color.
    static var systemTeal: SwiftUI.Color { .init(.systemTeal) }

    /// The "systemYellow" asset catalog color.
    static var systemYellow: SwiftUI.Color { .init(.systemYellow) }

    /// The "tertiaryLabel" asset catalog color.
    static var tertiaryLabel: SwiftUI.Color { .init(.tertiaryLabel) }

    /// The "tertiarySystemBackground" asset catalog color.
    static var tertiarySystemBackground: SwiftUI.Color { .init(.tertiarySystemBackground) }

    /// The "tertiarySystemFill" asset catalog color.
    static var tertiarySystemFill: SwiftUI.Color { .init(.tertiarySystemFill) }

    /// The "tertiarySystemGroupedBackground" asset catalog color.
    static var tertiarySystemGroupedBackground: SwiftUI.Color { .init(.tertiarySystemGroupedBackground) }

    /// The "textBackgroundColor" asset catalog color.
    static var textBackground: SwiftUI.Color { .init(.textBackground) }

    /// The "textColor" asset catalog color.
    static var text: SwiftUI.Color { .init(.text) }

    /// The "tintColor" asset catalog color.
    static var tint: SwiftUI.Color { .init(.tint) }

    /// The "touchBarAddDetailTemplateName" asset catalog color.
    static var touchBarAddDetailTemplateName: SwiftUI.Color { .init(.touchBarAddDetailTemplateName) }

    /// The "touchBarAudioInputMuteTemplateName" asset catalog color.
    static var touchBarAudioInputMuteTemplateName: SwiftUI.Color { .init(.touchBarAudioInputMuteTemplateName) }

    /// The "touchBarAudioInputTemplateName" asset catalog color.
    static var touchBarAudioInputTemplateName: SwiftUI.Color { .init(.touchBarAudioInputTemplateName) }

    /// The "touchBarAudioOutputMuteTemplateName" asset catalog color.
    static var touchBarAudioOutputMuteTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputMuteTemplateName) }

    /// The "touchBarAudioOutputVolumeHighTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeHighTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputVolumeHighTemplateName) }

    /// The "touchBarAudioOutputVolumeLowTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeLowTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputVolumeLowTemplateName) }

    /// The "touchBarAudioOutputVolumeMediumTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeMediumTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputVolumeMediumTemplateName) }

    /// The "touchBarAudioOutputVolumeOffTemplateName" asset catalog color.
    static var touchBarAudioOutputVolumeOffTemplateName: SwiftUI.Color { .init(.touchBarAudioOutputVolumeOffTemplateName) }

    /// The "touchBarBookmarksTemplateName" asset catalog color.
    static var touchBarBookmarksTemplateName: SwiftUI.Color { .init(.touchBarBookmarksTemplateName) }

    /// The "touchBarColorPickerStrokeName" asset catalog color.
    static var touchBarColorPickerStrokeName: SwiftUI.Color { .init(.touchBarColorPickerStrokeName) }

    /// The "touchBarCommunicationAudioTemplateName" asset catalog color.
    static var touchBarCommunicationAudioTemplateName: SwiftUI.Color { .init(.touchBarCommunicationAudioTemplateName) }

    /// The "touchBarCommunicationVideoTemplateName" asset catalog color.
    static var touchBarCommunicationVideoTemplateName: SwiftUI.Color { .init(.touchBarCommunicationVideoTemplateName) }

    /// The "touchBarEnterFullScreenTemplateName" asset catalog color.
    static var touchBarEnterFullScreenTemplateName: SwiftUI.Color { .init(.touchBarEnterFullScreenTemplateName) }

    /// The "touchBarExitFullScreenTemplateName" asset catalog color.
    static var touchBarExitFullScreenTemplateName: SwiftUI.Color { .init(.touchBarExitFullScreenTemplateName) }

    /// The "touchBarFastForwardTemplateName" asset catalog color.
    static var touchBarFastForwardTemplateName: SwiftUI.Color { .init(.touchBarFastForwardTemplateName) }

    /// The "touchBarFolderCopyToTemplateName" asset catalog color.
    static var touchBarFolderCopyToTemplateName: SwiftUI.Color { .init(.touchBarFolderCopyToTemplateName) }

    /// The "touchBarFolderMoveToTemplateName" asset catalog color.
    static var touchBarFolderMoveToTemplateName: SwiftUI.Color { .init(.touchBarFolderMoveToTemplateName) }

    /// The "touchBarGoForwardTemplateName" asset catalog color.
    static var touchBarGoForwardTemplateName: SwiftUI.Color { .init(.touchBarGoForwardTemplateName) }

    /// The "touchBarNewFolderTemplateName" asset catalog color.
    static var touchBarNewFolderTemplateName: SwiftUI.Color { .init(.touchBarNewFolderTemplateName) }

    /// The "touchBarNewMessageTemplateName" asset catalog color.
    static var touchBarNewMessageTemplateName: SwiftUI.Color { .init(.touchBarNewMessageTemplateName) }

    /// The "touchBarOpenInBrowserTemplateName" asset catalog color.
    static var touchBarOpenInBrowserTemplateName: SwiftUI.Color { .init(.touchBarOpenInBrowserTemplateName) }

    /// The "touchBarPlayPauseTemplateName" asset catalog color.
    static var touchBarPlayPauseTemplateName: SwiftUI.Color { .init(.touchBarPlayPauseTemplateName) }

    /// The "touchBarQuickLookTemplateName" asset catalog color.
    static var touchBarQuickLookTemplateName: SwiftUI.Color { .init(.touchBarQuickLookTemplateName) }

    /// The "touchBarRecordStartTemplateName" asset catalog color.
    static var touchBarRecordStartTemplateName: SwiftUI.Color { .init(.touchBarRecordStartTemplateName) }

    /// The "touchBarRecordStopTemplateName" asset catalog color.
    static var touchBarRecordStopTemplateName: SwiftUI.Color { .init(.touchBarRecordStopTemplateName) }

    /// The "touchBarRotateLeftTemplateName" asset catalog color.
    static var touchBarRotateLeftTemplateName: SwiftUI.Color { .init(.touchBarRotateLeftTemplateName) }

    /// The "touchBarRotateRightTemplateName" asset catalog color.
    static var touchBarRotateRightTemplateName: SwiftUI.Color { .init(.touchBarRotateRightTemplateName) }

    /// The "touchBarSkipAhead15SecondsTemplateName" asset catalog color.
    static var touchBarSkipAhead15SecondsTemplateName: SwiftUI.Color { .init(.touchBarSkipAhead15SecondsTemplateName) }

    /// The "touchBarSkipAhead30SecondsTemplateName" asset catalog color.
    static var touchBarSkipAhead30SecondsTemplateName: SwiftUI.Color { .init(.touchBarSkipAhead30SecondsTemplateName) }

    /// The "touchBarSkipAheadTemplateName" asset catalog color.
    static var touchBarSkipAheadTemplateName: SwiftUI.Color { .init(.touchBarSkipAheadTemplateName) }

    /// The "touchBarSkipBack15SecondsTemplateName" asset catalog color.
    static var touchBarSkipBack15SecondsTemplateName: SwiftUI.Color { .init(.touchBarSkipBack15SecondsTemplateName) }

    /// The "touchBarSkipBack30SecondsTemplateName" asset catalog color.
    static var touchBarSkipBack30SecondsTemplateName: SwiftUI.Color { .init(.touchBarSkipBack30SecondsTemplateName) }

    /// The "touchBarSkipToEndTemplateName" asset catalog color.
    static var touchBarSkipToEndTemplateName: SwiftUI.Color { .init(.touchBarSkipToEndTemplateName) }

    /// The "touchBarSkipToStartTemplateName" asset catalog color.
    static var touchBarSkipToStartTemplateName: SwiftUI.Color { .init(.touchBarSkipToStartTemplateName) }

    /// The "touchBarSlideshowTemplateName" asset catalog color.
    static var touchBarSlideshowTemplateName: SwiftUI.Color { .init(.touchBarSlideshowTemplateName) }

    /// The "touchBarTextCenterAlignTemplateName" asset catalog color.
    static var touchBarTextCenterAlignTemplateName: SwiftUI.Color { .init(.touchBarTextCenterAlignTemplateName) }

    /// The "touchBarTextItalicTemplateName" asset catalog color.
    static var touchBarTextItalicTemplateName: SwiftUI.Color { .init(.touchBarTextItalicTemplateName) }

    /// The "touchBarTextJustifiedAlignTemplateName" asset catalog color.
    static var touchBarTextJustifiedAlignTemplateName: SwiftUI.Color { .init(.touchBarTextJustifiedAlignTemplateName) }

    /// The "touchBarTextLeftAlignTemplateName" asset catalog color.
    static var touchBarTextLeftAlignTemplateName: SwiftUI.Color { .init(.touchBarTextLeftAlignTemplateName) }

    /// The "touchBarTextRightAlignTemplateName" asset catalog color.
    static var touchBarTextRightAlignTemplateName: SwiftUI.Color { .init(.touchBarTextRightAlignTemplateName) }

    /// The "touchBarTextStrikethroughTemplateName" asset catalog color.
    static var touchBarTextStrikethroughTemplateName: SwiftUI.Color { .init(.touchBarTextStrikethroughTemplateName) }

    /// The "touchBarTextUnderlineTemplateName" asset catalog color.
    static var touchBarTextUnderlineTemplateName: SwiftUI.Color { .init(.touchBarTextUnderlineTemplateName) }

    /// The "touchBarUserGroupTemplateName" asset catalog color.
    static var touchBarUserGroupTemplateName: SwiftUI.Color { .init(.touchBarUserGroupTemplateName) }

    /// The "touchBarVolumeDownTemplateName" asset catalog color.
    static var touchBarVolumeDownTemplateName: SwiftUI.Color { .init(.touchBarVolumeDownTemplateName) }

    /// The "trashEmptyName" asset catalog color.
    static var trashEmptyName: SwiftUI.Color { .init(.trashEmptyName) }

    /// The "trashFullName" asset catalog color.
    static var trashFullName: SwiftUI.Color { .init(.trashFullName) }

    /// The "underPageBackgroundColor" asset catalog color.
    static var underPageBackground: SwiftUI.Color { .init(.underPageBackground) }

    /// The "unemphasizedSelectedContentBackgroundColor" asset catalog color.
    static var unemphasizedSelectedContentBackground: SwiftUI.Color { .init(.unemphasizedSelectedContentBackground) }

    /// The "unemphasizedSelectedTextBackgroundColor" asset catalog color.
    static var unemphasizedSelectedTextBackground: SwiftUI.Color { .init(.unemphasizedSelectedTextBackground) }

    /// The "unemphasizedSelectedTextColor" asset catalog color.
    static var unemphasizedSelectedText: SwiftUI.Color { .init(.unemphasizedSelectedText) }

    /// The "userGroupName" asset catalog color.
    static var userGroupName: SwiftUI.Color { .init(.userGroupName) }

    /// The "userGuestName" asset catalog color.
    static var userGuestName: SwiftUI.Color { .init(.userGuestName) }

    /// The "userName" asset catalog color.
    static var userName: SwiftUI.Color { .init(.userName) }

    /// The "windowBackgroundColor" asset catalog color.
    static var windowBackground: SwiftUI.Color { .init(.windowBackground) }

    /// The "windowFrameColor" asset catalog color.
    static var windowFrame: SwiftUI.Color { .init(.windowFrame) }

    /// The "windowFrameTextColor" asset catalog color.
    static var windowFrameText: SwiftUI.Color { .init(.windowFrameText) }

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "accentColor" asset catalog image.
    static var accent: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .accent)
#else
        .init()
#endif
    }

    /// The "actions" asset catalog image.
    static var actions: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .actions)
#else
        .init()
#endif
    }

    /// The "add" asset catalog image.
    static var add: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .add)
#else
        .init()
#endif
    }

    #warning("The \"addTemplateName\" image asset name resolves to a conflicting NSImage symbol \"addTemplateName\". Try renaming the asset.")

    #warning("The \"advancedName\" image asset name resolves to a conflicting NSImage symbol \"advancedName\". Try renaming the asset.")

    /// The "alternateSelectedControlColor" asset catalog image.
    static var alternateSelectedControl: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .alternateSelectedControl)
#else
        .init()
#endif
    }

    /// The "alternateSelectedControlTextColor" asset catalog image.
    static var alternateSelectedControlText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .alternateSelectedControlText)
#else
        .init()
#endif
    }

    /// The "alternatingContentBackgroundColors" asset catalog image.
    static var alternatingContentBackgroundColors: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .alternatingContentBackgroundColors)
#else
        .init()
#endif
    }

    /// The "black" asset catalog image.
    static var black: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .black)
#else
        .init()
#endif
    }

    /// The "blue" asset catalog image.
    static var blue: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .blue)
#else
        .init()
#endif
    }

    #warning("The \"bonjourName\" image asset name resolves to a conflicting NSImage symbol \"bonjourName\". Try renaming the asset.")

    /// The "brown" asset catalog image.
    static var brown: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .brown)
#else
        .init()
#endif
    }

    /// The "buttonFontSize" asset catalog image.
    static var buttonFontSize: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .buttonFontSize)
#else
        .init()
#endif
    }

    #warning("The \"cautionName\" image asset name resolves to a conflicting NSImage symbol \"cautionName\". Try renaming the asset.")

    /// The "checkmark" asset catalog image.
    static var checkmark: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .checkmark)
#else
        .init()
#endif
    }

    /// The "clear" asset catalog image.
    static var clear: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .clear)
#else
        .init()
#endif
    }

    /// The "color" asset catalog image.
    static var color: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .color)
#else
        .init()
#endif
    }

    #warning("The \"colorPanelName\" image asset name resolves to a conflicting NSImage symbol \"colorPanelName\". Try renaming the asset.")

    #warning("The \"computerName\" image asset name resolves to a conflicting NSImage symbol \"computerName\". Try renaming the asset.")

    /// The "controlAccentColor" asset catalog image.
    static var controlAccent: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlAccent)
#else
        .init()
#endif
    }

    /// The "controlAlternatingRowBackgroundColors" asset catalog image.
    static var controlAlternatingRowBackgroundColors: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlAlternatingRowBackgroundColors)
#else
        .init()
#endif
    }

    /// The "controlBackgroundColor" asset catalog image.
    static var controlBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlBackground)
#else
        .init()
#endif
    }

    /// The "controlColor" asset catalog image.
    static var control: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .control)
#else
        .init()
#endif
    }

    /// The "controlDarkShadowColor" asset catalog image.
    static var controlDarkShadow: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlDarkShadow)
#else
        .init()
#endif
    }

    /// The "controlHighlightColor" asset catalog image.
    static var controlHighlight: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlHighlight)
#else
        .init()
#endif
    }

    /// The "controlLightHighlightColor" asset catalog image.
    static var controlLightHighlight: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlLightHighlight)
#else
        .init()
#endif
    }

    /// The "controlShadowColor" asset catalog image.
    static var controlShadow: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlShadow)
#else
        .init()
#endif
    }

    /// The "controlTextColor" asset catalog image.
    static var controlText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .controlText)
#else
        .init()
#endif
    }

    /// The "currentControlTint" asset catalog image.
    static var currentControlTint: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .currentControlTint)
#else
        .init()
#endif
    }

    /// The "cyan" asset catalog image.
    static var cyan: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .cyan)
#else
        .init()
#endif
    }

    /// The "darkGray" asset catalog image.
    static var darkGray: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .darkGray)
#else
        .init()
#endif
    }

    /// The "darkText" asset catalog image.
    static var darkText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .darkText)
#else
        .init()
#endif
    }

    /// The "disabledControlTextColor" asset catalog image.
    static var disabledControlText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .disabledControlText)
#else
        .init()
#endif
    }

    #warning("The \"everyoneName\" image asset name resolves to a conflicting NSImage symbol \"everyoneName\". Try renaming the asset.")

    /// The "fV" asset catalog image.
    static var fV: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .fV)
#else
        .init()
#endif
    }

    /// The "findHighlightColor" asset catalog image.
    static var findHighlight: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .findHighlight)
#else
        .init()
#endif
    }

    #warning("The \"folderName\" image asset name resolves to a conflicting NSImage symbol \"folderName\". Try renaming the asset.")

    #warning("The \"folderSmartName\" image asset name resolves to a conflicting NSImage symbol \"folderSmartName\". Try renaming the asset.")

    #warning("The \"followLinkFreestandingTemplateName\" image asset name resolves to a conflicting NSImage symbol \"followLinkFreestandingTemplateName\". Try renaming the asset.")

    #warning("The \"fontPanelName\" image asset name resolves to a conflicting NSImage symbol \"fontPanelName\". Try renaming the asset.")

    /// The "gray" asset catalog image.
    static var gray: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gray)
#else
        .init()
#endif
    }

    /// The "green" asset catalog image.
    static var green: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .green)
#else
        .init()
#endif
    }

    /// The "gridColor" asset catalog image.
    static var grid: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .grid)
#else
        .init()
#endif
    }

    /// The "groupTableViewBackground" asset catalog image.
    static var groupTableViewBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .groupTableViewBackground)
#else
        .init()
#endif
    }

    /// The "headerColor" asset catalog image.
    static var header: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .header)
#else
        .init()
#endif
    }

    /// The "headerTextColor" asset catalog image.
    static var headerText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .headerText)
#else
        .init()
#endif
    }

    /// The "highlightColor" asset catalog image.
    static var highlight: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .highlight)
#else
        .init()
#endif
    }

    /// The "ignoresAlpha" asset catalog image.
    static var ignoresAlpha: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ignoresAlpha)
#else
        .init()
#endif
    }

    /// The "image" asset catalog image.
    static var image: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .image)
#else
        .init()
#endif
    }

    #warning("The \"imageTypes\" image asset name resolves to a conflicting NSImage symbol \"imageTypes\". Try renaming the asset.")

    /// The "indigo" asset catalog image.
    static var indigo: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .indigo)
#else
        .init()
#endif
    }

    #warning("The \"infoName\" image asset name resolves to a conflicting NSImage symbol \"infoName\". Try renaming the asset.")

    #warning("The \"invalidDataFreestandingTemplateName\" image asset name resolves to a conflicting NSImage symbol \"invalidDataFreestandingTemplateName\". Try renaming the asset.")

    /// The "keyboardFocusIndicatorColor" asset catalog image.
    static var keyboardFocusIndicator: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .keyboardFocusIndicator)
#else
        .init()
#endif
    }

    /// The "knobColor" asset catalog image.
    static var knob: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .knob)
#else
        .init()
#endif
    }

    /// The "label" asset catalog image.
    static var label: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .label)
#else
        .init()
#endif
    }

    /// The "labelFontSize" asset catalog image.
    static var labelFontSize: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .labelFontSize)
#else
        .init()
#endif
    }

    #warning("The \"leftFacingTriangleTemplateName\" image asset name resolves to a conflicting NSImage symbol \"leftFacingTriangleTemplateName\". Try renaming the asset.")

    /// The "lightGray" asset catalog image.
    static var lightGray: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .lightGray)
#else
        .init()
#endif
    }

    /// The "lightText" asset catalog image.
    static var lightText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .lightText)
#else
        .init()
#endif
    }

    /// The "link" asset catalog image.
    static var link: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .link)
#else
        .init()
#endif
    }

    /// The "magenta" asset catalog image.
    static var magenta: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .magenta)
#else
        .init()
#endif
    }

    /// The "mint" asset catalog image.
    static var mint: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .mint)
#else
        .init()
#endif
    }

    #warning("The \"mobileMeName\" image asset name resolves to a conflicting NSImage symbol \"mobileMeName\". Try renaming the asset.")

    #warning("The \"networkName\" image asset name resolves to a conflicting NSImage symbol \"networkName\". Try renaming the asset.")

    /// The "opaqueSeparator" asset catalog image.
    static var opaqueSeparator: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .opaqueSeparator)
#else
        .init()
#endif
    }

    /// The "orange" asset catalog image.
    static var orange: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .orange)
#else
        .init()
#endif
    }

    /// The "p3" asset catalog image.
    static var p3: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .p3)
#else
        .init()
#endif
    }

    /// The "pink" asset catalog image.
    static var pink: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .pink)
#else
        .init()
#endif
    }

    /// The "placeholderText" asset catalog image.
    static var placeholderText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .placeholderText)
#else
        .init()
#endif
    }

    /// The "primary" asset catalog image.
    static var primary: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .primary)
#else
        .init()
#endif
    }

    /// The "purple" asset catalog image.
    static var purple: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .purple)
#else
        .init()
#endif
    }

    /// The "quaternaryLabel" asset catalog image.
    static var quaternaryLabel: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .quaternaryLabel)
#else
        .init()
#endif
    }

    /// The "quaternarySystemFill" asset catalog image.
    static var quaternarySystemFill: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .quaternarySystemFill)
#else
        .init()
#endif
    }

    /// The "red" asset catalog image.
    static var red: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .red)
#else
        .init()
#endif
    }

    #warning("The \"refreshFreestandingTemplateName\" image asset name resolves to a conflicting NSImage symbol \"refreshFreestandingTemplateName\". Try renaming the asset.")

    /// The "remove" asset catalog image.
    static var remove: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .remove)
#else
        .init()
#endif
    }

    #warning("The \"revealFreestandingTemplateName\" image asset name resolves to a conflicting NSImage symbol \"revealFreestandingTemplateName\". Try renaming the asset.")

    #warning("The \"rightFacingTriangleTemplateName\" image asset name resolves to a conflicting NSImage symbol \"rightFacingTriangleTemplateName\". Try renaming the asset.")

    /// The "scrollBarColor" asset catalog image.
    static var scrollBar: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .scrollBar)
#else
        .init()
#endif
    }

    /// The "scrubberTexturedBackground" asset catalog image.
    static var scrubberTexturedBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .scrubberTexturedBackground)
#else
        .init()
#endif
    }

    /// The "secondary" asset catalog image.
    static var secondary: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondary)
#else
        .init()
#endif
    }

    /// The "secondaryLabel" asset catalog image.
    static var secondaryLabel: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondaryLabel)
#else
        .init()
#endif
    }

    /// The "secondarySelectedControlColor" asset catalog image.
    static var secondarySelectedControl: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondarySelectedControl)
#else
        .init()
#endif
    }

    /// The "secondarySystemBackground" asset catalog image.
    static var secondarySystemBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondarySystemBackground)
#else
        .init()
#endif
    }

    /// The "secondarySystemFill" asset catalog image.
    static var secondarySystemFill: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondarySystemFill)
#else
        .init()
#endif
    }

    /// The "secondarySystemGroupedBackground" asset catalog image.
    static var secondarySystemGroupedBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .secondarySystemGroupedBackground)
#else
        .init()
#endif
    }

    /// The "selectedContentBackgroundColor" asset catalog image.
    static var selectedContentBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedContentBackground)
#else
        .init()
#endif
    }

    /// The "selectedControlColor" asset catalog image.
    static var selectedControl: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedControl)
#else
        .init()
#endif
    }

    /// The "selectedControlTextColor" asset catalog image.
    static var selectedControlText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedControlText)
#else
        .init()
#endif
    }

    /// The "selectedKnobColor" asset catalog image.
    static var selectedKnob: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedKnob)
#else
        .init()
#endif
    }

    /// The "selectedMenuItemColor" asset catalog image.
    static var selectedMenuItem: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedMenuItem)
#else
        .init()
#endif
    }

    /// The "selectedMenuItemTextColor" asset catalog image.
    static var selectedMenuItemText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedMenuItemText)
#else
        .init()
#endif
    }

    /// The "selectedTextBackgroundColor" asset catalog image.
    static var selectedTextBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedTextBackground)
#else
        .init()
#endif
    }

    /// The "selectedTextColor" asset catalog image.
    static var selectedText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectedText)
#else
        .init()
#endif
    }

    /// The "separator" asset catalog image.
    static var separator: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .separator)
#else
        .init()
#endif
    }

    /// The "shadowColor" asset catalog image.
    static var shadow: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .shadow)
#else
        .init()
#endif
    }

    /// The "smallSystemFontSize" asset catalog image.
    static var smallSystemFontSize: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .smallSystemFontSize)
#else
        .init()
#endif
    }

    #warning("The \"statusNoneName\" image asset name resolves to a conflicting NSImage symbol \"statusNoneName\". Try renaming the asset.")

    #warning("The \"statusPartiallyAvailableName\" image asset name resolves to a conflicting NSImage symbol \"statusPartiallyAvailableName\". Try renaming the asset.")

    #warning("The \"stopProgressFreestandingTemplateName\" image asset name resolves to a conflicting NSImage symbol \"stopProgressFreestandingTemplateName\". Try renaming the asset.")

    /// The "systemBackground" asset catalog image.
    static var systemBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemBackground)
#else
        .init()
#endif
    }

    /// The "systemBlue" asset catalog image.
    static var systemBlue: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemBlue)
#else
        .init()
#endif
    }

    /// The "systemBrown" asset catalog image.
    static var systemBrown: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemBrown)
#else
        .init()
#endif
    }

    /// The "systemColorsDidChangeNotification" asset catalog image.
    static var systemColorsDidChangeNotification: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemColorsDidChangeNotification)
#else
        .init()
#endif
    }

    /// The "systemCyan" asset catalog image.
    static var systemCyan: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemCyan)
#else
        .init()
#endif
    }

    /// The "systemFill" asset catalog image.
    static var systemFill: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemFill)
#else
        .init()
#endif
    }

    /// The "systemFontSize" asset catalog image.
    static var systemFontSize: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemFontSize)
#else
        .init()
#endif
    }

    /// The "systemGray" asset catalog image.
    static var systemGray: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray)
#else
        .init()
#endif
    }

    /// The "systemGray2" asset catalog image.
    static var systemGray2: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray2)
#else
        .init()
#endif
    }

    /// The "systemGray3" asset catalog image.
    static var systemGray3: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray3)
#else
        .init()
#endif
    }

    /// The "systemGray4" asset catalog image.
    static var systemGray4: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray4)
#else
        .init()
#endif
    }

    /// The "systemGray5" asset catalog image.
    static var systemGray5: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray5)
#else
        .init()
#endif
    }

    /// The "systemGray6" asset catalog image.
    static var systemGray6: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGray6)
#else
        .init()
#endif
    }

    /// The "systemGreen" asset catalog image.
    static var systemGreen: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGreen)
#else
        .init()
#endif
    }

    /// The "systemGroupedBackground" asset catalog image.
    static var systemGroupedBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemGroupedBackground)
#else
        .init()
#endif
    }

    /// The "systemIndigo" asset catalog image.
    static var systemIndigo: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemIndigo)
#else
        .init()
#endif
    }

    /// The "systemMint" asset catalog image.
    static var systemMint: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemMint)
#else
        .init()
#endif
    }

    /// The "systemOrange" asset catalog image.
    static var systemOrange: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemOrange)
#else
        .init()
#endif
    }

    /// The "systemPink" asset catalog image.
    static var systemPink: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemPink)
#else
        .init()
#endif
    }

    /// The "systemPurple" asset catalog image.
    static var systemPurple: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemPurple)
#else
        .init()
#endif
    }

    /// The "systemRed" asset catalog image.
    static var systemRed: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemRed)
#else
        .init()
#endif
    }

    /// The "systemTeal" asset catalog image.
    static var systemTeal: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemTeal)
#else
        .init()
#endif
    }

    /// The "systemYellow" asset catalog image.
    static var systemYellow: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .systemYellow)
#else
        .init()
#endif
    }

    /// The "teal" asset catalog image.
    static var teal: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .teal)
#else
        .init()
#endif
    }

    /// The "tertiaryLabel" asset catalog image.
    static var tertiaryLabel: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tertiaryLabel)
#else
        .init()
#endif
    }

    /// The "tertiarySystemBackground" asset catalog image.
    static var tertiarySystemBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tertiarySystemBackground)
#else
        .init()
#endif
    }

    /// The "tertiarySystemFill" asset catalog image.
    static var tertiarySystemFill: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tertiarySystemFill)
#else
        .init()
#endif
    }

    /// The "tertiarySystemGroupedBackground" asset catalog image.
    static var tertiarySystemGroupedBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tertiarySystemGroupedBackground)
#else
        .init()
#endif
    }

    /// The "textBackgroundColor" asset catalog image.
    static var textBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .textBackground)
#else
        .init()
#endif
    }

    /// The "textColor" asset catalog image.
    static var text: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .text)
#else
        .init()
#endif
    }

    /// The "tintColor" asset catalog image.
    static var tint: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .tint)
#else
        .init()
#endif
    }

    #warning("The \"touchBarAddDetailTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarAddDetailTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarAudioInputMuteTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarAudioInputMuteTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarAudioInputTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarAudioInputTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarAudioOutputMuteTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarAudioOutputMuteTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarAudioOutputVolumeHighTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarAudioOutputVolumeHighTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarAudioOutputVolumeLowTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarAudioOutputVolumeLowTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarAudioOutputVolumeMediumTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarAudioOutputVolumeMediumTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarAudioOutputVolumeOffTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarAudioOutputVolumeOffTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarBookmarksTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarBookmarksTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarColorPickerStrokeName\" image asset name resolves to a conflicting NSImage symbol \"touchBarColorPickerStrokeName\". Try renaming the asset.")

    #warning("The \"touchBarCommunicationAudioTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarCommunicationAudioTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarCommunicationVideoTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarCommunicationVideoTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarEnterFullScreenTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarEnterFullScreenTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarExitFullScreenTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarExitFullScreenTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarFastForwardTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarFastForwardTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarFolderCopyToTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarFolderCopyToTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarFolderMoveToTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarFolderMoveToTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarGoForwardTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarGoForwardTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarNewFolderTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarNewFolderTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarNewMessageTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarNewMessageTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarOpenInBrowserTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarOpenInBrowserTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarPlayPauseTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarPlayPauseTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarQuickLookTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarQuickLookTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarRecordStartTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarRecordStartTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarRecordStopTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarRecordStopTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarRotateLeftTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarRotateLeftTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarRotateRightTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarRotateRightTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarSkipAhead15SecondsTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarSkipAhead15SecondsTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarSkipAhead30SecondsTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarSkipAhead30SecondsTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarSkipAheadTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarSkipAheadTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarSkipBack15SecondsTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarSkipBack15SecondsTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarSkipBack30SecondsTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarSkipBack30SecondsTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarSkipToEndTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarSkipToEndTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarSkipToStartTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarSkipToStartTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarSlideshowTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarSlideshowTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarTextCenterAlignTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarTextCenterAlignTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarTextItalicTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarTextItalicTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarTextJustifiedAlignTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarTextJustifiedAlignTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarTextLeftAlignTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarTextLeftAlignTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarTextRightAlignTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarTextRightAlignTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarTextStrikethroughTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarTextStrikethroughTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarTextUnderlineTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarTextUnderlineTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarUserGroupTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarUserGroupTemplateName\". Try renaming the asset.")

    #warning("The \"touchBarVolumeDownTemplateName\" image asset name resolves to a conflicting NSImage symbol \"touchBarVolumeDownTemplateName\". Try renaming the asset.")

    /// The "transferRepresentation" asset catalog image.
    static var transferRepresentation: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .transferRepresentation)
#else
        .init()
#endif
    }

    #warning("The \"trashEmptyName\" image asset name resolves to a conflicting NSImage symbol \"trashEmptyName\". Try renaming the asset.")

    #warning("The \"trashFullName\" image asset name resolves to a conflicting NSImage symbol \"trashFullName\". Try renaming the asset.")

    /// The "underPageBackgroundColor" asset catalog image.
    static var underPageBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .underPageBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedContentBackgroundColor" asset catalog image.
    static var unemphasizedSelectedContentBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .unemphasizedSelectedContentBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedTextBackgroundColor" asset catalog image.
    static var unemphasizedSelectedTextBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .unemphasizedSelectedTextBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedTextColor" asset catalog image.
    static var unemphasizedSelectedText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .unemphasizedSelectedText)
#else
        .init()
#endif
    }

    #warning("The \"userGroupName\" image asset name resolves to a conflicting NSImage symbol \"userGroupName\". Try renaming the asset.")

    #warning("The \"userGuestName\" image asset name resolves to a conflicting NSImage symbol \"userGuestName\". Try renaming the asset.")

    #warning("The \"userName\" image asset name resolves to a conflicting NSImage symbol \"userName\". Try renaming the asset.")

    /// The "white" asset catalog image.
    static var white: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .white)
#else
        .init()
#endif
    }

    /// The "windowBackgroundColor" asset catalog image.
    static var windowBackground: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .windowBackground)
#else
        .init()
#endif
    }

    /// The "windowFrameColor" asset catalog image.
    static var windowFrame: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .windowFrame)
#else
        .init()
#endif
    }

    /// The "windowFrameTextColor" asset catalog image.
    static var windowFrameText: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .windowFrameText)
#else
        .init()
#endif
    }

    /// The "yellow" asset catalog image.
    static var yellow: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .yellow)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// The "accentColor" asset catalog image.
    static var accent: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .accent)
#else
        .init()
#endif
    }

    #warning("The \"actions\" image asset name resolves to a conflicting UIImage symbol \"actions\". Try renaming the asset.")

    #warning("The \"add\" image asset name resolves to a conflicting UIImage symbol \"add\". Try renaming the asset.")

    /// The "addTemplateName" asset catalog image.
    static var addTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .addTemplateName)
#else
        .init()
#endif
    }

    /// The "advancedName" asset catalog image.
    static var advancedName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .advancedName)
#else
        .init()
#endif
    }

    /// The "alternateSelectedControlColor" asset catalog image.
    static var alternateSelectedControl: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .alternateSelectedControl)
#else
        .init()
#endif
    }

    /// The "alternateSelectedControlTextColor" asset catalog image.
    static var alternateSelectedControlText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .alternateSelectedControlText)
#else
        .init()
#endif
    }

    /// The "alternatingContentBackgroundColors" asset catalog image.
    static var alternatingContentBackgroundColors: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .alternatingContentBackgroundColors)
#else
        .init()
#endif
    }

    /// The "black" asset catalog image.
    static var black: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .black)
#else
        .init()
#endif
    }

    /// The "blue" asset catalog image.
    static var blue: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .blue)
#else
        .init()
#endif
    }

    /// The "bonjourName" asset catalog image.
    static var bonjourName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .bonjourName)
#else
        .init()
#endif
    }

    /// The "brown" asset catalog image.
    static var brown: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .brown)
#else
        .init()
#endif
    }

    /// The "buttonFontSize" asset catalog image.
    static var buttonFontSize: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .buttonFontSize)
#else
        .init()
#endif
    }

    /// The "cautionName" asset catalog image.
    static var cautionName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .cautionName)
#else
        .init()
#endif
    }

    #warning("The \"checkmark\" image asset name resolves to a conflicting UIImage symbol \"checkmark\". Try renaming the asset.")

    /// The "clear" asset catalog image.
    static var clear: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .clear)
#else
        .init()
#endif
    }

    /// The "color" asset catalog image.
    static var color: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .color)
#else
        .init()
#endif
    }

    /// The "colorPanelName" asset catalog image.
    static var colorPanelName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .colorPanelName)
#else
        .init()
#endif
    }

    /// The "computerName" asset catalog image.
    static var computerName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .computerName)
#else
        .init()
#endif
    }

    /// The "controlAccentColor" asset catalog image.
    static var controlAccent: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .controlAccent)
#else
        .init()
#endif
    }

    /// The "controlAlternatingRowBackgroundColors" asset catalog image.
    static var controlAlternatingRowBackgroundColors: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .controlAlternatingRowBackgroundColors)
#else
        .init()
#endif
    }

    /// The "controlBackgroundColor" asset catalog image.
    static var controlBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .controlBackground)
#else
        .init()
#endif
    }

    /// The "controlColor" asset catalog image.
    static var control: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .control)
#else
        .init()
#endif
    }

    /// The "controlDarkShadowColor" asset catalog image.
    static var controlDarkShadow: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .controlDarkShadow)
#else
        .init()
#endif
    }

    /// The "controlHighlightColor" asset catalog image.
    static var controlHighlight: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .controlHighlight)
#else
        .init()
#endif
    }

    /// The "controlLightHighlightColor" asset catalog image.
    static var controlLightHighlight: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .controlLightHighlight)
#else
        .init()
#endif
    }

    /// The "controlShadowColor" asset catalog image.
    static var controlShadow: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .controlShadow)
#else
        .init()
#endif
    }

    /// The "controlTextColor" asset catalog image.
    static var controlText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .controlText)
#else
        .init()
#endif
    }

    /// The "currentControlTint" asset catalog image.
    static var currentControlTint: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .currentControlTint)
#else
        .init()
#endif
    }

    /// The "cyan" asset catalog image.
    static var cyan: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .cyan)
#else
        .init()
#endif
    }

    /// The "darkGray" asset catalog image.
    static var darkGray: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .darkGray)
#else
        .init()
#endif
    }

    /// The "darkText" asset catalog image.
    static var darkText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .darkText)
#else
        .init()
#endif
    }

    /// The "disabledControlTextColor" asset catalog image.
    static var disabledControlText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .disabledControlText)
#else
        .init()
#endif
    }

    /// The "everyoneName" asset catalog image.
    static var everyoneName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .everyoneName)
#else
        .init()
#endif
    }

    /// The "fV" asset catalog image.
    static var fV: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .fV)
#else
        .init()
#endif
    }

    /// The "findHighlightColor" asset catalog image.
    static var findHighlight: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .findHighlight)
#else
        .init()
#endif
    }

    /// The "folderName" asset catalog image.
    static var folderName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .folderName)
#else
        .init()
#endif
    }

    /// The "folderSmartName" asset catalog image.
    static var folderSmartName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .folderSmartName)
#else
        .init()
#endif
    }

    /// The "followLinkFreestandingTemplateName" asset catalog image.
    static var followLinkFreestandingTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .followLinkFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "fontPanelName" asset catalog image.
    static var fontPanelName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .fontPanelName)
#else
        .init()
#endif
    }

    /// The "gray" asset catalog image.
    static var gray: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gray)
#else
        .init()
#endif
    }

    /// The "green" asset catalog image.
    static var green: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .green)
#else
        .init()
#endif
    }

    /// The "gridColor" asset catalog image.
    static var grid: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .grid)
#else
        .init()
#endif
    }

    /// The "groupTableViewBackground" asset catalog image.
    static var groupTableViewBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .groupTableViewBackground)
#else
        .init()
#endif
    }

    /// The "headerColor" asset catalog image.
    static var header: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .header)
#else
        .init()
#endif
    }

    /// The "headerTextColor" asset catalog image.
    static var headerText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .headerText)
#else
        .init()
#endif
    }

    /// The "highlightColor" asset catalog image.
    static var highlight: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .highlight)
#else
        .init()
#endif
    }

    /// The "ignoresAlpha" asset catalog image.
    static var ignoresAlpha: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .ignoresAlpha)
#else
        .init()
#endif
    }

    /// The "image" asset catalog image.
    static var image: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .image)
#else
        .init()
#endif
    }

    /// The "imageTypes" asset catalog image.
    static var imageTypes: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .imageTypes)
#else
        .init()
#endif
    }

    /// The "indigo" asset catalog image.
    static var indigo: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .indigo)
#else
        .init()
#endif
    }

    /// The "infoName" asset catalog image.
    static var infoName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .infoName)
#else
        .init()
#endif
    }

    /// The "invalidDataFreestandingTemplateName" asset catalog image.
    static var invalidDataFreestandingTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .invalidDataFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "keyboardFocusIndicatorColor" asset catalog image.
    static var keyboardFocusIndicator: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .keyboardFocusIndicator)
#else
        .init()
#endif
    }

    /// The "knobColor" asset catalog image.
    static var knob: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .knob)
#else
        .init()
#endif
    }

    /// The "label" asset catalog image.
    static var label: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .label)
#else
        .init()
#endif
    }

    /// The "labelFontSize" asset catalog image.
    static var labelFontSize: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .labelFontSize)
#else
        .init()
#endif
    }

    /// The "leftFacingTriangleTemplateName" asset catalog image.
    static var leftFacingTriangleTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .leftFacingTriangleTemplateName)
#else
        .init()
#endif
    }

    /// The "lightGray" asset catalog image.
    static var lightGray: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .lightGray)
#else
        .init()
#endif
    }

    /// The "lightText" asset catalog image.
    static var lightText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .lightText)
#else
        .init()
#endif
    }

    /// The "link" asset catalog image.
    static var link: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .link)
#else
        .init()
#endif
    }

    /// The "magenta" asset catalog image.
    static var magenta: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .magenta)
#else
        .init()
#endif
    }

    /// The "mint" asset catalog image.
    static var mint: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .mint)
#else
        .init()
#endif
    }

    /// The "mobileMeName" asset catalog image.
    static var mobileMeName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .mobileMeName)
#else
        .init()
#endif
    }

    /// The "networkName" asset catalog image.
    static var networkName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .networkName)
#else
        .init()
#endif
    }

    /// The "opaqueSeparator" asset catalog image.
    static var opaqueSeparator: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .opaqueSeparator)
#else
        .init()
#endif
    }

    /// The "orange" asset catalog image.
    static var orange: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .orange)
#else
        .init()
#endif
    }

    /// The "p3" asset catalog image.
    static var p3: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .p3)
#else
        .init()
#endif
    }

    /// The "pink" asset catalog image.
    static var pink: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .pink)
#else
        .init()
#endif
    }

    /// The "placeholderText" asset catalog image.
    static var placeholderText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .placeholderText)
#else
        .init()
#endif
    }

    /// The "primary" asset catalog image.
    static var primary: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .primary)
#else
        .init()
#endif
    }

    /// The "purple" asset catalog image.
    static var purple: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .purple)
#else
        .init()
#endif
    }

    /// The "quaternaryLabel" asset catalog image.
    static var quaternaryLabel: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .quaternaryLabel)
#else
        .init()
#endif
    }

    /// The "quaternarySystemFill" asset catalog image.
    static var quaternarySystemFill: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .quaternarySystemFill)
#else
        .init()
#endif
    }

    /// The "red" asset catalog image.
    static var red: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .red)
#else
        .init()
#endif
    }

    /// The "refreshFreestandingTemplateName" asset catalog image.
    static var refreshFreestandingTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .refreshFreestandingTemplateName)
#else
        .init()
#endif
    }

    #warning("The \"remove\" image asset name resolves to a conflicting UIImage symbol \"remove\". Try renaming the asset.")

    /// The "revealFreestandingTemplateName" asset catalog image.
    static var revealFreestandingTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .revealFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "rightFacingTriangleTemplateName" asset catalog image.
    static var rightFacingTriangleTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .rightFacingTriangleTemplateName)
#else
        .init()
#endif
    }

    /// The "scrollBarColor" asset catalog image.
    static var scrollBar: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .scrollBar)
#else
        .init()
#endif
    }

    /// The "scrubberTexturedBackground" asset catalog image.
    static var scrubberTexturedBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .scrubberTexturedBackground)
#else
        .init()
#endif
    }

    /// The "secondary" asset catalog image.
    static var secondary: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .secondary)
#else
        .init()
#endif
    }

    /// The "secondaryLabel" asset catalog image.
    static var secondaryLabel: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .secondaryLabel)
#else
        .init()
#endif
    }

    /// The "secondarySelectedControlColor" asset catalog image.
    static var secondarySelectedControl: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .secondarySelectedControl)
#else
        .init()
#endif
    }

    /// The "secondarySystemBackground" asset catalog image.
    static var secondarySystemBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .secondarySystemBackground)
#else
        .init()
#endif
    }

    /// The "secondarySystemFill" asset catalog image.
    static var secondarySystemFill: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .secondarySystemFill)
#else
        .init()
#endif
    }

    /// The "secondarySystemGroupedBackground" asset catalog image.
    static var secondarySystemGroupedBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .secondarySystemGroupedBackground)
#else
        .init()
#endif
    }

    /// The "selectedContentBackgroundColor" asset catalog image.
    static var selectedContentBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectedContentBackground)
#else
        .init()
#endif
    }

    /// The "selectedControlColor" asset catalog image.
    static var selectedControl: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectedControl)
#else
        .init()
#endif
    }

    /// The "selectedControlTextColor" asset catalog image.
    static var selectedControlText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectedControlText)
#else
        .init()
#endif
    }

    /// The "selectedKnobColor" asset catalog image.
    static var selectedKnob: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectedKnob)
#else
        .init()
#endif
    }

    /// The "selectedMenuItemColor" asset catalog image.
    static var selectedMenuItem: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectedMenuItem)
#else
        .init()
#endif
    }

    /// The "selectedMenuItemTextColor" asset catalog image.
    static var selectedMenuItemText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectedMenuItemText)
#else
        .init()
#endif
    }

    /// The "selectedTextBackgroundColor" asset catalog image.
    static var selectedTextBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectedTextBackground)
#else
        .init()
#endif
    }

    /// The "selectedTextColor" asset catalog image.
    static var selectedText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectedText)
#else
        .init()
#endif
    }

    /// The "separator" asset catalog image.
    static var separator: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .separator)
#else
        .init()
#endif
    }

    /// The "shadowColor" asset catalog image.
    static var shadow: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .shadow)
#else
        .init()
#endif
    }

    /// The "smallSystemFontSize" asset catalog image.
    static var smallSystemFontSize: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .smallSystemFontSize)
#else
        .init()
#endif
    }

    /// The "statusNoneName" asset catalog image.
    static var statusNoneName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .statusNoneName)
#else
        .init()
#endif
    }

    /// The "statusPartiallyAvailableName" asset catalog image.
    static var statusPartiallyAvailableName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .statusPartiallyAvailableName)
#else
        .init()
#endif
    }

    /// The "stopProgressFreestandingTemplateName" asset catalog image.
    static var stopProgressFreestandingTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .stopProgressFreestandingTemplateName)
#else
        .init()
#endif
    }

    /// The "systemBackground" asset catalog image.
    static var systemBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemBackground)
#else
        .init()
#endif
    }

    /// The "systemBlue" asset catalog image.
    static var systemBlue: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemBlue)
#else
        .init()
#endif
    }

    /// The "systemBrown" asset catalog image.
    static var systemBrown: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemBrown)
#else
        .init()
#endif
    }

    /// The "systemColorsDidChangeNotification" asset catalog image.
    static var systemColorsDidChangeNotification: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemColorsDidChangeNotification)
#else
        .init()
#endif
    }

    /// The "systemCyan" asset catalog image.
    static var systemCyan: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemCyan)
#else
        .init()
#endif
    }

    /// The "systemFill" asset catalog image.
    static var systemFill: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemFill)
#else
        .init()
#endif
    }

    /// The "systemFontSize" asset catalog image.
    static var systemFontSize: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemFontSize)
#else
        .init()
#endif
    }

    /// The "systemGray" asset catalog image.
    static var systemGray: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemGray)
#else
        .init()
#endif
    }

    /// The "systemGray2" asset catalog image.
    static var systemGray2: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemGray2)
#else
        .init()
#endif
    }

    /// The "systemGray3" asset catalog image.
    static var systemGray3: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemGray3)
#else
        .init()
#endif
    }

    /// The "systemGray4" asset catalog image.
    static var systemGray4: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemGray4)
#else
        .init()
#endif
    }

    /// The "systemGray5" asset catalog image.
    static var systemGray5: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemGray5)
#else
        .init()
#endif
    }

    /// The "systemGray6" asset catalog image.
    static var systemGray6: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemGray6)
#else
        .init()
#endif
    }

    /// The "systemGreen" asset catalog image.
    static var systemGreen: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemGreen)
#else
        .init()
#endif
    }

    /// The "systemGroupedBackground" asset catalog image.
    static var systemGroupedBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemGroupedBackground)
#else
        .init()
#endif
    }

    /// The "systemIndigo" asset catalog image.
    static var systemIndigo: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemIndigo)
#else
        .init()
#endif
    }

    /// The "systemMint" asset catalog image.
    static var systemMint: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemMint)
#else
        .init()
#endif
    }

    /// The "systemOrange" asset catalog image.
    static var systemOrange: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemOrange)
#else
        .init()
#endif
    }

    /// The "systemPink" asset catalog image.
    static var systemPink: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemPink)
#else
        .init()
#endif
    }

    /// The "systemPurple" asset catalog image.
    static var systemPurple: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemPurple)
#else
        .init()
#endif
    }

    /// The "systemRed" asset catalog image.
    static var systemRed: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemRed)
#else
        .init()
#endif
    }

    /// The "systemTeal" asset catalog image.
    static var systemTeal: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemTeal)
#else
        .init()
#endif
    }

    /// The "systemYellow" asset catalog image.
    static var systemYellow: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .systemYellow)
#else
        .init()
#endif
    }

    /// The "teal" asset catalog image.
    static var teal: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .teal)
#else
        .init()
#endif
    }

    /// The "tertiaryLabel" asset catalog image.
    static var tertiaryLabel: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .tertiaryLabel)
#else
        .init()
#endif
    }

    /// The "tertiarySystemBackground" asset catalog image.
    static var tertiarySystemBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .tertiarySystemBackground)
#else
        .init()
#endif
    }

    /// The "tertiarySystemFill" asset catalog image.
    static var tertiarySystemFill: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .tertiarySystemFill)
#else
        .init()
#endif
    }

    /// The "tertiarySystemGroupedBackground" asset catalog image.
    static var tertiarySystemGroupedBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .tertiarySystemGroupedBackground)
#else
        .init()
#endif
    }

    /// The "textBackgroundColor" asset catalog image.
    static var textBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .textBackground)
#else
        .init()
#endif
    }

    /// The "textColor" asset catalog image.
    static var text: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .text)
#else
        .init()
#endif
    }

    /// The "tintColor" asset catalog image.
    static var tint: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .tint)
#else
        .init()
#endif
    }

    /// The "touchBarAddDetailTemplateName" asset catalog image.
    static var touchBarAddDetailTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarAddDetailTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioInputMuteTemplateName" asset catalog image.
    static var touchBarAudioInputMuteTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarAudioInputMuteTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioInputTemplateName" asset catalog image.
    static var touchBarAudioInputTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarAudioInputTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputMuteTemplateName" asset catalog image.
    static var touchBarAudioOutputMuteTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputMuteTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeHighTemplateName" asset catalog image.
    static var touchBarAudioOutputVolumeHighTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputVolumeHighTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeLowTemplateName" asset catalog image.
    static var touchBarAudioOutputVolumeLowTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputVolumeLowTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeMediumTemplateName" asset catalog image.
    static var touchBarAudioOutputVolumeMediumTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputVolumeMediumTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarAudioOutputVolumeOffTemplateName" asset catalog image.
    static var touchBarAudioOutputVolumeOffTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarAudioOutputVolumeOffTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarBookmarksTemplateName" asset catalog image.
    static var touchBarBookmarksTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarBookmarksTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarColorPickerStrokeName" asset catalog image.
    static var touchBarColorPickerStrokeName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarColorPickerStrokeName)
#else
        .init()
#endif
    }

    /// The "touchBarCommunicationAudioTemplateName" asset catalog image.
    static var touchBarCommunicationAudioTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarCommunicationAudioTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarCommunicationVideoTemplateName" asset catalog image.
    static var touchBarCommunicationVideoTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarCommunicationVideoTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarEnterFullScreenTemplateName" asset catalog image.
    static var touchBarEnterFullScreenTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarEnterFullScreenTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarExitFullScreenTemplateName" asset catalog image.
    static var touchBarExitFullScreenTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarExitFullScreenTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFastForwardTemplateName" asset catalog image.
    static var touchBarFastForwardTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarFastForwardTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFolderCopyToTemplateName" asset catalog image.
    static var touchBarFolderCopyToTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarFolderCopyToTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarFolderMoveToTemplateName" asset catalog image.
    static var touchBarFolderMoveToTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarFolderMoveToTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarGoForwardTemplateName" asset catalog image.
    static var touchBarGoForwardTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarGoForwardTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarNewFolderTemplateName" asset catalog image.
    static var touchBarNewFolderTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarNewFolderTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarNewMessageTemplateName" asset catalog image.
    static var touchBarNewMessageTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarNewMessageTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarOpenInBrowserTemplateName" asset catalog image.
    static var touchBarOpenInBrowserTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarOpenInBrowserTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarPlayPauseTemplateName" asset catalog image.
    static var touchBarPlayPauseTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarPlayPauseTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarQuickLookTemplateName" asset catalog image.
    static var touchBarQuickLookTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarQuickLookTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRecordStartTemplateName" asset catalog image.
    static var touchBarRecordStartTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarRecordStartTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRecordStopTemplateName" asset catalog image.
    static var touchBarRecordStopTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarRecordStopTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRotateLeftTemplateName" asset catalog image.
    static var touchBarRotateLeftTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarRotateLeftTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarRotateRightTemplateName" asset catalog image.
    static var touchBarRotateRightTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarRotateRightTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAhead15SecondsTemplateName" asset catalog image.
    static var touchBarSkipAhead15SecondsTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarSkipAhead15SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAhead30SecondsTemplateName" asset catalog image.
    static var touchBarSkipAhead30SecondsTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarSkipAhead30SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipAheadTemplateName" asset catalog image.
    static var touchBarSkipAheadTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarSkipAheadTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipBack15SecondsTemplateName" asset catalog image.
    static var touchBarSkipBack15SecondsTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarSkipBack15SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipBack30SecondsTemplateName" asset catalog image.
    static var touchBarSkipBack30SecondsTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarSkipBack30SecondsTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipToEndTemplateName" asset catalog image.
    static var touchBarSkipToEndTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarSkipToEndTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSkipToStartTemplateName" asset catalog image.
    static var touchBarSkipToStartTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarSkipToStartTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarSlideshowTemplateName" asset catalog image.
    static var touchBarSlideshowTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarSlideshowTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextCenterAlignTemplateName" asset catalog image.
    static var touchBarTextCenterAlignTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarTextCenterAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextItalicTemplateName" asset catalog image.
    static var touchBarTextItalicTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarTextItalicTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextJustifiedAlignTemplateName" asset catalog image.
    static var touchBarTextJustifiedAlignTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarTextJustifiedAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextLeftAlignTemplateName" asset catalog image.
    static var touchBarTextLeftAlignTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarTextLeftAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextRightAlignTemplateName" asset catalog image.
    static var touchBarTextRightAlignTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarTextRightAlignTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextStrikethroughTemplateName" asset catalog image.
    static var touchBarTextStrikethroughTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarTextStrikethroughTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarTextUnderlineTemplateName" asset catalog image.
    static var touchBarTextUnderlineTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarTextUnderlineTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarUserGroupTemplateName" asset catalog image.
    static var touchBarUserGroupTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarUserGroupTemplateName)
#else
        .init()
#endif
    }

    /// The "touchBarVolumeDownTemplateName" asset catalog image.
    static var touchBarVolumeDownTemplateName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .touchBarVolumeDownTemplateName)
#else
        .init()
#endif
    }

    /// The "transferRepresentation" asset catalog image.
    static var transferRepresentation: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .transferRepresentation)
#else
        .init()
#endif
    }

    /// The "trashEmptyName" asset catalog image.
    static var trashEmptyName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .trashEmptyName)
#else
        .init()
#endif
    }

    /// The "trashFullName" asset catalog image.
    static var trashFullName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .trashFullName)
#else
        .init()
#endif
    }

    /// The "underPageBackgroundColor" asset catalog image.
    static var underPageBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .underPageBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedContentBackgroundColor" asset catalog image.
    static var unemphasizedSelectedContentBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .unemphasizedSelectedContentBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedTextBackgroundColor" asset catalog image.
    static var unemphasizedSelectedTextBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .unemphasizedSelectedTextBackground)
#else
        .init()
#endif
    }

    /// The "unemphasizedSelectedTextColor" asset catalog image.
    static var unemphasizedSelectedText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .unemphasizedSelectedText)
#else
        .init()
#endif
    }

    /// The "userGroupName" asset catalog image.
    static var userGroupName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .userGroupName)
#else
        .init()
#endif
    }

    /// The "userGuestName" asset catalog image.
    static var userGuestName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .userGuestName)
#else
        .init()
#endif
    }

    /// The "userName" asset catalog image.
    static var userName: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .userName)
#else
        .init()
#endif
    }

    /// The "white" asset catalog image.
    static var white: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .white)
#else
        .init()
#endif
    }

    /// The "windowBackgroundColor" asset catalog image.
    static var windowBackground: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .windowBackground)
#else
        .init()
#endif
    }

    /// The "windowFrameColor" asset catalog image.
    static var windowFrame: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .windowFrame)
#else
        .init()
#endif
    }

    /// The "windowFrameTextColor" asset catalog image.
    static var windowFrameText: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .windowFrameText)
#else
        .init()
#endif
    }

    /// The "yellow" asset catalog image.
    static var yellow: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .yellow)
#else
        .init()
#endif
    }

}
#endif

// MARK: - Thinnable Asset Support -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ColorResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if AppKit.NSColor(named: NSColor.Name(thinnableName), bundle: bundle) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIColor(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}
#endif

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ImageResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if bundle.image(forResource: NSImage.Name(thinnableName)) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIImage(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

