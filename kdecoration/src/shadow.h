#pragma once

#include <KDecoration3/DecorationShadow>

#include <memory>

namespace NocturneSlate
{

std::shared_ptr<KDecoration3::DecorationShadow> createShadow(bool active, qreal cornerRadius, bool light = false);

} // namespace NocturneSlate
