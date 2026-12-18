import { sdk } from './sdk'
import { uiPort, primaryUrl } from './utils'
import { i18n } from './i18n'
export const setInterfaces = sdk.setupInterfaces(async ({ effects }) => {
  const preferredLauncherAddress = await primaryUrl.bestUsable(effects).const()
  const host = sdk.MultiHost.of(effects, 'web')
  const origin = await host.bindPort(uiPort, { protocol: 'http' })
  const ui = sdk.createInterface(effects, {
    id: 'web',
    name: 'Manyfold',
    description: i18n('Browse and manage your 3D models.'),
    type: 'ui',
    masked: false,
    schemeOverride: null,
    username: null,
    path: '',
    query: {},
    preferredLauncherAddress,
  })
  return [await origin.export([ui])]
})
