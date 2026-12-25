#include "decoration.h"
#include "button.h"
#include "shadow.h"

#include <KDecoration3/DecoratedWindow>
#include <KDecoration3/DecorationSettings>

#include <QFontMetricsF>
#include <QMarginsF>
#include <QPainterPath>
#include <QPalette>
#include <QRegion>

namespace NocturneSlate
{

namespace
{

constexpr int kTitleBarPadding = 8;
constexpr int kButtonSize = 24;
constexpr int kButtonSpacing = 4;
constexpr int kSidePadding = 10;
constexpr qreal kDefaultCornerRadius = 10.0;

} // namespace

Decoration::Decoration(QObject *parent, const QVariantList &args)
    : KDecoration3::Decoration(parent, args)
{
}

bool Decoration::init()
{
    auto *c = window();
    if (!c) {
        return false;
    }

    // Translucent titlebar allows KWin blur behind the decoration
    setOpaque(false);

    m_leftButtons = new KDecoration3::DecorationButtonGroup(
        KDecoration3::DecorationButtonGroup::Position::Left, this, &Button::create);
    m_rightButtons = new KDecoration3::DecorationButtonGroup(
        KDecoration3::DecorationButtonGroup::Position::Right, this, &Button::create);

    recalculateBorders();
    updateButtonsGeometry();
    updateBlur();
    updateShadow();

    connect(c, &KDecoration3::DecoratedWindow::widthChanged, this, [this]() {
        updateTitleBar();
        updateButtonsGeometry();
        updateBlur();
    });
    connect(c, &KDecoration3::DecoratedWindow::heightChanged, this, &Decoration::updateBlur);
    connect(c, &KDecoration3::DecoratedWindow::maximizedChanged, this, [this]() {
        recalculateBorders();
        updateButtonsGeometry();
        updateBlur();
        updateShadow();
        update();
    });
    connect(c, &KDecoration3::DecoratedWindow::activeChanged, this, [this]() {
        updateShadow();
        update();
    });
    connect(c, &KDecoration3::DecoratedWindow::captionChanged, this, [this]() { update(); });
    connect(c, &KDecoration3::DecoratedWindow::paletteChanged, this, [this]() {
        updateShadow();
        update();
    });

    connect(settings().get(), &KDecoration3::DecorationSettings::fontChanged, this, [this]() {
        recalculateBorders();
        updateButtonsGeometry();
        updateBlur();
        update();
    });
    connect(settings().get(), &KDecoration3::DecorationSettings::borderSizeChanged, this, [this]() {
        recalculateBorders();
        updateBlur();
        update();
    });
    connect(settings().get(), &KDecoration3::DecorationSettings::decorationButtonsLeftChanged, this, &Decoration::updateButtonsGeometry);
    connect(settings().get(), &KDecoration3::DecorationSettings::decorationButtonsRightChanged, this, &Decoration::updateButtonsGeometry);

    return true;
}

bool Decoration::isMaximized() const
{
    return window() && window()->isMaximized();
}

bool Decoration::isLightTheme() const
{
    return window() && window()->palette().color(QPalette::Window).lightnessF() > 0.5;
}

int Decoration::titleBarHeight() const
{
    const QFontMetricsF fm(settings()->font());
    return qMax(30, qRound(fm.height()) + kTitleBarPadding * 2);
}

int Decoration::borderThickness() const
{
    if (isMaximized()) {
        return 0;
    }

    switch (settings()->borderSize()) {
    case KDecoration3::BorderSize::None:
        return 0;
    case KDecoration3::BorderSize::NoSides:
        return 0;
    case KDecoration3::BorderSize::Tiny:
        return 1;
    case KDecoration3::BorderSize::Normal:
        return 2;
    case KDecoration3::BorderSize::Large:
        return 3;
    default:
        return 4;
    }
}

qreal Decoration::cornerRadius() const
{
    return isMaximized() ? 0.0 : kDefaultCornerRadius;
}

QColor Decoration::titleBarColor() const
{
    const bool active = window() && window()->isActive();
    if (isLightTheme()) {
        // Frosted cool-white translucent slate
        return active ? QColor(244, 247, 251, 214) : QColor(234, 239, 245, 196);
    }
    // Smoked cool-slate translucent slate
    return active ? QColor(30, 36, 45, 206) : QColor(24, 28, 35, 186);
}

QColor Decoration::dividerColor() const
{
    const bool active = window() && window()->isActive();
    if (isLightTheme()) {
        return QColor(15, 23, 42, active ? 24 : 14);
    }
    return QColor(255, 255, 255, active ? 26 : 14);
}

QColor Decoration::outlineColor() const
{
    const bool active = window() && window()->isActive();
    if (isLightTheme()) {
        return active ? QColor(8, 145, 178, 96) : QColor(15, 23, 42, 34);
    }
    // Subtle #00e5ff cyan rim for active windows, neutral hairline when inactive
    return active ? QColor(0, 229, 255, 92) : QColor(255, 255, 255, 36);
}

QColor Decoration::titleTextColor() const
{
    const bool active = window() && window()->isActive();
    if (isLightTheme()) {
        return active ? QColor(15, 23, 42) : QColor(71, 85, 105);
    }
    return active ? QColor(238, 242, 246) : QColor(156, 167, 180);
}

void Decoration::recalculateBorders()
{
    const int side = borderThickness();
    const int bottom = isMaximized() ? 0 : qMax(1, side);
    const int top = titleBarHeight();

    setBorders(QMarginsF(side, top, side, bottom));

    const int resizeMargin = isMaximized() ? 0 : 6;
    setResizeOnlyBorders(QMarginsF(resizeMargin, 0, resizeMargin, resizeMargin));

    updateTitleBar();
}

void Decoration::updateTitleBar()
{
    setTitleBar(QRectF(0, 0, size().width(), titleBarHeight()));
}

void Decoration::updateButtonsGeometry()
{
    const int tbHeight = titleBarHeight();
    const qreal centerY = (tbHeight - kButtonSize) / 2.0;

    if (m_leftButtons) {
        m_leftButtons->setSpacing(kButtonSpacing);
        for (auto *btn : m_leftButtons->buttons()) {
            btn->setGeometry(QRectF(0, 0, kButtonSize, kButtonSize));
        }
        m_leftButtons->setPos(QPointF(kSidePadding, centerY));
    }

    if (m_rightButtons) {
        m_rightButtons->setSpacing(kButtonSpacing);
        for (auto *btn : m_rightButtons->buttons()) {
            btn->setGeometry(QRectF(0, 0, kButtonSize, kButtonSize));
        }
        const qreal rightWidth = m_rightButtons->geometry().width();
        m_rightButtons->setPos(QPointF(size().width() - kSidePadding - rightWidth, centerY));
    }
}

void Decoration::updateBlur()
{
    const qreal r = cornerRadius();
    const QRectF tbRect(0, 0, size().width(), titleBarHeight());

    QPainterPath path;
    path.addRoundedRect(tbRect.adjusted(0, 0, 0, r), r, r);
    // Clip to the titlebar height so only the frosted titlebar area requests blur
    QPainterPath clip;
    clip.addRect(tbRect);
    path = path.intersected(clip);

    setBlurRegion(QRegion(path.toFillPolygon().toPolygon()));
}

void Decoration::updateShadow()
{
    if (isMaximized()) {
        setShadow(nullptr);
        return;
    }

    const bool active = window() && window()->isActive();
    setShadow(createShadow(active, cornerRadius(), isLightTheme()));
}

void Decoration::paint(QPainter *painter, const QRectF &repaintRegion)
{
    painter->save();
    painter->setRenderHint(QPainter::Antialiasing, true);

    const QRectF fullRect(QPointF(0, 0), size());
    const qreal r = cornerRadius();
    const int tbHeight = titleBarHeight();

    // 1. Frame rounded shape (titlebar background + subtle outer edge)
    QPainterPath outerPath;
    outerPath.addRoundedRect(fullRect, r, r);

    // Paint frosted slate titlebar clipped to the top strip of the rounded frame
    painter->save();
    painter->setClipRect(repaintRegion);
    painter->setClipPath(outerPath, Qt::IntersectClip);

    const QRectF tbRect(0, 0, fullRect.width(), tbHeight);
    painter->fillRect(tbRect, titleBarColor());

    // Subtle divider line below titlebar
    painter->setPen(QPen(dividerColor(), 1.0));
    painter->drawLine(QPointF(0, tbHeight - 0.5), QPointF(fullRect.width(), tbHeight - 0.5));

    // Side & bottom thin borders
    const int side = borderThickness();
    if (side > 0) {
        const QColor borderBg = titleBarColor();
        painter->fillRect(QRectF(0, tbHeight, side, fullRect.height() - tbHeight), borderBg);
        painter->fillRect(QRectF(fullRect.width() - side, tbHeight, side, fullRect.height() - tbHeight), borderBg);
        painter->fillRect(QRectF(0, fullRect.height() - side, fullRect.width(), side), borderBg);
    }

    // 2. Centered window title
    if (window()) {
        const qreal leftLimit = m_leftButtons ? m_leftButtons->geometry().right() + 12.0 : 12.0;
        const qreal rightLimit = m_rightButtons ? m_rightButtons->geometry().left() - 12.0 : fullRect.width() - 12.0;
        const QRectF textRect(leftLimit, 0, qMax(0.0, rightLimit - leftLimit), tbHeight);

        painter->setFont(settings()->font());
        painter->setPen(titleTextColor());
        const QFontMetricsF fm(settings()->font());
        const QString elided = fm.elidedText(window()->caption(), Qt::ElideMiddle, textRect.width());
        painter->drawText(textRect, Qt::AlignCenter, elided);
    }

    painter->restore();

    // 3. Draw buttons
    if (m_leftButtons) {
        m_leftButtons->paint(painter, repaintRegion);
    }
    if (m_rightButtons) {
        m_rightButtons->paint(painter, repaintRegion);
    }

    // 4. Crisp 1px accent outline around the rounded window
    if (!isMaximized()) {
        painter->setPen(QPen(outlineColor(), 1.0));
        painter->setBrush(Qt::NoBrush);
        painter->drawRoundedRect(fullRect.adjusted(0.5, 0.5, -0.5, -0.5), r, r);
    }

    painter->restore();
}

} // namespace NocturneSlate
