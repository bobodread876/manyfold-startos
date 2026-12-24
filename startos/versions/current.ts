import { IMPOSSIBLE, VersionInfo } from '@start9labs/start-sdk'

export const current = VersionInfo.of({
  version: '0.155.0:1',
  releaseNotes: {
    en_US: 'Rebuilt the 3D viewer and updated Ruby and Alpine dependencies.',
    es_ES: 'Visor 3D recompilado y dependencias de Ruby y Alpine actualizadas.',
    de_DE:
      '3D-Viewer neu erstellt und Ruby- und Alpine-Abhängigkeiten aktualisiert.',
    pl_PL:
      'Przebudowano przeglądarkę 3D i zaktualizowano zależności Ruby i Alpine.',
    fr_FR:
      'Recompilation de la visionneuse 3D et mise à jour des dépendances Ruby et Alpine.',
  },
  migrations: {
    up: async ({ effects }) => {},
    down: IMPOSSIBLE,
  },
})
