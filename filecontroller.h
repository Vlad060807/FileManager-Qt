#ifndef FILECONTROLLER_H
#define FILECONTROLLER_H

#include <QObject>
#include <QString>
#include <QFile>
#include <QDir>
#include <QFileInfo>
#include <QDateTime>

class FileController : public QObject
{
    Q_OBJECT
public:
    explicit FileController(QObject *parent = nullptr);

    Q_INVOKABLE bool deleteFile(const QString &filePath);
    Q_INVOKABLE bool renameFile(const QString &oldPath, const QString &newName);
    Q_INVOKABLE bool copyFile(const QString &sourcePath, const QString &destFolder);
    Q_INVOKABLE bool moveFile(const QString &sourcePath, const QString &destFolder, bool overwrite = false);
    Q_INVOKABLE QString getFileProperties(const QString &filePath);
    Q_INVOKABLE bool checkFileExistsInFolder(const QString &sourcePath, const QString &destFolder);
    Q_INVOKABLE QString readFile(const QString &filePath);
    Q_INVOKABLE bool writeFile(const QString &filePath, const QString &content);
    Q_INVOKABLE bool createFile(const QString &folderPath, const QString &fileName);
    Q_INVOKABLE bool createFolder(const QString &folderPath, const QString &folderName);
};

#endif // FILECONTROLLER_H
