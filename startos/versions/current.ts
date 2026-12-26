import { IMPOSSIBLE, VersionInfo } from '@start9labs/start-sdk'

export const current = VersionInfo.of({
  version: '0.155.0:2',
  releaseNotes: {
    en_US: 'Updated the Puma web server to 8.1.3.',
    es_ES: 'Servidor web Puma actualizado a la versión 8.1.3.',
    de_DE: 'Puma-Webserver auf Version 8.1.3 aktualisiert.',
    pl_PL: 'Zaktualizowano serwer WWW Puma do wersji 8.1.3.',
    fr_FR: 'Mise à jour du serveur web Puma vers la version 8.1.3.',
  },
  migrations: {
    up: async ({ effects }) => {},
    down: IMPOSSIBLE,
  },
})
