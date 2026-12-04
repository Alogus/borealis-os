/*
 * Borealis OS · Grosor del texto (os-parche-grosor-texto § 1 y § 2).
 * import Borealis.Texto  →  font.weight: Grosor.contenido | Grosor.boton | Grosor.titulo
 *
 * | Ajustes › Accesibilidad › "Grosor del texto" | contenido | botones | títulos |
 * | Ligero                                       | 300       | 500     | 600     |
 * | Regular (predeterminado)                     | 400       | 600     | 700     |
 * | Negrita                                      | 700       | 700     | 800     |
 * Se guarda en ~/.config/borealis-textorc ([Texto] grosor=ligero|regular|negrita) y se aplica al
 * instante: cada pieza mira el archivo y cambia sola.
 */
#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

class Grosor : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString nivel READ nivel WRITE ponerNivel NOTIFY cambio)
    Q_PROPERTY(int contenido READ contenido NOTIFY cambio)
    Q_PROPERTY(int boton READ boton NOTIFY cambio)
    Q_PROPERTY(int titulo READ titulo NOTIFY cambio)

public:
    explicit Grosor(QObject *padre = nullptr);

    QString nivel() const { return m_nivel; }
    void ponerNivel(const QString &nivel);      // lo usa Ajustes: guarda y avisa a todas las piezas
    int contenido() const;
    int boton() const;
    int titulo() const;

Q_SIGNALS:
    void cambio();

private:
    void leer();
    void mirar();
    QString archivo() const;

    QString m_nivel = QStringLiteral("regular");
    QFileSystemWatcher m_vigia;
};
