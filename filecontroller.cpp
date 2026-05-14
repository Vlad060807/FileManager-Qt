#include "filecontroller.h"
#include <QUrl>
#include <QFileInfo>
#include <QDateTime>
#include <QDir>
#include <QTextStream>

FileController::FileController(QObject *parent) : QObject(parent) {}

bool FileController::deleteFile(const QString &filePath) {
    QString path = QUrl(filePath).toLocalFile();
    QFileInfo info(path);
    if (info.isDir()) {
        return QDir(path).removeRecursively();
    } else {
        return QFile::remove(path);
    }
}

bool FileController::renameFile(const QString &oldPath, const QString &newName) {
    QString path = QUrl(oldPath).toLocalFile();
    QFileInfo info(path);
    QString newPath = info.absolutePath() + "/" + newName;
    return QFile::rename(path, newPath);
}

QString FileController::getFileProperties(const QString &filePath) {
    QString path = QUrl(filePath).toLocalFile();
    QFileInfo info(path);
    if (!info.exists()) return "Файл не знайдено.";

    QString props = "Ім'я: " + info.fileName() + "\n";
    props += "Шлях: " + info.absoluteFilePath() + "\n";
    props += "Розмір: " + QString::number(info.size() / 1024) + " КБ\n";
    props += "Створено: " + info.birthTime().toString("dd.MM.yyyy HH:mm") + "\n";
    props += "Змінено: " + info.lastModified().toString("dd.MM.yyyy HH:mm");
    return props;
}

bool FileController::checkFileExistsInFolder(const QString &sourcePath, const QString &destFolder) {
    QString src = QUrl(sourcePath).toLocalFile();
    QString dst = QUrl(destFolder).toLocalFile();
    QFileInfo fileInfo(src);
    return QFile::exists(dst + "/" + fileInfo.fileName());
}

bool FileController::copyFile(const QString &sourcePath, const QString &destFolder) {
    QString src = QUrl(sourcePath).toLocalFile();
    QString dstDir = QUrl(destFolder).toLocalFile();
    QFileInfo fileInfo(src);

    QString baseName = fileInfo.completeBaseName();
    QString ext = fileInfo.suffix();
    if (!ext.isEmpty()) ext = "." + ext;

    QString fullDestPath = dstDir + "/" + fileInfo.fileName();
    int counter = 1;

    while (QFile::exists(fullDestPath)) {
        QString newName = baseName + " - копія" + (counter > 1 ? QString(" (%1)").arg(counter) : "") + ext;
        fullDestPath = dstDir + "/" + newName;
        counter++;
    }

    return QFile::copy(src, fullDestPath);
}

bool FileController::moveFile(const QString &sourcePath, const QString &destFolder, bool overwrite) {
    QString src = QUrl(sourcePath).toLocalFile();
    QString dstDir = QUrl(destFolder).toLocalFile();
    QFileInfo fileInfo(src);
    QString fullDestPath = dstDir + "/" + fileInfo.fileName();

    if (QFile::exists(fullDestPath)) {
        if (overwrite) {
            QFile::remove(fullDestPath);
        } else {
            return false;
        }
    }

    return QFile::rename(src, fullDestPath);
}

QString FileController::readFile(const QString &filePath) {
    QString path = QUrl(filePath).toLocalFile();
    QFileInfo info(path);

       if (info.isDir()) {
        return "Помилка: Неможливо прочитати папку або диск як текстовий файл.";
    }

    QFile file(path);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        return "Помилка: Неможливо відкрити файл для читання.";
    }

    QTextStream in(&file);
    return in.readAll();
}

bool FileController::writeFile(const QString &filePath, const QString &content) {
    QString path = QUrl(filePath).toLocalFile();
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        return false;
    }
    QTextStream out(&file);
    out << content;
    return true;
}

bool FileController::createFile(const QString &folderPath, const QString &fileName) {
    QString path = QUrl(folderPath).toLocalFile();
    QDir dir(path);
    if (!dir.exists()) return false;

    QFile file(dir.absoluteFilePath(fileName));
    if (file.exists()) return false;

    if (file.open(QIODevice::WriteOnly)) {
        file.close();
        return true;
    }
    return false;
}

bool FileController::createFolder(const QString &folderPath, const QString &folderName) {
    QString path = QUrl(folderPath).toLocalFile();
    QDir dir(path);
    return dir.mkdir(folderName);
}
