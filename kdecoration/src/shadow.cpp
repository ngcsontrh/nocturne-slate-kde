#include "shadow.h"

#include <QColor>
#include <QImage>
#include <QMarginsF>
#include <QPainter>
#include <QPainterPath>

namespace NocturneSlate
{

namespace
{

constexpr int kShadowPadding = 28;
constexpr int kInnerSize = 48;

QImage renderShadowImage(bool active, qreal cornerRadius, bool light)
{
    const int size = kInnerSize + kShadowPadding * 2;
    QImage image(size, size, QImage::Format_ARGB32_Premultiplied);
    image.fill(Qt::transparent);

    QPainter painter(&image);
    painter.setRenderHint(QPainter::Antialiasing, true);

    const QRectF innerRect(kShadowPadding, kShadowPadding, kInnerSize, kInnerSize);

    // Layered soft outer drop shadow + subtle cyan/teal glow when active
    const int layers = active ? 16 : 12;
    for (int i = layers; i >= 1; --i) {
        const qreal spread = static_cast<qreal>(i) * 1.35;
        const qreal t = 1.0 - (static_cast<qreal>(i) / static_cast<qreal>(layers));

        QColor layerColor;
        if (light) {
            layerColor = active
                ? (i > 6 ? QColor(15, 23, 42, static_cast<int>(t * t * 20.0))
                         : QColor(8, 145, 178, static_cast<int>(t * t * 14.0)))
                : QColor(15, 23, 42, static_cast<int>(t * t * 14.0));
        } else {
            layerColor = active
                ? QColor(0, 195, 255, static_cast<int>(t * t * 13.0))
                : QColor(0, 0, 0, static_cast<int>(t * t * 28.0));

            if (active && i > 6) {
                // Blend outer ring toward neutral dark shadow for depth
                layerColor = QColor(4, 6, 10, static_cast<int>(t * t * 32.0));
            }
        }

        painter.setPen(Qt::NoPen);
        painter.setBrush(layerColor);
        painter.drawRoundedRect(innerRect.adjusted(-spread, -spread + 2.0, spread, spread + 2.0),
                                cornerRadius + spread,
                                cornerRadius + spread);
    }

    // Punch out the interior so the shadow never tints translucent windows
    painter.setCompositionMode(QPainter::CompositionMode_Clear);
    painter.drawRoundedRect(innerRect, cornerRadius, cornerRadius);

    return image;
}

} // namespace

std::shared_ptr<KDecoration3::DecorationShadow> createShadow(bool active, qreal cornerRadius, bool light)
{
    auto shadow = std::make_shared<KDecoration3::DecorationShadow>();
    shadow->setShadow(renderShadowImage(active, cornerRadius, light));
    shadow->setInnerShadowRect(QRectF(kShadowPadding + cornerRadius,
                                      kShadowPadding + cornerRadius,
                                      kInnerSize - cornerRadius * 2.0,
                                      kInnerSize - cornerRadius * 2.0));
    shadow->setPadding(QMarginsF(kShadowPadding, kShadowPadding - 2.0, kShadowPadding, kShadowPadding + 2.0));
    return shadow;
}

} // namespace NocturneSlate
