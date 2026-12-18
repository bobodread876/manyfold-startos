import { utils, z } from '@start9labs/start-sdk'
import { sdk } from '../sdk'
import { i18n } from '../i18n'
import { settings, primaryUrl, mounts, environment } from '../utils'

export const setPassword = sdk.Action.withoutInput(
  'set-password',
  async ({ effects }) => ({
    name: i18n('Set admin password'),
    description: i18n(
      'Generate a password for the original administrator. Stop Manyfold first.',
    ),
    warning: (await settings.read((s) => s.ownerId).const(effects))
      ? i18n('This replaces the current admin password.')
      : null,
    allowedStatuses: 'only-stopped',
    group: null,
    visibility: 'enabled',
  }),
  async ({ effects }) => {
    const state = await settings.read().once()
    if (!state) throw new Error(i18n('Missing service settings.'))
    const password = utils.getDefaultString({ charset: 'a-z,A-Z,0-9', len: 36 })
    const env = environment(
      state.secret,
      await primaryUrl.bestUsable(effects).once(),
    )
    const [ownerId, email] = await sdk.SubContainer.withTemp(
      effects,
      { imageId: 'manyfold' },
      mounts(),
      'setup',
      async (sub) => {
        const { stdout } = await sub.execFail(
          ['/bin/sh', '/opt/startos/admin.sh'],
          {
            input: password,
            timeout: 300000,
            env: {
              ...env,
              ...(state.ownerId
                ? { STARTOS_OWNER: String(state.ownerId) }
                : {}),
            },
          },
        )
        const record = stdout.toString().match(/^STARTOS_OWNER=(.+)$/m)
        if (!record)
          throw new Error(i18n('Could not verify the admin account.'))
        return z
          .tuple([z.number().int().positive(), z.string()])
          .parse(JSON.parse(record[1]))
      },
    )
    await settings.merge(effects, { ownerId })
    return {
      version: '1' as const,
      title: i18n('Admin credentials'),
      message: i18n('Save these details, then start Manyfold and sign in.'),
      result: {
        type: 'group' as const,
        value: [
          {
            type: 'single' as const,
            name: i18n('Email'),
            description: null,
            value: email,
            masked: false,
            copyable: true,
            qr: false,
            launchable: false,
          },
          {
            type: 'single' as const,
            name: i18n('Password'),
            description: null,
            value: password,
            masked: true,
            copyable: true,
            qr: false,
            launchable: false,
          },
        ],
      },
    }
  },
)
export const actions = sdk.Actions.of()
  .addAction(setPassword)
  .addAction(primaryUrl.action)
