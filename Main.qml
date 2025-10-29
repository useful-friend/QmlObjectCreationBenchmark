import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ObjectCreationBenchmark

ApplicationWindow {
    id: root
    width: 1000
    height: 700
    visible: true
    title: "QML Object Creation Benchmark - Qt 6.8.3"

    property int objectCount: 1000
    property var qmlComponent: null
    property var createdQmlObjects: []

    ObjectCreator {
        id: objectCreator

        onProgressUpdate: function(current, total) {
            progressBar.value = current / total
        }
    }

    Component {
        id: testComponent
        TestComponent {}
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        Label {
            text: "QML Object Creation Performance Benchmark"
            font.pixelSize: 24
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        Label {
            text: "Compare performance between QML Component.createObject() and C++ QQmlComponent::create()"
            font.pixelSize: 12
            color: "gray"
            Layout.alignment: Qt.AlignHCenter
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 120
            color: "#f5f5f5"
            border.color: "#cccccc"
            border.width: 1
            radius: 5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 15
                spacing: 10

                Label {
                    text: "Number of Objects to Create:"
                    font.pixelSize: 14
                    font.bold: true
                }

                RowLayout {
                    spacing: 15

                    Slider {
                        id: countSlider
                        from: 100
                        to: 5000
                        value: 1000
                        stepSize: 100
                        Layout.fillWidth: true

                        onValueChanged: {
                            root.objectCount = Math.round(value)
                        }
                    }

                    SpinBox {
                        id: countSpinBox
                        from: 100
                        to: 5000
                        value: root.objectCount
                        stepSize: 100
                        editable: true

                        onValueChanged: {
                            root.objectCount = value
                            countSlider.value = value
                        }
                    }

                    Label {
                        text: "objects"
                        font.pixelSize: 12
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                text: "Create with QML (Component.createObject)"
                Layout.fillWidth: true
                enabled: !qmlBenchmark.running && !cppBenchmark.running

                onClicked: {
                    qmlBenchmark.start()
                }
            }

            Button {
                text: "Create with C++ (QQmlComponent::create)"
                Layout.fillWidth: true
                enabled: !qmlBenchmark.running && !cppBenchmark.running

                onClicked: {
                    cppBenchmark.start()
                }
            }

            Button {
                text: "Clear All"
                Layout.preferredWidth: 100
                enabled: !qmlBenchmark.running && !cppBenchmark.running

                onClicked: {
                    cleanupAll()
                }
            }
        }

        ProgressBar {
            id: progressBar
            Layout.fillWidth: true
            from: 0
            to: 1
            value: 0
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 200
            color: "#ffffff"
            border.color: "#cccccc"
            border.width: 1
            radius: 5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 15
                spacing: 10

                Label {
                    text: "Results:"
                    font.pixelSize: 16
                    font.bold: true
                }

                GridLayout {
                    columns: 2
                    rowSpacing: 8
                    columnSpacing: 15
                    Layout.fillWidth: true

                    Label { text: "QML Creation Time:"; font.bold: true }
                    Label {
                        id: qmlTimeLabel
                        text: "—"
                        color: "#0066cc"
                        font.pixelSize: 14
                    }

                    Label { text: "C++ Creation Time:"; font.bold: true }
                    Label {
                        id: cppTimeLabel
                        text: "—"
                        color: "#cc6600"
                        font.pixelSize: 14
                    }

                    Label { text: "Performance Difference:"; font.bold: true }
                    Label {
                        id: differenceLabel
                        text: "—"
                        font.pixelSize: 14
                        font.bold: true
                    }

                    Label { text: "Winner:"; font.bold: true }
                    Label {
                        id: winnerLabel
                        text: "—"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#009900"
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#fafafa"
            border.color: "#cccccc"
            border.width: 1
            radius: 5

            Flickable {
                id: flickable
                anchors.fill: parent
                anchors.margins: 10
                contentWidth: containerItem.width
                contentHeight: containerItem.height
                clip: true

                ScrollBar.vertical: ScrollBar {}
                ScrollBar.horizontal: ScrollBar {}

                Item {
                    id: containerItem
                    width: Math.max(flickable.width, 800)
                    height: Math.max(flickable.height, 600)
                }
            }

            Label {
                anchors.centerIn: parent
                text: "Created objects will appear here"
                color: "#999999"
                font.pixelSize: 14
                visible: containerItem.children.length === 0
            }
        }
    }

    Timer {
        id: qmlBenchmark
        property int currentIndex: 0
        property var startTime: 0
        property int batchSize: 50

        interval: 1
        repeat: true

        onTriggered: {
            if (currentIndex === 0) {
                cleanupAll()
                startTime = Date.now()
                root.qmlComponent = testComponent
            }

            let endIndex = Math.min(currentIndex + batchSize, root.objectCount)

            for (let i = currentIndex; i < endIndex; i++) {
                let obj = root.qmlComponent.createObject(containerItem, {
                    "xPos": (i % 10) * 80,
                    "yPos": Math.floor(i / 10) * 80
                })
                root.createdQmlObjects.push(obj)
            }

            currentIndex = endIndex
            progressBar.value = currentIndex / root.objectCount

            if (currentIndex >= root.objectCount) {
                let elapsed = Date.now() - startTime
                qmlTimeLabel.text = elapsed + " ms (" + (elapsed / root.objectCount).toFixed(3) + " ms/object)"
                console.log("QML created", root.objectCount, "objects in", elapsed, "ms")
                updateComparison()
                stop()
                currentIndex = 0
            }
        }
    }

    Timer {
        id: cppBenchmark

        interval: 10
        repeat: false

        onTriggered: {
            cleanupAll()
            progressBar.value = 0

            let elapsed = objectCreator.createObjectsFromCpp(root.objectCount, containerItem)

            if (elapsed >= 0) {
                cppTimeLabel.text = elapsed + " ms (" + (elapsed / root.objectCount).toFixed(3) + " ms/object)"
                updateComparison()
            } else {
                cppTimeLabel.text = "Error occurred"
            }
        }
    }

    function cleanupAll() {
        for (let i = 0; i < root.createdQmlObjects.length; i++) {
            if (root.createdQmlObjects[i]) {
                root.createdQmlObjects[i].destroy()
            }
        }
        root.createdQmlObjects = []

        objectCreator.cleanup()

        progressBar.value = 0
    }

    function updateComparison() {
        let qmlText = qmlTimeLabel.text
        let cppText = cppTimeLabel.text

        if (qmlText !== "—" && cppText !== "—") {
            let qmlTime = parseFloat(qmlText.split(" ")[0])
            let cppTime = parseFloat(cppText.split(" ")[0])

            let diff = Math.abs(qmlTime - cppTime)
            let percentage = ((Math.max(qmlTime, cppTime) / Math.min(qmlTime, cppTime) - 1) * 100).toFixed(1)

            differenceLabel.text = diff + " ms (" + percentage + "% difference)"

            if (cppTime < qmlTime) {
                winnerLabel.text = "C++ is faster by " + percentage + "%"
                winnerLabel.color = "#cc6600"
            } else {
                winnerLabel.text = "QML is faster by " + percentage + "%"
                winnerLabel.color = "#0066cc"
            }
        }
    }

    Component.onCompleted: {
        console.log("Benchmark application started")
    }
}
