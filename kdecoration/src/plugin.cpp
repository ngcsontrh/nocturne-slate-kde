#include "decoration.h"

#include <KPluginFactory>

K_PLUGIN_FACTORY_WITH_JSON(NocturneGlassFactory,
                           "../nocturneglass.json",
                           registerPlugin<NocturneGlass::Decoration>();)

#include "plugin.moc"
