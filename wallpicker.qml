import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Widgets

ShellRoot {
    id: shell

    readonly property string homeDir: Quickshell.env("HOME")
    readonly property string wallpapersDir: "/home/archy/wallDir"
    readonly property string configDir: homeDir + "/.config/quickshell/wallpicker"
    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (homeDir + "/.cache")) + "/wallpicker"
    readonly property string thumbsDir: cacheDir + "/thumbs"
    readonly property string applyScript: configDir + "/apply-wallpaper.sh"
    readonly property string settingsPath: configDir + "/settings.json"
    readonly property string colorsPath: cacheDir + "/colors.json"
    readonly property bool isRu: Quickshell.env("LANG").startsWith("ru")

    property bool settingsReady: false
    property int thumbRevision: 0

    // Matugen palette state
    property bool hasMatugenColors: false
    property color matPrimary: "#89b4fa"
    property color matOnPrimary: "#11111b"
    property color matSecondary: "#cba6f7"
    property color matSurface: "#1b1d24"
    property color matSurfaceHigh: "#262934"
    property color matOnSurface: "#ffffff"
    property color matOnSurfaceVariant: "#a6adc8"
    property color matOutline: "#585b70"

    readonly property bool useMatugenTheme: settings.matugenEnabled && hasMatugenColors

    readonly property color themeBackdrop: useMatugenTheme
        ? (settings.matugenMode === "light"
            ? Qt.rgba(matSurface.r, matSurface.g, matSurface.b, 0.76)
            : Qt.rgba(matSurface.r * 0.35, matSurface.g * 0.35, matSurface.b * 0.35, 0.78))
        : "#aa0c0d10"
    readonly property color themePanel: useMatugenTheme
        ? Qt.rgba(matSurface.r, matSurface.g, matSurface.b, 0.94)
        : "#e61b1d24"
    readonly property color themePanelHigh: useMatugenTheme
        ? Qt.rgba(matSurfaceHigh.r, matSurfaceHigh.g, matSurfaceHigh.b, 0.98)
        : "#f0252834"
    readonly property color themeAccent: useMatugenTheme ? matPrimary : "#ffffff"
    readonly property color themeOnAccent: useMatugenTheme ? matOnPrimary : "#11111b"
    readonly property color themeText: useMatugenTheme ? matOnSurface : "#ffffff"
    readonly property color themeTextMuted: useMatugenTheme ? matOnSurfaceVariant : "#99ffffff"
    readonly property color themeBorder: useMatugenTheme
        ? Qt.rgba(matOutline.r, matOutline.g, matOutline.b, 0.45)
        : "#33ffffff"
    readonly property color themePillInactive: Qt.rgba(themeText.r, themeText.g, themeText.b, 0.08)
    readonly property color themeSwitchTrackOff: Qt.rgba(themeText.r, themeText.g, themeText.b, 0.18)

    readonly property var tr: isRu ? ({
        searchPlaceholder: "Поиск обоев... (нажми /)",
        hintCarousel: "← / → или колесо — листать  •  Enter / клик — применить  •  / — поиск  •  L — вид  •  S — настройки  •  Esc — выход",
        hintGrid: "←↑↓→ или колесо — выбор  •  Enter / клик — применить  •  / — поиск  •  L — вид  •  S — настройки  •  Esc — выход",
        empty: "Обои не найдены в ",
        settingsTitle: "Настройки",
        layoutSection: "Расположение обоев",
        layoutCarousel: "Карусель",
        layoutGrid: "Плитка",
        layoutColumns: "Столбцы",
        transitionSection: "Анимация смены обоев",
        durationLabel: "Длительность",
        transFade: "Растворение",
        transWipe: "Шторка",
        transCurtain: "От центра",
        transSlideLeft: "Сдвиг",
        transSlideUp: "Снизу",
        transZoom: "Масштаб",
        transNone: "Нет",
        matugenSection: "Matugen (цвета темы)",
        matugenEnable: "Генерировать палитру Matugen",
        matugenSystem: "Перекрашивать систему и панели",
        matugenDark: "Тёмная",
        matugenLight: "Светлая",
        matugenRefresh: "Обновить палитру",
        animatedSection: "Анимированные обои",
        muteVideo: "Отключить звук в видео",
        livePreview: "Живой предпросмотр видео",
        videoBadge: "ВИДЕО",
        gifBadge: "GIF"
    }) : ({
        searchPlaceholder: "Search wallpapers... (press /)",
        hintCarousel: "← / → or scroll — browse  •  Enter / click — apply  •  / — search  •  L — layout  •  S — settings  •  Esc — exit",
        hintGrid: "←↑↓→ or scroll — select  •  Enter / click — apply  •  / — search  •  L — layout  •  S — settings  •  Esc — exit",
        empty: "No wallpapers found in ",
        settingsTitle: "Settings",
        layoutSection: "Wallpaper Layout",
        layoutCarousel: "Carousel",
        layoutGrid: "Grid",
        layoutColumns: "Columns",
        transitionSection: "Wallpaper Transition",
        durationLabel: "Duration",
        transFade: "Fade",
        transWipe: "Wipe",
        transCurtain: "Center",
        transSlideLeft: "Slide",
        transSlideUp: "Slide Up",
        transZoom: "Zoom",
        transNone: "None",
        matugenSection: "Matugen (Theme Colors)",
        matugenEnable: "Generate Matugen palette",
        matugenSystem: "Theme system & panels (KDE / GTK)",
        matugenDark: "Dark",
        matugenLight: "Light",
        matugenRefresh: "Refresh palette",
        animatedSection: "Animated Wallpapers",
        muteVideo: "Mute video wallpapers",
        livePreview: "Live video preview",
        videoBadge: "VIDEO",
        gifBadge: "GIF"
    })

    readonly property var layoutOptions: [
        { id: "carousel", label: tr.layoutCarousel },
        { id: "grid", label: tr.layoutGrid },
        { id: "columns", label: tr.layoutColumns }
    ]

    readonly property var transitionOptions: [
        { id: "fade", label: tr.transFade },
        { id: "wipe", label: tr.transWipe },
        { id: "curtain", label: tr.transCurtain },
        { id: "slideLeft", label: tr.transSlideLeft },
        { id: "slideUp", label: tr.transSlideUp },
        { id: "zoom", label: tr.transZoom },
        { id: "none", label: tr.transNone }
    ]

    readonly property var durationOptions: [300, 600, 1000, 1500]

    readonly property var schemeOptions: [
        { id: "scheme-tonal-spot", label: "Tonal Spot" },
        { id: "scheme-vibrant", label: "Vibrant" },
        { id: "scheme-expressive", label: "Expressive" },
        { id: "scheme-fidelity", label: "Fidelity" },
        { id: "scheme-content", label: "Content" },
        { id: "scheme-monochrome", label: "Mono" }
    ]

    function isVideoFile(name) {
        const lower = (name || "").toLowerCase();
        return /\.(mp4|webm|mkv|mov|avi|m4v)$/.test(lower);
    }

    function isAnimatedImageFile(name) {
        const lower = (name || "").toLowerCase();
        return /\.(gif|webp)$/.test(lower);
    }

    function isGifFile(name) {
        return (name || "").toLowerCase().endsWith(".gif");
    }

    function urlToPath(fileUrl) {
        if (!fileUrl) return "";
        let s = fileUrl.toString();
        if (s.startsWith("file://")) {
            s = decodeURIComponent(s.substring(7));
        }
        return s;
    }

    function parseMatugenColors(rawText) {
        if (!rawText || rawText.trim() === "") return;
        try {
            const parsed = JSON.parse(rawText);
            const c = parsed.colors;
            if (!c) return;
            if (c.primary && c.primary.default) matPrimary = c.primary.default.color;
            if (c.on_primary && c.on_primary.default) matOnPrimary = c.on_primary.default.color;
            if (c.secondary && c.secondary.default) matSecondary = c.secondary.default.color;
            if (c.surface_container && c.surface_container.default) {
                matSurface = c.surface_container.default.color;
            } else if (c.surface && c.surface.default) {
                matSurface = c.surface.default.color;
            }
            if (c.surface_container_high && c.surface_container_high.default) {
                matSurfaceHigh = c.surface_container_high.default.color;
            }
            if (c.on_surface && c.on_surface.default) matOnSurface = c.on_surface.default.color;
            if (c.on_surface_variant && c.on_surface_variant.default) matOnSurfaceVariant = c.on_surface_variant.default.color;
            if (c.outline && c.outline.default) matOutline = c.outline.default.color;
            hasMatugenColors = true;
        } catch (e) {
            // Ignore partial/invalid JSON during atomic replacement
        }
    }

    function cycleLayout() {
        if (settings.layoutMode === "carousel") settings.layoutMode = "grid";
        else if (settings.layoutMode === "grid") settings.layoutMode = "columns";
        else settings.layoutMode = "carousel";
    }

    function refreshMatugen(optionalUrl) {
        if (!settings.matugenEnabled) return;
        const targetPath = optionalUrl ? urlToPath(optionalUrl) : "";
        matugenProc.command = [
            shell.applyScript,
            "matugen",
            targetPath,
            settings.matugenMode,
            settings.matugenScheme,
            settings.matugenSystemTheme ? "true" : "false"
        ];
        matugenProc.running = true;
    }

    FileView {
        id: settingsFile
        path: shell.settingsPath
        blockLoading: true
        printErrors: false
        onLoadFailed: {
            Qt.callLater(function() {
                if (shell.settingsReady) settingsFile.writeAdapter();
            });
        }
        adapter: JsonAdapter {
            id: settings
            property string layoutMode: "carousel"
            property string transitionType: "fade"
            property int transitionDuration: 600
            property bool matugenEnabled: true
            property bool matugenSystemTheme: true
            property string matugenMode: "dark"
            property string matugenScheme: "scheme-tonal-spot"
            property bool muteVideo: true
            property bool liveVideoPreview: true

            onLayoutModeChanged: if (shell.settingsReady) settingsSaveTimer.restart()
            onTransitionTypeChanged: if (shell.settingsReady) settingsSaveTimer.restart()
            onTransitionDurationChanged: if (shell.settingsReady) settingsSaveTimer.restart()
            onMatugenEnabledChanged: if (shell.settingsReady) settingsSaveTimer.restart()
            onMatugenSystemThemeChanged: {
                if (shell.settingsReady) {
                    settingsSaveTimer.restart();
                    if (matugenSystemTheme) shell.refreshMatugen("");
                }
            }
            onMatugenModeChanged: {
                if (shell.settingsReady) {
                    settingsSaveTimer.restart();
                    shell.refreshMatugen("");
                }
            }
            onMatugenSchemeChanged: {
                if (shell.settingsReady) {
                    settingsSaveTimer.restart();
                    shell.refreshMatugen("");
                }
            }
            onMuteVideoChanged: if (shell.settingsReady) settingsSaveTimer.restart()
            onLiveVideoPreviewChanged: if (shell.settingsReady) settingsSaveTimer.restart()
        }
    }

    Timer {
        id: settingsSaveTimer
        interval: 150
        repeat: false
        onTriggered: settingsFile.writeAdapter()
    }

    FileView {
        id: colorsFile
        path: shell.colorsPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: shell.parseMatugenColors(text())
    }

    Process {
        id: initProc
        command: ["mkdir", "-p", shell.wallpapersDir, shell.thumbsDir, shell.configDir]
        onExited: {
            wallModel.folder = "";
            wallModel.folder = "file://" + shell.wallpapersDir;
            thumbsProc.running = true;
            if (settings.matugenEnabled && !shell.hasMatugenColors) {
                shell.refreshMatugen("");
            }
        }
    }

    Process {
        id: thumbsProc
        command: [shell.applyScript, "thumbs", shell.wallpapersDir]
        onExited: shell.thumbRevision++
    }

    Process {
        id: matugenProc
        onExited: colorsFile.reload()
    }

    Component.onCompleted: {
        settingsReady = true;
        initProc.running = true;
    }

    IpcHandler {
        target: "wallpicker"
        function toggle(): void {
            pickerWindow.visible = !pickerWindow.visible;
        }
    }

    component WallpaperCardContent : Item {
        id: cardContent
        required property url fileUrl
        required property string filePath
        required property string fileName
        required property bool isCurrent
        required property bool isHovered
        required property bool showTitle
        required property int cardRadius
        required property size sourceSizeHint

        readonly property bool isVideo: shell.isVideoFile(fileName)
        readonly property bool isAnimatedImg: shell.isAnimatedImageFile(fileName)
        readonly property bool isGif: shell.isGifFile(fileName)
        readonly property string thumbPath: shell.thumbsDir + "/" + Qt.md5(filePath) + ".jpg"
        readonly property url thumbUrl: "file://" + thumbPath
        readonly property bool playVideoNow: isVideo && settings.liveVideoPreview && pickerWindow.visible && isCurrent

        Connections {
            target: shell
            function onThumbRevisionChanged() {
                if (cardContent.isVideo && staticPreview.status !== Image.Ready) {
                    staticPreview.source = "";
                    staticPreview.source = cardContent.thumbUrl;
                }
            }
        }

        ClippingRectangle {
            anchors.fill: parent
            radius: cardContent.cardRadius
            color: shell.themePanelHigh
            border.width: cardContent.isCurrent ? 2 : (cardContent.isHovered ? 1 : 0)
            border.color: cardContent.isCurrent ? shell.themeAccent : shell.themeBorder

            Behavior on border.color { ColorAnimation { duration: 200 } }

            // Fallback placeholder when video thumbnail is still being generated
            Rectangle {
                anchors.fill: parent
                color: shell.themePanelHigh
                visible: cardContent.isVideo && staticPreview.status !== Image.Ready
                Text {
                    anchors.centerIn: parent
                    text: "▶"
                    color: shell.themeTextMuted
                    font.pixelSize: 28
                }
            }

            Image {
                id: staticPreview
                anchors.fill: parent
                visible: !cardContent.isAnimatedImg
                source: cardContent.isVideo ? cardContent.thumbUrl : cardContent.fileUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                sourceSize: cardContent.sourceSizeHint
            }

            Loader {
                anchors.fill: parent
                active: cardContent.isAnimatedImg
                sourceComponent: AnimatedImage {
                    anchors.fill: parent
                    source: cardContent.fileUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    playing: pickerWindow.visible && (cardContent.isCurrent || cardContent.isHovered)
                }
            }

            Loader {
                id: videoPreviewLoader
                anchors.fill: parent
                active: cardContent.playVideoNow
                sourceComponent: Item {
                    anchors.fill: parent
                    AudioOutput {
                        id: previewAudio
                        muted: true
                        volume: 0.0
                    }
                    MediaPlayer {
                        id: previewPlayer
                        source: cardContent.fileUrl
                        loops: MediaPlayer.Infinite
                        audioOutput: previewAudio
                        videoOutput: previewVideoOut
                        Component.onCompleted: play()
                    }
                    VideoOutput {
                        id: previewVideoOut
                        anchors.fill: parent
                        fillMode: VideoOutput.PreserveAspectCrop
                        visible: previewPlayer.hasVideo && previewPlayer.playbackState !== MediaPlayer.StoppedState
                    }
                }
            }

            // Animated / Video badge
            Rectangle {
                visible: cardContent.isVideo || cardContent.isGif
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 10
                anchors.rightMargin: 10
                height: 22
                width: badgeText.implicitWidth + 14
                radius: 11
                color: "#b3000000"
                border.width: 1
                border.color: "#44ffffff"

                Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: cardContent.isVideo ? ("▶ " + shell.tr.videoBadge) : shell.tr.gifBadge
                    color: "#ffffff"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }
            }

            // Filename footer
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 40
                color: "#a8000000"
                visible: cardContent.showTitle

                Text {
                    anchors.centerIn: parent
                    width: parent.width - 20
                    text: cardContent.fileName
                    color: "#ffffff"
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    elide: Text.ElideMiddle
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }
    }

    component PillButton : Rectangle {
        id: pillBtn
        property string text: ""
        property bool active: false
        property int minWidth: 0
        signal clicked()

        implicitWidth: Math.max(minWidth, pillLabel.implicitWidth + 22)
        implicitHeight: 30
        radius: 15
        color: active ? shell.themeAccent : (pillHover.containsMouse ? shell.themePanelHigh : shell.themePillInactive)
        border.width: 1
        border.color: active ? shell.themeAccent : shell.themeBorder

        Behavior on color { ColorAnimation { duration: 160 } }

        Text {
            id: pillLabel
            anchors.centerIn: parent
            text: pillBtn.text
            color: pillBtn.active ? shell.themeOnAccent : shell.themeText
            font.pixelSize: 12
            font.weight: pillBtn.active ? Font.DemiBold : Font.Normal
        }

        MouseArea {
            id: pillHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pillBtn.clicked()
        }
    }

    component ToggleRow : Item {
        id: toggleRow
        property string label: ""
        property bool checked: false
        signal toggled()

        implicitHeight: 32
        Layout.fillWidth: true

        Text {
            anchors.left: parent.left
            anchors.right: switchTrack.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: toggleRow.label
            color: shell.themeText
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Rectangle {
            id: switchTrack
            width: 42
            height: 24
            radius: 12
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            color: toggleRow.checked ? shell.themeAccent : shell.themeSwitchTrackOff
            border.width: 1
            border.color: toggleRow.checked ? shell.themeAccent : shell.themeBorder

            Behavior on color { ColorAnimation { duration: 160 } }

            Rectangle {
                width: 18
                height: 18
                radius: 9
                anchors.verticalCenter: parent.verticalCenter
                x: toggleRow.checked ? parent.width - width - 3 : 3
                color: toggleRow.checked ? shell.themeOnAccent : shell.themeText

                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toggleRow.toggled()
        }
    }

    PanelWindow {
        id: pickerWindow
        visible: false

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: pickerWindow.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "wallpaper-picker"

        property int selectedIndex: 0
        property bool settingsOpen: false

        onVisibleChanged: {
            if (visible) {
                settingsOpen = false;
                backdrop.forceActiveFocus();
                thumbsProc.running = true;
                syncActiveViewIndex();
            }
        }

        function syncActiveViewIndex() {
            if (wallModel.count <= 0) {
                selectedIndex = 0;
                return;
            }
            if (selectedIndex >= wallModel.count) selectedIndex = wallModel.count - 1;
            if (selectedIndex < 0) selectedIndex = 0;

            if (settings.layoutMode === "carousel") {
                if (carousel.currentIndex !== selectedIndex) carousel.currentIndex = selectedIndex;
            } else if (settings.layoutMode === "grid") {
                if (gridView.currentIndex !== selectedIndex) {
                    gridView.currentIndex = selectedIndex;
                    gridView.positionViewAtIndex(selectedIndex, GridView.Contain);
                }
            } else {
                if (columnsView.currentIndex !== selectedIndex) {
                    columnsView.currentIndex = selectedIndex;
                    columnsView.positionViewAtIndex(selectedIndex, ListView.Center);
                }
            }
        }

        function stepIndex(delta) {
            if (wallModel.count <= 0) return;
            if (settings.layoutMode === "carousel") {
                if (delta < 0) carousel.decrementCurrentIndex();
                else carousel.incrementCurrentIndex();
            } else {
                const next = Math.max(0, Math.min(wallModel.count - 1, selectedIndex + delta));
                selectedIndex = next;
                syncActiveViewIndex();
            }
        }

        Process {
            id: applyProc
            onExited: {
                colorsFile.reload();
                pickerWindow.visible = false;
            }
        }

        function applyWallpaper(fileUrl) {
            if (!fileUrl) return;
            const path = shell.urlToPath(fileUrl);
            if (!path) return;
            applyProc.command = [
                shell.applyScript,
                "apply",
                path,
                settings.transitionType,
                String(settings.transitionDuration),
                settings.muteVideo ? "true" : "false",
                settings.matugenEnabled ? "true" : "false",
                settings.matugenMode,
                settings.matugenScheme,
                settings.matugenSystemTheme ? "true" : "false"
            ];
            applyProc.running = true;
        }

        function applyCurrentSelection() {
            if (wallModel.count > 0 && selectedIndex >= 0 && selectedIndex < wallModel.count) {
                applyWallpaper(wallModel.get(selectedIndex, "fileUrl"));
            }
        }

        FolderListModel {
            id: wallModel
            folder: "file://" + shell.wallpapersDir
            showDirs: false
            sortField: FolderListModel.Name
            nameFilters: {
                const q = searchInput.text.trim();
                const exts = ["jpg", "jpeg", "png", "webp", "bmp", "avif", "gif", "mp4", "webm", "mkv", "mov", "avi", "m4v"];
                return exts.map(function(ext) {
                    return q === "" ? ("*." + ext) : ("*" + q + "*." + ext);
                });
            }
            onCountChanged: Qt.callLater(pickerWindow.syncActiveViewIndex)
        }

        Rectangle {
            id: backdrop
            anchors.fill: parent
            color: shell.themeBackdrop
            focus: true

            Behavior on color { ColorAnimation { duration: 280 } }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (pickerWindow.settingsOpen) {
                        pickerWindow.settingsOpen = false;
                    } else {
                        pickerWindow.visible = false;
                    }
                }
            }

            Keys.onEscapePressed: {
                if (pickerWindow.settingsOpen) {
                    pickerWindow.settingsOpen = false;
                } else {
                    pickerWindow.visible = false;
                }
            }
            Keys.onLeftPressed: {
                if (settings.layoutMode === "grid") gridView.moveCurrentIndexLeft();
                else pickerWindow.stepIndex(-1);
            }
            Keys.onRightPressed: {
                if (settings.layoutMode === "grid") gridView.moveCurrentIndexRight();
                else pickerWindow.stepIndex(1);
            }
            Keys.onUpPressed: {
                if (settings.layoutMode === "grid") gridView.moveCurrentIndexUp();
            }
            Keys.onDownPressed: {
                if (settings.layoutMode === "grid") gridView.moveCurrentIndexDown();
            }
            Keys.onReturnPressed: pickerWindow.applyCurrentSelection()
            Keys.onEnterPressed: pickerWindow.applyCurrentSelection()
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Slash) {
                    searchInput.forceActiveFocus();
                    event.accepted = true;
                } else if (event.key === Qt.Key_S || event.key === Qt.Key_Comma) {
                    pickerWindow.settingsOpen = !pickerWindow.settingsOpen;
                    event.accepted = true;
                } else if (event.key === Qt.Key_L) {
                    shell.cycleLayout();
                    pickerWindow.syncActiveViewIndex();
                    event.accepted = true;
                }
            }

            // Top bar: Search + Layout Cycle + Settings Button
            Row {
                id: topBar
                spacing: 10
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: Math.max(28, parent.height * 0.06)
                z: 30

                Rectangle {
                    id: searchBar
                    width: 340
                    height: 44
                    radius: 22
                    color: shell.themePanel
                    border.color: searchInput.activeFocus ? shell.themeAccent : shell.themeBorder
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 220 } }
                    Behavior on border.color { ColorAnimation { duration: 180 } }

                    TextInput {
                        id: searchInput
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: clearBtn.visible ? 38 : 20
                        verticalAlignment: TextInput.AlignVCenter
                        color: shell.themeText
                        font.pixelSize: 15
                        clip: true

                        Text {
                            anchors.fill: parent
                            verticalAlignment: TextInput.AlignVCenter
                            text: shell.tr.searchPlaceholder
                            color: shell.themeTextMuted
                            font.pixelSize: 14
                            visible: !searchInput.text && !searchInput.activeFocus
                        }

                        Keys.onEscapePressed: {
                            if (text !== "") {
                                text = "";
                            } else {
                                backdrop.forceActiveFocus();
                            }
                        }
                        Keys.onReturnPressed: pickerWindow.applyCurrentSelection()
                        Keys.onDownPressed: backdrop.forceActiveFocus()
                    }

                    Text {
                        id: clearBtn
                        visible: searchInput.text !== ""
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: "✕"
                        color: shell.themeTextMuted
                        font.pixelSize: 14
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                searchInput.text = "";
                                backdrop.forceActiveFocus();
                            }
                        }
                    }
                }

                // Quick layout switcher button
                Rectangle {
                    id: layoutQuickBtn
                    height: 44
                    width: layoutQuickLabel.implicitWidth + 28
                    radius: 22
                    color: layoutQuickArea.containsMouse ? shell.themePanelHigh : shell.themePanel
                    border.width: 1
                    border.color: shell.themeBorder

                    Behavior on color { ColorAnimation { duration: 180 } }

                    Text {
                        id: layoutQuickLabel
                        anchors.centerIn: parent
                        text: {
                            if (settings.layoutMode === "grid") return "⊞  " + shell.tr.layoutGrid;
                            if (settings.layoutMode === "columns") return "▥  " + shell.tr.layoutColumns;
                            return "◫  " + shell.tr.layoutCarousel;
                        }
                        color: shell.themeText
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: layoutQuickArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            shell.cycleLayout();
                            pickerWindow.syncActiveViewIndex();
                            backdrop.forceActiveFocus();
                        }
                    }
                }

                // Settings toggle button
                Rectangle {
                    id: settingsBtn
                    width: 44
                    height: 44
                    radius: 22
                    color: pickerWindow.settingsOpen
                        ? shell.themeAccent
                        : (settingsBtnArea.containsMouse ? shell.themePanelHigh : shell.themePanel)
                    border.width: 1
                    border.color: pickerWindow.settingsOpen ? shell.themeAccent : shell.themeBorder

                    Behavior on color { ColorAnimation { duration: 180 } }

                    Text {
                        anchors.centerIn: parent
                        text: "⚙"
                        color: pickerWindow.settingsOpen ? shell.themeOnAccent : shell.themeText
                        font.pixelSize: 18
                    }

                    MouseArea {
                        id: settingsBtnArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            pickerWindow.settingsOpen = !pickerWindow.settingsOpen;
                            backdrop.forceActiveFocus();
                        }
                    }
                }
            }

            // 1. CAROUSEL VIEW
            PathView {
                id: carousel
                visible: settings.layoutMode === "carousel"
                width: Math.min(parent.width * 0.86, 1320)
                height: 440
                anchors.centerIn: parent
                model: wallModel
                pathItemCount: 5
                preferredHighlightBegin: 0.5
                preferredHighlightEnd: 0.5
                highlightRangeMode: PathView.StrictlyEnforceRange
                highlightMoveDuration: 260
                interactive: true

                onCurrentIndexChanged: {
                    if (visible) pickerWindow.selectedIndex = currentIndex;
                }

                WheelHandler {
                    onWheel: (event) => {
                        if (event.angleDelta.y > 0) carousel.decrementCurrentIndex();
                        else if (event.angleDelta.y < 0) carousel.incrementCurrentIndex();
                    }
                }

                path: Path {
                    startX: 80
                    startY: carousel.height / 2
                    PathAttribute { name: "cardScale"; value: 0.58 }
                    PathAttribute { name: "cardOpacity"; value: 0.45 }
                    PathAttribute { name: "cardZ"; value: 1 }

                    PathLine { x: carousel.width * 0.25; y: carousel.height / 2 }
                    PathAttribute { name: "cardScale"; value: 0.78 }
                    PathAttribute { name: "cardOpacity"; value: 0.80 }
                    PathAttribute { name: "cardZ"; value: 5 }

                    PathLine { x: carousel.width * 0.5; y: carousel.height / 2 }
                    PathAttribute { name: "cardScale"; value: 1.0 }
                    PathAttribute { name: "cardOpacity"; value: 1.0 }
                    PathAttribute { name: "cardZ"; value: 10 }

                    PathLine { x: carousel.width * 0.75; y: carousel.height / 2 }
                    PathAttribute { name: "cardScale"; value: 0.78 }
                    PathAttribute { name: "cardOpacity"; value: 0.80 }
                    PathAttribute { name: "cardZ"; value: 5 }

                    PathLine { x: carousel.width - 80; y: carousel.height / 2 }
                    PathAttribute { name: "cardScale"; value: 0.58 }
                    PathAttribute { name: "cardOpacity"; value: 0.45 }
                    PathAttribute { name: "cardZ"; value: 1 }
                }

                delegate: Item {
                    id: carouselCard
                    required property url fileUrl
                    required property string filePath
                    required property string fileName
                    required property int index

                    width: 640
                    height: 360
                    scale: PathView.cardScale ?? 1.0
                    opacity: PathView.cardOpacity ?? 1.0
                    z: PathView.cardZ ?? 1

                    readonly property bool isCurrent: PathView.isCurrentItem

                    WallpaperCardContent {
                        anchors.fill: parent
                        fileUrl: carouselCard.fileUrl
                        filePath: carouselCard.filePath
                        fileName: carouselCard.fileName
                        isCurrent: carouselCard.isCurrent
                        isHovered: carouselMouse.containsMouse
                        showTitle: carouselCard.isCurrent
                        cardRadius: 20
                        sourceSizeHint: Qt.size(960, 540)
                    }

                    MouseArea {
                        id: carouselMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (carouselCard.isCurrent) {
                                pickerWindow.applyWallpaper(carouselCard.fileUrl);
                            } else {
                                carousel.currentIndex = carouselCard.index;
                            }
                        }
                    }
                }
            }

            // 2. GRID (TILE) VIEW
            Item {
                id: gridContainer
                visible: settings.layoutMode === "grid"
                width: Math.min(parent.width * 0.84, 1280)
                height: Math.min(parent.height * 0.68, 660)
                anchors.centerIn: parent

                readonly property int cols: width >= 1060 ? 4 : (width >= 720 ? 3 : 2)

                GridView {
                    id: gridView
                    anchors.fill: parent
                    clip: true
                    model: wallModel
                    cellWidth: Math.floor(width / gridContainer.cols)
                    cellHeight: Math.floor(cellWidth * 9 / 16) + 12
                    highlightMoveDuration: 180
                    boundsBehavior: Flickable.StopAtBounds

                    onCurrentIndexChanged: {
                        if (gridContainer.visible) pickerWindow.selectedIndex = currentIndex;
                    }

                    delegate: Item {
                        id: gridCard
                        required property url fileUrl
                        required property string filePath
                        required property string fileName
                        required property int index

                        width: gridView.cellWidth
                        height: gridView.cellHeight

                        readonly property bool isCurrent: GridView.isCurrentItem

                        WallpaperCardContent {
                            anchors.fill: parent
                            anchors.margins: 8
                            fileUrl: gridCard.fileUrl
                            filePath: gridCard.filePath
                            fileName: gridCard.fileName
                            isCurrent: gridCard.isCurrent
                            isHovered: gridMouse.containsMouse
                            showTitle: gridCard.isCurrent || gridMouse.containsMouse
                            cardRadius: 14
                            sourceSizeHint: Qt.size(560, 315)
                        }

                        MouseArea {
                            id: gridMouse
                            anchors.fill: parent
                            anchors.margins: 8
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: gridView.currentIndex = gridCard.index
                            onClicked: pickerWindow.applyWallpaper(gridCard.fileUrl)
                        }
                    }
                }
            }

            // 3. COLUMNS VIEW
            Item {
                id: columnsContainer
                visible: settings.layoutMode === "columns"
                width: Math.min(parent.width * 0.88, 1360)
                height: Math.min(parent.height * 0.64, 540)
                anchors.centerIn: parent

                ListView {
                    id: columnsView
                    anchors.fill: parent
                    orientation: ListView.Horizontal
                    spacing: 14
                    clip: true
                    model: wallModel
                    highlightRangeMode: ListView.ApplyRange
                    preferredHighlightBegin: width * 0.35
                    preferredHighlightEnd: width * 0.65
                    highlightMoveDuration: 240

                    onCurrentIndexChanged: {
                        if (columnsContainer.visible) pickerWindow.selectedIndex = currentIndex;
                    }

                    WheelHandler {
                        onWheel: (event) => {
                            if (event.angleDelta.y > 0) pickerWindow.stepIndex(-1);
                            else if (event.angleDelta.y < 0) pickerWindow.stepIndex(1);
                        }
                    }

                    delegate: Item {
                        id: colCard
                        required property url fileUrl
                        required property string filePath
                        required property string fileName
                        required property int index

                        readonly property bool isCurrent: ListView.isCurrentItem

                        height: columnsView.height
                        width: isCurrent ? 310 : 148

                        Behavior on width {
                            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                        }

                        WallpaperCardContent {
                            anchors.fill: parent
                            anchors.topMargin: colCard.isCurrent ? 0 : 22
                            anchors.bottomMargin: colCard.isCurrent ? 0 : 22
                            fileUrl: colCard.fileUrl
                            filePath: colCard.filePath
                            fileName: colCard.fileName
                            isCurrent: colCard.isCurrent
                            isHovered: colMouse.containsMouse
                            showTitle: colCard.isCurrent || colMouse.containsMouse
                            cardRadius: 18
                            sourceSizeHint: Qt.size(640, 960)

                            Behavior on anchors.topMargin { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                            Behavior on anchors.bottomMargin { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        }

                        MouseArea {
                            id: colMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (colCard.isCurrent) {
                                    pickerWindow.applyWallpaper(colCard.fileUrl);
                                } else {
                                    columnsView.currentIndex = colCard.index;
                                }
                            }
                        }
                    }
                }
            }

            // SETTINGS MENU POPOVER
            Rectangle {
                id: settingsPanel
                visible: opacity > 0.01
                opacity: pickerWindow.settingsOpen ? 1.0 : 0.0
                scale: pickerWindow.settingsOpen ? 1.0 : 0.95
                width: 410
                height: Math.min(parent.height - 140, settingsCol.implicitHeight + 36)
                radius: 20
                color: shell.themePanel
                border.width: 1
                border.color: shell.themeBorder
                anchors.top: topBar.bottom
                anchors.topMargin: 14
                anchors.right: topBar.right
                z: 50

                Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 220 } }

                // Absorb clicks inside settings panel
                MouseArea {
                    anchors.fill: parent
                    onClicked: {}
                }

                Flickable {
                    anchors.fill: parent
                    anchors.margins: 18
                    contentHeight: settingsCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: settingsCol
                        width: parent.width
                        spacing: 14

                        // Header
                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: shell.tr.settingsTitle
                                color: shell.themeText
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "✕"
                                color: shell.themeTextMuted
                                font.pixelSize: 14
                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: pickerWindow.settingsOpen = false
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: shell.themeBorder }

                        // 1. Layout Mode
                        Text {
                            text: shell.tr.layoutSection
                            color: shell.themeTextMuted
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 8
                            Repeater {
                                model: shell.layoutOptions
                                PillButton {
                                    required property var modelData
                                    text: modelData.label
                                    active: settings.layoutMode === modelData.id
                                    onClicked: {
                                        settings.layoutMode = modelData.id;
                                        pickerWindow.syncActiveViewIndex();
                                    }
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: shell.themeBorder }

                        // 2. Wallpaper Transition Animation
                        Text {
                            text: shell.tr.transitionSection
                            color: shell.themeTextMuted
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 7
                            Repeater {
                                model: shell.transitionOptions
                                PillButton {
                                    required property var modelData
                                    text: modelData.label
                                    active: settings.transitionType === modelData.id
                                    onClicked: settings.transitionType = modelData.id
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            visible: settings.transitionType !== "none"
                            Text {
                                text: shell.tr.durationLabel
                                color: shell.themeTextMuted
                                font.pixelSize: 12
                                Layout.fillWidth: true
                            }
                            Repeater {
                                model: shell.durationOptions
                                PillButton {
                                    required property int modelData
                                    text: (modelData / 1000.0) + (shell.isRu ? "с" : "s")
                                    active: settings.transitionDuration === modelData
                                    onClicked: settings.transitionDuration = modelData
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: shell.themeBorder }

                        // 3. Matugen
                        Text {
                            text: shell.tr.matugenSection
                            color: shell.themeTextMuted
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        ToggleRow {
                            label: shell.tr.matugenEnable
                            checked: settings.matugenEnabled
                            onToggled: {
                                settings.matugenEnabled = !settings.matugenEnabled;
                                if (settings.matugenEnabled) {
                                    shell.refreshMatugen("");
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            visible: settings.matugenEnabled

                            ToggleRow {
                                label: shell.tr.matugenSystem
                                checked: settings.matugenSystemTheme
                                onToggled: settings.matugenSystemTheme = !settings.matugenSystemTheme
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    text: shell.tr.matugenDark
                                    active: settings.matugenMode === "dark"
                                    onClicked: settings.matugenMode = "dark"
                                }
                                PillButton {
                                    text: shell.tr.matugenLight
                                    active: settings.matugenMode === "light"
                                    onClicked: settings.matugenMode = "light"
                                }
                                Item { Layout.fillWidth: true }
                                PillButton {
                                    text: "↻ " + shell.tr.matugenRefresh
                                    active: false
                                    onClicked: {
                                        if (wallModel.count > 0 && pickerWindow.selectedIndex < wallModel.count) {
                                            shell.refreshMatugen(wallModel.get(pickerWindow.selectedIndex, "fileUrl"));
                                        } else {
                                            shell.refreshMatugen("");
                                        }
                                    }
                                }
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 6
                                Repeater {
                                    model: shell.schemeOptions
                                    PillButton {
                                        required property var modelData
                                        text: modelData.label
                                        active: settings.matugenScheme === modelData.id
                                        onClicked: settings.matugenScheme = modelData.id
                                    }
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: shell.themeBorder }

                        // 4. Animated Wallpapers
                        Text {
                            text: shell.tr.animatedSection
                            color: shell.themeTextMuted
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        ToggleRow {
                            label: shell.tr.muteVideo
                            checked: settings.muteVideo
                            onToggled: settings.muteVideo = !settings.muteVideo
                        }

                        ToggleRow {
                            label: shell.tr.livePreview
                            checked: settings.liveVideoPreview
                            onToggled: settings.liveVideoPreview = !settings.liveVideoPreview
                        }
                    }
                }
            }

            // Bottom Hint Pill
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Math.max(20, parent.height * 0.04)
                z: 20
                height: 34
                width: Math.min(parent.width - 40, hintText.implicitWidth + 32)
                radius: 17
                color: shell.themePanel
                border.width: 1
                border.color: shell.themeBorder

                Behavior on color { ColorAnimation { duration: 220 } }

                Text {
                    id: hintText
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 24, implicitWidth)
                    text: {
                        if (wallModel.count <= 0) return shell.tr.empty + shell.wallpapersDir;
                        return settings.layoutMode === "grid" ? shell.tr.hintGrid : shell.tr.hintCarousel;
                    }
                    color: shell.themeText
                    font.pixelSize: 13
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }
    }
}
