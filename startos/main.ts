import { sdk } from './sdk'
import { i18n } from './i18n'
import { mounts, environment, settings, primaryUrl, uiPort } from './utils'

export const main = sdk.setupMain(async ({ effects }) => {
  const config = await settings.read().const(effects)
  if (!config?.ownerId)
    throw new Error(
      i18n('Create the admin account before opening the library.'),
    )
  const url = await primaryUrl.bestUsable(effects).const()
  const app = sdk.SubContainer.of(
    effects,
    { imageId: 'manyfold' },
    mounts().mountVolume({
      volume: sdk.volumes.queue,
      subpath: null,
      mountpoint: '/var/lib/redis',
      readonly: false,
    }),
    'manyfold',
  )
  return sdk.Daemons.of(effects).addDaemon('manyfold', {
    subcontainer: app,
    exec: {
      command: ['/bin/sh', '/opt/startos/start.sh'],
      runAsInit: true,
      env: {
        ...environment(config.secret, url),
        STARTOS_OWNER: String(config.ownerId),
      },
    },
    ready: {
      display: i18n('Model library'),
      gracePeriod: 240000,
      fn: async () => {
        const waiting = i18n('Waiting for the library and its job queue.')
        const ready = i18n('The library is ready.')
        const port = await sdk.healthCheck.checkPortListening(effects, uiPort, {
          successMessage: ready,
          errorMessage: waiting,
        })
        if (port.result !== 'success') return port
        return sdk.healthCheck.runHealthScript(
          ['/bin/sh', '/opt/startos/health.sh'],
          app,
          {
            message: () => ready,
            errorMessage: waiting,
          },
        )
      },
    },
    requires: [],
  })
})
