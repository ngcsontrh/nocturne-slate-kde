#pragma once

#include <KDecoration3/Decoration>
#include <KDecoration3/DecorationButtonGroup>

#include <QColor>
#include <QPainter>
#include <QRectF>
#include <QVariant>

namespace NocturneGlass
{

class Decoration : public KDecoration3::Decoration
{
    Q_OBJECT

public:
    explicit Decoration(QObject *parent = nullptr, const QVariantList &args = {});
    ~Decoration() override = default;

    bool init() override;
    void paint(QPainter *painter, const QRectF &repaintRegion) override;
    bool isLightTheme() const;

private Q_SLOTS:
    void recalculateBorders();
    void updateButtonsGeometry();
    void updateTitleBar();
    void updateBlur();
    void updateShadow();

private:
    int titleBarHeight() const;
    int borderThickness() const;
    qreal cornerRadius() const;
    bool isMaximized() const;

    QColor titleBarColor() const;
    QColor dividerColor() const;
    QColor outlineColor() const;
    QColor titleTextColor() const;

    KDecoration3::DecorationButtonGroup *m_leftButtons = nullptr;
    KDecoration3::DecorationButtonGroup *m_rightButtons = nullptr;
};

} // namespace NocturneGlass
