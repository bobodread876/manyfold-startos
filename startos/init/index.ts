import { utils } from '@start9labs/start-sdk'
import { sdk } from '../sdk'
import { dependencies } from '../dependencies'
import { setInterfaces } from '../interfaces'
import { versionGraph } from '../versions'
import { actions, setPassword } from '../actions'
import { restoreInit } from '../backups'
import { settings } from '../utils'
import { i18n } from '../i18n'

const setup = sdk.setupOnInit(async (effects) => {
  if (!(await settings.read().once()))
    await settings.write(effects, {
      secret: utils.getDefaultString({ charset: 'a-z,A-Z,0-9', len: 128 }),
    })
  if (!(await settings.read((s) => s.ownerId).const(effects)))
    await sdk.action.createOwnTask(effects, setPassword, 'critical', {
      reason: i18n('Create the admin account before opening the library.'),
    })
})
export const init = sdk.setupInit(
  restoreInit,
  versionGraph,
  setup,
  setInterfaces,
  actions,
  dependencies,
)
export const uninit = sdk.setupUninit(versionGraph)
