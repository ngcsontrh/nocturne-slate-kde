#pragma once

#include <KDecoration3/DecorationShadow>

#include <memory>

namespace NocturneGlass
{

std::shared_ptr<KDecoration3::DecorationShadow> createShadow(bool active, qreal cornerRadius, bool light = false);

} // namespace NocturneGlass
