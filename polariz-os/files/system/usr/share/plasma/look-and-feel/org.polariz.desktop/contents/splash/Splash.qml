import QtQuick

Rectangle {
    id: root
    color: "black"
    property int stage
    property int frame: 0

    Loader { source: "Sound.qml" }

    Repeater {
        model: 90
        Rectangle {
            x: index % 2 ? Math.random() * (root.width - root.height * 0.98) / 2 : root.width - Math.random() * (root.width - root.height * 0.98) / 2
            y: Math.random() * root.height * 0.4
            width: index % 11 ? 1.5 : 2.5
            height: width
            radius: width / 2
            color: "white"
            opacity: 0.25 + Math.random() * 0.5
        }
    }

    Image {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        height: parent.height * 0.91
        width: height * 760 / 775
        fillMode: Image.PreserveAspectFit
        cache: false
        source: "f" + root.frame + ".jpg"
    }

    Timer {
        interval: 100
        running: true
        repeat: true
        onTriggered: root.frame = root.frame < 129 ? root.frame + 1 : 70
    }

    // summit line loading bar
    Canvas {
        id: bar
        property real progress: 0
        width: Math.min(root.width * 0.5, root.height * 0.7)
        height: root.height * 0.07
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.92
        onProgressChanged: requestPaint()
        onPaint: {
            var c = getContext("2d"); c.reset();
            var P = [[0,.8],[.18,.8],[.28,.4],[.34,.62],[.5,.1],[.66,.62],[.72,.4],[.82,.8],[1,.8]];
            var W = width - 16, H = height;
            function trace(limit) {
                c.beginPath(); c.moveTo(8, P[0][1] * H);
                var end = [8, P[0][1] * H];
                for (var i = 1; i < P.length; i++) {
                    var a = P[i-1], b = P[i];
                    var k = Math.max(0, Math.min(1, (limit - a[0]) / (b[0] - a[0])));
                    if (k <= 0) break;
                    end = [8 + (a[0] + (b[0]-a[0]) * k) * W, (a[1] + (b[1]-a[1]) * k) * H];
                    c.lineTo(end[0], end[1]);
                }
                return end;
            }
            c.lineWidth = 3; c.lineCap = "round"; c.lineJoin = "round";
            c.strokeStyle = "#1b2a44"; trace(1); c.stroke();
            if (progress <= 0) return;
            var g = c.createLinearGradient(0, 0, width, 0);
            g.addColorStop(0, "#22e6ff"); g.addColorStop(0.5, "#ff2daa"); g.addColorStop(1, "#22e6ff");
            c.strokeStyle = g; var e = trace(progress); c.stroke();
            c.fillStyle = "rgba(255,255,255,0.25)"; c.beginPath(); c.arc(e[0], e[1], 7, 0, 6.3); c.fill();
            c.fillStyle = "white"; c.beginPath(); c.arc(e[0], e[1], 3, 0, 6.3); c.fill();
        }
    }

    // follows Plasma's loading stage (0 to 6), creeping forward in between
    Timer {
        interval: 30
        running: true
        repeat: true
        onTriggered: {
            var target = Math.min(1, (root.stage + 0.9) / 6);
            bar.progress += Math.max(0, target - bar.progress) * 0.04;
        }
    }
}
