#include "decoration.h"

#include <KPluginFactory>

K_PLUGIN_FACTORY_WITH_JSON(NocturneSlateFactory,
                           "../nocturneslate.json",
                           registerPlugin<NocturneSlate::Decoration>();)

#include "plugin.moc"
