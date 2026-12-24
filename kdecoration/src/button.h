#pragma once

#include <KDecoration3/DecorationButton>

#include <QColor>
#include <QPainter>
#include <QRectF>

namespace NocturneGlass
{

class Decoration;

class Button : public KDecoration3::DecorationButton
{
    Q_OBJECT

public:
    Button(KDecoration3::DecorationButtonType type, Decoration *decoration, QObject *parent = nullptr);
    ~Button() override = default;

    static KDecoration3::DecorationButton *create(KDecoration3::DecorationButtonType type,
                                                  KDecoration3::Decoration *decoration,
                                                  QObject *parent = nullptr);

    void paint(QPainter *painter, const QRectF &repaintRegion) override;

private:
    QColor foregroundColor() const;
    QColor backgroundColor() const;
};

} // namespace NocturneGlass
