import QtQuick
import QtMultimedia
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    readonly property string configuredSource: root.configuration.WallpaperSource ? String(root.configuration.WallpaperSource) : ""
    readonly property string transitionType: root.configuration.TransitionType ? String(root.configuration.TransitionType) : "fade"
    readonly property int transitionDuration: Math.max(100, root.configuration.TransitionDuration || 600)
    readonly property bool muteVideo: root.configuration.MuteVideo !== undefined ? root.configuration.MuteVideo : true

    property Item currentLayer: null
    property Item outgoingLayer: null
    property Item pendingLayer: null
    property string activeSource: ""

    function isVideoUrl(urlStr) {
        const lower = (urlStr || "").toLowerCase().split("?")[0];
        return /\.(mp4|webm|mkv|mov|avi|m4v)$/.test(lower);
    }

    function isAnimatedImageUrl(urlStr) {
        const lower = (urlStr || "").toLowerCase().split("?")[0];
        return /\.(gif|webp)$/.test(lower);
    }

    function normalizeUrl(src) {
        if (!src) return "";
        if (src.startsWith("/")) return "file://" + src;
        return src;
    }

    function destroyLayer(layer) {
        if (!layer) return;
        if (typeof layer.cleanup === "function") {
            layer.cleanup();
        }
        layer.destroy();
    }

    function finishTransition() {
        if (outgoingLayer) {
            destroyLayer(outgoingLayer);
            outgoingLayer = null;
        }
        if (currentLayer) {
            currentLayer.x = 0;
            currentLayer.y = 0;
            currentLayer.width = Qt.binding(function() { return stage.width; });
            currentLayer.height = Qt.binding(function() { return stage.height; });
            currentLayer.scale = 1.0;
            currentLayer.opacity = 1.0;
            currentLayer.z = 1;
        }
    }

    function startTransition(newLayer) {
        if (transitionAnim.running) {
            transitionAnim.stop();
        }
        if (outgoingLayer) {
            destroyLayer(outgoingLayer);
            outgoingLayer = null;
        }

        const prev = currentLayer;
        const type = (!prev || transitionType === "none") ? "none" : transitionType;

        outgoingLayer = prev;
        currentLayer = newLayer;

        if (outgoingLayer) {
            outgoingLayer.z = 1;
        }
        currentLayer.z = 2;

        if (type === "none") {
            finishTransition();
            return;
        }

        const dur = transitionDuration;
        const w = Math.max(1, stage.width);
        const h = Math.max(1, stage.height);

        // Reset animation properties
        inOpacityAnim.target = null;
        inXAnim.target = null;
        inYAnim.target = null;
        inWAnim.target = null;
        inScaleAnim.target = null;
        outXAnim.target = null;
        outYAnim.target = null;
        outOpacityAnim.target = null;

        if (type === "wipe") {
            currentLayer.centerContent = false;
            currentLayer.x = 0;
            currentLayer.y = 0;
            currentLayer.width = 0;
            currentLayer.height = h;
            currentLayer.opacity = 1.0;

            inWAnim.target = currentLayer;
            inWAnim.from = 0;
            inWAnim.to = w;
            inWAnim.duration = dur;
        } else if (type === "curtain") {
            currentLayer.centerContent = true;
            currentLayer.y = 0;
            currentLayer.width = 0;
            currentLayer.height = h;
            currentLayer.x = w / 2;
            currentLayer.opacity = 1.0;

            inWAnim.target = currentLayer;
            inWAnim.from = 0;
            inWAnim.to = w;
            inWAnim.duration = dur;

            inXAnim.target = currentLayer;
            inXAnim.from = w / 2;
            inXAnim.to = 0;
            inXAnim.duration = dur;
        } else if (type === "slideLeft") {
            currentLayer.centerContent = false;
            currentLayer.width = w;
            currentLayer.height = h;
            currentLayer.x = w;
            currentLayer.y = 0;
            currentLayer.opacity = 1.0;

            inXAnim.target = currentLayer;
            inXAnim.from = w;
            inXAnim.to = 0;
            inXAnim.duration = dur;

            if (outgoingLayer) {
                outXAnim.target = outgoingLayer;
                outXAnim.from = 0;
                outXAnim.to = -w * 0.25;
                outXAnim.duration = dur;

                outOpacityAnim.target = outgoingLayer;
                outOpacityAnim.from = 1.0;
                outOpacityAnim.to = 0.35;
                outOpacityAnim.duration = dur;
            }
        } else if (type === "slideUp") {
            currentLayer.centerContent = false;
            currentLayer.width = w;
            currentLayer.height = h;
            currentLayer.x = 0;
            currentLayer.y = h;
            currentLayer.opacity = 1.0;

            inYAnim.target = currentLayer;
            inYAnim.from = h;
            inYAnim.to = 0;
            inYAnim.duration = dur;

            if (outgoingLayer) {
                outYAnim.target = outgoingLayer;
                outYAnim.from = 0;
                outYAnim.to = -h * 0.2;
                outYAnim.duration = dur;

                outOpacityAnim.target = outgoingLayer;
                outOpacityAnim.from = 1.0;
                outOpacityAnim.to = 0.35;
                outOpacityAnim.duration = dur;
            }
        } else if (type === "zoom") {
            currentLayer.centerContent = true;
            currentLayer.width = w;
            currentLayer.height = h;
            currentLayer.x = 0;
            currentLayer.y = 0;
            currentLayer.scale = 1.16;
            currentLayer.opacity = 0.0;

            inScaleAnim.target = currentLayer;
            inScaleAnim.from = 1.16;
            inScaleAnim.to = 1.0;
            inScaleAnim.duration = dur;

            inOpacityAnim.target = currentLayer;
            inOpacityAnim.from = 0.0;
            inOpacityAnim.to = 1.0;
            inOpacityAnim.duration = dur;
        } else {
            // Default: fade
            currentLayer.centerContent = false;
            currentLayer.width = w;
            currentLayer.height = h;
            currentLayer.x = 0;
            currentLayer.y = 0;
            currentLayer.opacity = 0.0;

            inOpacityAnim.target = currentLayer;
            inOpacityAnim.from = 0.0;
            inOpacityAnim.to = 1.0;
            inOpacityAnim.duration = dur;
        }

        transitionAnim.start();
    }

    function loadWallpaper(src) {
        const url = normalizeUrl(src);
        if (url === "" || url === activeSource) {
            root.loading = false;
            return;
        }
        activeSource = url;

        if (pendingLayer) {
            destroyLayer(pendingLayer);
            pendingLayer = null;
        }

        const layer = layerComponent.createObject(stage, {
            mediaUrl: url,
            isVideo: isVideoUrl(url),
            isAnimated: isAnimatedImageUrl(url),
            opacity: 0.0,
            z: 0
        });

        if (!layer) {
            root.loading = false;
            return;
        }

        pendingLayer = layer;
        if (layer.ready) {
            activatePending();
        } else {
            fallbackTimer.restart();
        }
    }

    function activatePending() {
        fallbackTimer.stop();
        if (!pendingLayer) return;
        const readyLayer = pendingLayer;
        pendingLayer = null;
        root.loading = false;
        startTransition(readyLayer);
    }

    onConfiguredSourceChanged: Qt.callLater(function() {
        loadWallpaper(configuredSource);
    })

    Component.onCompleted: {
        root.loading = true;
        if (configuredSource !== "") {
            loadWallpaper(configuredSource);
        } else {
            root.loading = false;
        }
    }

    Component.onDestruction: {
        if (pendingLayer) destroyLayer(pendingLayer);
        if (outgoingLayer) destroyLayer(outgoingLayer);
        if (currentLayer) destroyLayer(currentLayer);
    }

    Timer {
        id: fallbackTimer
        interval: 1500
        repeat: false
        onTriggered: root.activatePending()
    }

    ParallelAnimation {
        id: transitionAnim
        NumberAnimation { id: inOpacityAnim; property: "opacity"; easing.type: Easing.OutCubic }
        NumberAnimation { id: inXAnim; property: "x"; easing.type: Easing.OutCubic }
        NumberAnimation { id: inYAnim; property: "y"; easing.type: Easing.OutCubic }
        NumberAnimation { id: inWAnim; property: "width"; easing.type: Easing.OutCubic }
        NumberAnimation { id: inScaleAnim; property: "scale"; easing.type: Easing.OutCubic }
        NumberAnimation { id: outXAnim; property: "x"; easing.type: Easing.OutCubic }
        NumberAnimation { id: outYAnim; property: "y"; easing.type: Easing.OutCubic }
        NumberAnimation { id: outOpacityAnim; property: "opacity"; easing.type: Easing.OutCubic }
        onFinished: root.finishTransition()
    }

    Rectangle {
        id: stage
        anchors.fill: parent
        color: root.configuration.Color || "#0c0d10"
        clip: true
    }

    Component {
        id: layerComponent

        Item {
            id: layerRoot
            required property string mediaUrl
            required property bool isVideo
            required property bool isAnimated

            property bool centerContent: false
            property bool ready: false

            clip: true
            width: stage.width
            height: stage.height

            function cleanup() {
                if (videoLoader.item && videoLoader.item.player) {
                    videoLoader.item.player.stop();
                }
            }

            Item {
                id: mediaBox
                width: stage.width
                height: stage.height
                x: layerRoot.centerContent ? (layerRoot.width - width) / 2 : 0
                y: 0

                Loader {
                    id: imageLoader
                    anchors.fill: parent
                    active: !layerRoot.isVideo && !layerRoot.isAnimated
                    sourceComponent: Image {
                        anchors.fill: parent
                        source: layerRoot.mediaUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                        sourceSize: Qt.size(Math.max(1, stage.width * Screen.devicePixelRatio), Math.max(1, stage.height * Screen.devicePixelRatio))
                        onStatusChanged: {
                            if (status === Image.Ready || status === Image.Error) {
                                layerRoot.ready = true;
                                if (root.pendingLayer === layerRoot) {
                                    root.activatePending();
                                }
                            }
                        }
                        Component.onCompleted: {
                            if (status === Image.Ready || status === Image.Error) {
                                layerRoot.ready = true;
                                if (root.pendingLayer === layerRoot) {
                                    root.activatePending();
                                }
                            }
                        }
                    }
                }

                Loader {
                    id: animLoader
                    anchors.fill: parent
                    active: !layerRoot.isVideo && layerRoot.isAnimated
                    sourceComponent: AnimatedImage {
                        anchors.fill: parent
                        source: layerRoot.mediaUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        playing: true
                        onStatusChanged: {
                            if (status === AnimatedImage.Ready || status === AnimatedImage.Error) {
                                layerRoot.ready = true;
                                if (root.pendingLayer === layerRoot) {
                                    root.activatePending();
                                }
                            }
                        }
                        Component.onCompleted: {
                            if (status === AnimatedImage.Ready || status === AnimatedImage.Error) {
                                layerRoot.ready = true;
                                if (root.pendingLayer === layerRoot) {
                                    root.activatePending();
                                }
                            }
                        }
                    }
                }

                Loader {
                    id: videoLoader
                    anchors.fill: parent
                    active: layerRoot.isVideo
                    sourceComponent: Item {
                        anchors.fill: parent
                        readonly property alias player: mp

                        AudioOutput {
                            id: ao
                            muted: root.muteVideo
                            volume: root.muteVideo ? 0.0 : 1.0
                        }

                        MediaPlayer {
                            id: mp
                            source: layerRoot.mediaUrl
                            loops: MediaPlayer.Infinite
                            audioOutput: ao
                            videoOutput: vo
                            onHasVideoChanged: checkReady()
                            onPlaybackStateChanged: checkReady()
                            onErrorOccurred: function(err, errStr) {
                                layerRoot.ready = true;
                                if (root.pendingLayer === layerRoot) {
                                    root.activatePending();
                                }
                            }
                            function checkReady() {
                                if (hasVideo && playbackState === MediaPlayer.PlayingState) {
                                    layerRoot.ready = true;
                                    if (root.pendingLayer === layerRoot) {
                                        root.activatePending();
                                    }
                                }
                            }
                            Component.onCompleted: play()
                        }

                        VideoOutput {
                            id: vo
                            anchors.fill: parent
                            fillMode: VideoOutput.PreserveAspectCrop
                            visible: mp.hasVideo && mp.playbackState !== MediaPlayer.StoppedState
                        }
                    }
                }
            }
        }
    }
}
