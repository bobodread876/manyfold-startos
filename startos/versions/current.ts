import { IMPOSSIBLE, VersionInfo } from '@start9labs/start-sdk'

export const current = VersionInfo.of({
  version: '0.156.0:0',
  releaseNotes: {
    en_US: 'Manyfold 0.156.0. Updated the Puma web server to 8.1.5.',
    es_ES:
      'Manyfold 0.156.0. Servidor web Puma actualizado a la versión 8.1.5.',
    de_DE: 'Manyfold 0.156.0. Puma-Webserver auf Version 8.1.5 aktualisiert.',
    pl_PL: 'Manyfold 0.156.0. Zaktualizowano serwer WWW Puma do wersji 8.1.5.',
    fr_FR:
      'Manyfold 0.156.0. Mise à jour du serveur web Puma vers la version 8.1.5.',
  },
  migrations: {
    up: async ({ effects }) => {},
    down: IMPOSSIBLE,
  },
})
