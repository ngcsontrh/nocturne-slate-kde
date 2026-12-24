#include "button.h"
#include "decoration.h"

#include <KDecoration3/DecoratedWindow>

#include <QPen>
#include <QPainterPath>

namespace NocturneGlass
{

Button::Button(KDecoration3::DecorationButtonType type, Decoration *decoration, QObject *parent)
    : KDecoration3::DecorationButton(type, decoration, parent)
{
}

KDecoration3::DecorationButton *Button::create(KDecoration3::DecorationButtonType type,
                                                 KDecoration3::Decoration *decoration,
                                                 QObject *parent)
{
    auto *deco = qobject_cast<Decoration *>(decoration);
    if (!deco) {
        return nullptr;
    }

    switch (type) {
    case KDecoration3::DecorationButtonType::Menu:
    case KDecoration3::DecorationButtonType::OnAllDesktops:
    case KDecoration3::DecorationButtonType::Minimize:
    case KDecoration3::DecorationButtonType::Maximize:
    case KDecoration3::DecorationButtonType::Close:
        return new Button(type, deco, parent);
    default:
        return nullptr;
    }
}

QColor Button::foregroundColor() const
{
    const auto *deco = qobject_cast<Decoration *>(decoration());
    const bool active = deco && deco->window() && deco->window()->isActive();
    const bool light = deco && deco->isLightTheme();

    if (isHovered() || isPressed()) {
        if (type() == KDecoration3::DecorationButtonType::Close) {
            return light ? QColor(255, 255, 255) : QColor(255, 240, 240);
        }
        return light ? QColor(8, 145, 178) : QColor(0, 229, 255); // Adaptive cyan highlight
    }

    if (light) {
        return active ? QColor(30, 41, 59) : QColor(100, 116, 139);
    }
    return active ? QColor(214, 232, 250) : QColor(127, 155, 184);
}

QColor Button::backgroundColor() const
{
    if (!isHovered() && !isPressed()) {
        return Qt::transparent;
    }

    const auto *deco = qobject_cast<Decoration *>(decoration());
    const bool light = deco && deco->isLightTheme();

    if (type() == KDecoration3::DecorationButtonType::Close) {
        return isPressed() ? QColor(220, 38, 38, 220) : QColor(239, 68, 68, 175);
    }

    if (light) {
        return isPressed() ? QColor(8, 145, 178, 54) : QColor(8, 145, 178, 28);
    }
    return isPressed() ? QColor(0, 229, 255, 70) : QColor(0, 229, 255, 34);
}

void Button::paint(QPainter *painter, const QRectF & /*repaintRegion*/)
{
    if (!decoration()) {
        return;
    }

    painter->save();
    painter->setRenderHint(QPainter::Antialiasing, true);

    const QRectF rect = geometry();
    const QPointF center = rect.center();

    // Subtle circular hover/press pill
    const QColor bg = backgroundColor();
    if (bg.alpha() > 0) {
        painter->setPen(Qt::NoPen);
        painter->setBrush(bg);
        const qreal radius = qMin(rect.width(), rect.height()) * 0.42;
        painter->drawEllipse(center, radius, radius);
    }

    QPen pen(foregroundColor(), 1.35, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
    painter->setPen(pen);
    painter->setBrush(Qt::NoBrush);

    switch (type()) {
    case KDecoration3::DecorationButtonType::Close: {
        constexpr qreal d = 4.2;
        painter->drawLine(center + QPointF(-d, -d), center + QPointF(d, d));
        painter->drawLine(center + QPointF(d, -d), center + QPointF(-d, d));
        break;
    }
    case KDecoration3::DecorationButtonType::Maximize: {
        if (isChecked()) {
            // Restore: compact overlapping diamond/chevron mark
            QRectF r(center.x() - 3.6, center.y() - 2.6, 6.2, 5.2);
            painter->drawRect(r);
            painter->drawLine(r.topLeft() + QPointF(1.8, -1.8), r.topRight() + QPointF(1.8, -1.8));
            painter->drawLine(r.topRight() + QPointF(1.8, -1.8), r.bottomRight() + QPointF(1.8, -1.8));
        } else {
            // Minimal up-chevron matching the mockup
            QPainterPath path;
            path.moveTo(center + QPointF(-4.2, 2.0));
            path.lineTo(center + QPointF(0.0, -2.4));
            path.lineTo(center + QPointF(4.2, 2.0));
            painter->drawPath(path);
        }
        break;
    }
    case KDecoration3::DecorationButtonType::Minimize: {
        // Minimal down-chevron matching the mockup
        QPainterPath path;
        path.moveTo(center + QPointF(-4.2, -2.0));
        path.lineTo(center + QPointF(0.0, 2.4));
        path.lineTo(center + QPointF(4.2, -2.0));
        painter->drawPath(path);
        break;
    }
    case KDecoration3::DecorationButtonType::OnAllDesktops: {
        const auto *deco = qobject_cast<Decoration *>(decoration());
        const bool light = deco && deco->isLightTheme();
        const qreal r = isChecked() ? 3.4 : 2.6;
        if (isChecked()) {
            painter->setBrush(light ? QColor(8, 145, 178, 220) : QColor(0, 229, 255, 220));
            painter->setPen(Qt::NoPen);
        }
        painter->drawEllipse(center, r, r);
        break;
    }
    case KDecoration3::DecorationButtonType::Menu: {
        // Small menu bars icon
        painter->drawLine(center + QPointF(-4.2, -2.8), center + QPointF(4.2, -2.8));
        painter->drawLine(center + QPointF(-4.2, 0.0), center + QPointF(4.2, 0.0));
        painter->drawLine(center + QPointF(-4.2, 2.8), center + QPointF(4.2, 2.8));
        break;
    }
    default:
        break;
    }

    painter->restore();
}

} // namespace NocturneGlass
