import { FileHelper, z } from '@start9labs/start-sdk'
import { sdk } from './sdk'
import { i18n } from './i18n'

export const uiPort = 3214
export const settings = FileHelper.json(
  { base: sdk.volumes.store, subpath: 'settings.json' },
  z.object({
    secret: z.string().min(64),
    ownerId: z.number().int().positive().optional(),
    primaryUrl: z.string().optional(),
  }),
)
export const primaryUrl = sdk.setupPrimaryUrl({
  id: 'set-primary-url',
  hostId: 'web',
  interfaceId: 'web',
  ssl: true,
  metadata: {
    name: i18n('Set primary URL'),
    description: i18n(
      'Choose the HTTPS address for links. Manyfold restarts to apply the change.',
    ),
    warning: null,
    allowedStatuses: 'any',
    group: null,
    visibility: 'enabled',
  },
  field: { name: i18n('URL'), description: null },
  get: settings.read((s) => s.primaryUrl),
  set: (effects, url) => settings.merge(effects, { primaryUrl: url }),
})
export const mounts = () =>
  sdk.Mounts.of()
    .mountAssets({ subpath: null, mountpoint: '/opt/startos' })
    .mountVolume({
      volume: sdk.volumes.config,
      subpath: null,
      mountpoint: '/config',
      readonly: false,
    })
    .mountVolume({
      volume: sdk.volumes.models,
      subpath: null,
      mountpoint: '/models',
      readonly: false,
    })

export const environment = (secret: string, url: string | null) => {
  const address = url?.match(/^https:\/\/(\[[^\]]+\]|[^:/]+)(?::(\d+))?\/?$/)
  if (!address) throw new Error(i18n('Enable an HTTPS address for Manyfold.'))
  return {
    PUBLIC_HOSTNAME: address[1],
    PUBLIC_PORT: address[2] || '443',
    HTTPS_ONLY: 'enabled',
    MULTIUSER: 'enabled',
    REGISTRATION: 'disabled',
    FEDERATION: 'disabled',
    SECRET_KEY_BASE: secret,
    REDIS_URL: 'redis://127.0.0.1:6379',
    PUID: '1000',
    PGID: '1000',
    HOME: '/tmp',
    // Use Puma in single-process mode alongside Solo's two job workers.
    WEB_CONCURRENCY: '0',
    RAILS_MIN_THREADS: '2',
    RAILS_MAX_THREADS: '5',
    MANYFOLD_LOG_LEVEL: 'warn',
  }
}
