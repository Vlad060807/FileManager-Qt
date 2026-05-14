import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import QtMultimedia
import FileManager 1.0

Window {
    id: mainWindow
    width: 1100
    height: 750
    visible: true
    title: "Файловий менеджер"

    FileController { id: fileController }

    MediaPlayer {
        id: clickPlayer
        source: "qrc:/Click.mp3"
        audioOutput: AudioOutput { volume: 0.5 }
    }

    MediaPlayer {
        id: alertPlayer
        source: "qrc:/Warning.mp3"
        audioOutput: AudioOutput { volume: 0.8 }
    }

    property string leftSelectedPath: ""
    property string leftSelectedName: ""
    property string rightSelectedPath: ""
    property string rightSelectedName: ""

    property bool lastActiveIsLeft: true

    Dialog {
        id: propertiesDialog; title: "Властивості"; x: (parent.width - width)/2; y: (parent.height - height)/2; standardButtons: Dialog.Ok
        onOpened: alertPlayer.play()
        Text { id: propertiesText; font.pixelSize: 14; lineHeight: 1.5 }
    }

    Dialog {
        id: renameDialog; title: "Перейменування"; x: (parent.width - width)/2; y: (parent.height - height)/2; standardButtons: Dialog.Ok | Dialog.Cancel
        property string targetPath: ""; property string targetFileName: ""; property var activeLoader: null
        ColumnLayout {
            Text { text: "Введіть нове ім'я файлу:" }
            TextField { id: newNameField; Layout.fillWidth: true; implicitWidth: 300 }
        }
        onAccepted: {
            if (targetPath !== "" && newNameField.text !== "") {
                if (fileController.renameFile(targetPath, newNameField.text)) {
                    if (activeLoader) activeLoader.item.refresh();
                    leftSelectedPath = ""; leftSelectedName = ""; rightSelectedPath = ""; rightSelectedName = "";
                }
            }
        }
        onOpened: { alertPlayer.play(); newNameField.text = targetFileName; newNameField.selectAll(); newNameField.forceActiveFocus(); }
    }

    Dialog {
        id: deleteDialog; title: "Підтвердження видалення"; x: (parent.width - width) / 2; y: (parent.height - height) / 2; standardButtons: Dialog.Yes | Dialog.No
        property string pathToDelete: ""
        onOpened: alertPlayer.play()
        Text { text: "Ви дійсно бажаєте безповоротно видалити цей файл/каталог?\n\nФайл: " + (leftSelectedName !== "" ? leftSelectedName : rightSelectedName); font.pixelSize: 14 }
        onAccepted: {
            if (fileController.deleteFile(pathToDelete)) { leftLoader.item.refresh(); rightLoader.item.refresh(); leftSelectedPath = ""; leftSelectedName = ""; rightSelectedPath = ""; rightSelectedName = ""; }
        }
    }

    Dialog {
        id: overwriteDialog; title: "Конфлікт імен"; x: (parent.width - width) / 2; y: (parent.height - height) / 2; standardButtons: Dialog.Yes | Dialog.No
        property string sourcePath: ""; property string destFolder: ""
        onOpened: alertPlayer.play()
        Text { text: "Файл з таким ім'ям вже існує у цільовій папці.\nБажаєте замінити його?"; font.pixelSize: 14 }
        onAccepted: {
            if (fileController.moveFile(sourcePath, destFolder, true)) { leftLoader.item.refresh(); rightLoader.item.refresh(); leftSelectedPath = ""; leftSelectedName = ""; rightSelectedPath = ""; rightSelectedName = ""; }
        }
    }

    Dialog {
            id: createFileDialog
            title: "Створити файл"
            x: (parent.width - width) / 2; y: (parent.height - height) / 2; standardButtons: Dialog.Ok | Dialog.Cancel
            property string targetFolder: ""; property var activeLoader: null
            onOpened: { createNameField.text = ""; createNameField.forceActiveFocus(); }
            ColumnLayout {
                Text { text: "Введіть ім'я нового файлу:" }
                TextField { id: createNameField; Layout.fillWidth: true; implicitWidth: 300; placeholderText: "Новий документ" }
            }
            onAccepted: {
                if (targetFolder !== "" && createNameField.text !== "") {
                    let finalName = createNameField.text;

                    if (finalName.indexOf(".") === -1) {
                        finalName += ".txt";
                    }

                    if (fileController.createFile(targetFolder, finalName)) {
                        if (activeLoader) activeLoader.item.refresh();
                    }
                }
            }
        }

    Dialog {
        id: createFolderDialog
        title: "Створити папку"
        x: (parent.width - width) / 2; y: (parent.height - height) / 2; standardButtons: Dialog.Ok | Dialog.Cancel
        property string targetFolder: ""; property var activeLoader: null
        onOpened: { createFolderNameField.text = ""; createFolderNameField.forceActiveFocus(); }
        ColumnLayout {
            Text { text: "Введіть ім'я нової папки:" }
            TextField { id: createFolderNameField; Layout.fillWidth: true; implicitWidth: 300; placeholderText: "Нова папка" }
        }
        onAccepted: {
            if (targetFolder !== "" && createFolderNameField.text !== "") {
                if (fileController.createFolder(targetFolder, createFolderNameField.text)) {
                    if (activeLoader) activeLoader.item.refresh();
                }
            }
        }
    }

    Dialog {
        id: saveConfirmationDialog
        title: "Збереження"; x: (parent.width - width) / 2; y: (parent.height - height) / 2; standardButtons: Dialog.Yes | Dialog.No
        onOpened: alertPlayer.play()
        Text { text: "Ви бажаєте зберегти зміни?"; font.pixelSize: 14 }
        onAccepted: { if (editDialog.currentFilePath !== "") fileController.writeFile(editDialog.currentFilePath, fileEditorArea.text); }
    }

    Dialog {
        id: editDialog
        title: "Текстовий редактор"; width: 800; height: 600; x: (parent.width - width) / 2; y: (parent.height - height) / 2; standardButtons: Dialog.Save | Dialog.Cancel
        property string currentFilePath: ""
        ScrollView {
            anchors.fill: parent; clip: true
            TextArea {
                id: fileEditorArea; wrapMode: TextArea.Wrap; font.pixelSize: 14; font.family: "Courier New"
                background: Rectangle { color: "#ffffff"; border.color: "#cccccc" }
            }
        }
        onAccepted: saveConfirmationDialog.open()
    }

    ColumnLayout {
        anchors.fill: parent; spacing: 0

        RowLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 2
            Loader { id: leftLoader; Layout.fillWidth: true; Layout.fillHeight: true; sourceComponent: filePanelComponent; onLoaded: item.isLeft = true }
            Loader { id: rightLoader; Layout.fillWidth: true; Layout.fillHeight: true; sourceComponent: filePanelComponent; onLoaded: item.isLeft = false }
        }

        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 120; color: "#eeeeee"; border.color: "#cccccc"

            RowLayout {
                anchors.centerIn: parent; spacing: 40

                ColumnLayout {
                    spacing: 10
                    RowLayout {
                        spacing: 0
                        Button {
                            text: "⬅"; implicitWidth: 40; enabled: rightSelectedPath !== ""
                            onClicked: {
                                let dest = leftLoader.item.currentFolderPath;
                                if (fileController.checkFileExistsInFolder(rightSelectedPath, dest)) { overwriteDialog.sourcePath = rightSelectedPath; overwriteDialog.destFolder = dest; overwriteDialog.open(); }
                                else { clickPlayer.play(); if (fileController.moveFile(rightSelectedPath, dest, false)) { leftLoader.item.refresh(); rightLoader.item.refresh(); rightSelectedPath = ""; } }
                            }
                        }
                        Rectangle { Layout.preferredWidth: 140; Layout.fillHeight: true; color: "#e0e0e0"; border.color: "#cccccc"; Text { anchors.centerIn: parent; text: "Перемістити"; font.bold: true; color: "#333333" } }
                        Button {
                            text: "➡"; implicitWidth: 40; enabled: leftSelectedPath !== ""
                            onClicked: {
                                let dest = rightLoader.item.currentFolderPath;
                                if (fileController.checkFileExistsInFolder(leftSelectedPath, dest)) { overwriteDialog.sourcePath = leftSelectedPath; overwriteDialog.destFolder = dest; overwriteDialog.open(); }
                                else { clickPlayer.play(); if (fileController.moveFile(leftSelectedPath, dest, false)) { leftLoader.item.refresh(); rightLoader.item.refresh(); leftSelectedPath = ""; } }
                            }
                        }
                    }
                    RowLayout {
                        spacing: 0
                        Button { text: "⬅"; implicitWidth: 40; enabled: rightSelectedPath !== ""; onClicked: { clickPlayer.play(); let dest = leftLoader.item.currentFolderPath; if (fileController.copyFile(rightSelectedPath, dest)) leftLoader.item.refresh(); } }
                        Rectangle { Layout.preferredWidth: 140; Layout.fillHeight: true; color: "#e0e0e0"; border.color: "#cccccc"; Text { anchors.centerIn: parent; text: "Копіювати"; font.bold: true; color: "#333333" } }
                        Button { text: "➡"; implicitWidth: 40; enabled: leftSelectedPath !== ""; onClicked: { clickPlayer.play(); let dest = rightLoader.item.currentFolderPath; if (fileController.copyFile(leftSelectedPath, dest)) rightLoader.item.refresh(); } }
                    }
                }

                GridLayout {
                    columns: 3; rowSpacing: 10; columnSpacing: 10
                    Button {
                        text: "ℹ Властивості"; Layout.fillWidth: true; enabled: leftSelectedPath !== "" || rightSelectedPath !== ""
                        onClicked: { let path = leftSelectedPath !== "" ? leftSelectedPath : rightSelectedPath; propertiesText.text = fileController.getFileProperties(path); propertiesDialog.open(); }
                    }
                    Button {
                        text: "✏ Перейменувати"; Layout.fillWidth: true; enabled: leftSelectedPath !== "" || rightSelectedPath !== ""
                        onClicked: { renameDialog.targetPath = leftSelectedPath !== "" ? leftSelectedPath : rightSelectedPath; renameDialog.targetFileName = leftSelectedPath !== "" ? leftSelectedName : rightSelectedName; renameDialog.activeLoader = leftSelectedPath !== "" ? leftLoader : rightLoader; renameDialog.open(); }
                    }
                    Button {
                        text: "📝 Редагувати"; Layout.fillWidth: true; enabled: leftSelectedPath !== "" || rightSelectedPath !== ""
                        onClicked: {
                            let path = leftSelectedPath !== "" ? leftSelectedPath : rightSelectedPath;
                            editDialog.currentFilePath = path; fileEditorArea.text = fileController.readFile(path); editDialog.open();
                        }
                    }
                    Button {
                        text: "📄 Створити файл"; Layout.fillWidth: true
                        onClicked: {
                            createFileDialog.targetFolder = lastActiveIsLeft ? leftLoader.item.currentFolderPath : rightLoader.item.currentFolderPath;
                            createFileDialog.activeLoader = lastActiveIsLeft ? leftLoader : rightLoader;
                            createFileDialog.open();
                        }
                    }
                    Button {
                        text: "📁 Створити папку"; Layout.fillWidth: true
                        onClicked: {
                            createFolderDialog.targetFolder = lastActiveIsLeft ? leftLoader.item.currentFolderPath : rightLoader.item.currentFolderPath;
                            createFolderDialog.activeLoader = lastActiveIsLeft ? leftLoader : rightLoader;
                            createFolderDialog.open();
                        }
                    }
                    Button {
                        text: "🗑 Видалити"; Layout.fillWidth: true; palette.buttonText: "red"; enabled: leftSelectedPath !== "" || rightSelectedPath !== ""
                        onClicked: { deleteDialog.pathToDelete = leftSelectedPath !== "" ? leftSelectedPath : rightSelectedPath; deleteDialog.open(); }
                    }
                }
            }
        }
    }

    Component {
        id: filePanelComponent
        Rectangle {
            property bool isLeft: true; property string currentFolderPath: folderModel.folder.toString(); property var forwardHistory: []

            color: "#cccccc"
            border.color: lastActiveIsLeft === isLeft ? "#0078D7" : "#aaaaaa"
            border.width: lastActiveIsLeft === isLeft ? 2 : 1

            TapHandler { onTapped: lastActiveIsLeft = isLeft }

            Image { anchors.fill: parent; source: "qrc:/background.jpg"; fillMode: Image.PreserveAspectCrop; opacity: 0.15 }

            function refresh() { let tmp = folderModel.folder; folderModel.folder = "file:///"; folderModel.folder = tmp; }
            FolderListModel { id: folderModel; folder: "file:///"; showDirsFirst: true; sortField: FolderListModel.Name }

            ColumnLayout {
                anchors.fill: parent; anchors.margins: 5
                RowLayout {
                    Layout.fillWidth: true; spacing: 5
                    Button {
                        text: "⬅"; implicitWidth: 40

                        onClicked: {
                            lastActiveIsLeft = isLeft
                            clickPlayer.play()
                            let current = folderModel.folder.toString()
                            let parent = folderModel.parentFolder.toString()

                            if (parent !== "" && current !== parent) {
                                let hist = forwardHistory.slice()
                                hist.push(current)
                                forwardHistory = hist
                                folderModel.folder = parent
                            }
                        }
                    }
                    Button {
                        text: "➡"; implicitWidth: 40; enabled: forwardHistory.length > 0;
                        onClicked: {
                            lastActiveIsLeft = isLeft
                            clickPlayer.play(); if (forwardHistory.length > 0) { let hist = forwardHistory.slice(); let nextFolder = hist.pop(); forwardHistory = hist; folderModel.folder = nextFolder; }
                        }
                    }
                    Text { text: String(folderModel.folder).replace("file:///", ""); Layout.fillWidth: true; elide: Text.ElideRight; font.bold: true }
                }
                RowLayout {
                    Layout.fillWidth: true; Text { text: "Сортування:" }
                    ComboBox {
                        Layout.fillWidth: true; model: ["За ім'ям", "За розміром", "За часом зміни"]
                        onCurrentIndexChanged: {
                            lastActiveIsLeft = isLeft
                            clickPlayer.play(); if (currentIndex === 0) folderModel.sortField = FolderListModel.Name; else if (currentIndex === 1) folderModel.sortField = FolderListModel.Size; else if (currentIndex === 2) folderModel.sortField = FolderListModel.Time;
                        }
                    }
                }

                ListView {
                    Layout.fillWidth: true; Layout.fillHeight: true; model: folderModel; clip: true

                    delegate: ItemDelegate {
                        width: ListView.view ? ListView.view.width : 0; padding: 8
                        readonly property string itemUrl: model.fileUrl ? model.fileUrl.toString() : ""
                        highlighted: isLeft ? (leftSelectedPath === itemUrl) : (rightSelectedPath === itemUrl)
                        contentItem: ColumnLayout {
                            spacing: 4
                            Text { text: (model.fileIsDir ? "📁 " : "📄 ") + model.fileName; font.bold: true; color: "#333333" }
                            Text { text: "Розмір: " + (model.fileIsDir ? "<ПАПКА>" : Math.max(1, Math.round(model.fileSize/1024)) + " КБ") + " | Змінено: " + Qt.formatDateTime(model.fileModified, "dd.MM.yyyy HH:mm"); font.pixelSize: 11; color: "#777777" }
                        }
                        onClicked: {
                            lastActiveIsLeft = isLeft
                            clickPlayer.play()
                            if (isLeft) { leftSelectedPath = itemUrl; leftSelectedName = model.fileName; rightSelectedPath = ""; rightSelectedName = ""; }
                            else { rightSelectedPath = itemUrl; rightSelectedName = model.fileName; leftSelectedPath = ""; leftSelectedName = ""; }
                        }
                        onDoubleClicked: {
                            lastActiveIsLeft = isLeft
                            clickPlayer.play()
                            if (model.fileIsDir) {
                                forwardHistory = []; folderModel.folder = model.fileUrl;
                                if (isLeft) { leftSelectedPath = ""; leftSelectedName = ""; } else { rightSelectedPath = ""; rightSelectedName = ""; }
                            } else {
                                let path = itemUrl; editDialog.currentFilePath = path; fileEditorArea.text = fileController.readFile(path); editDialog.open();
                            }
                        }
                    }
                }
            }
        }
    }
}
