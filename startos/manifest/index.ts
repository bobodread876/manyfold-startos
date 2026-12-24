import { setupManifest } from '@start9labs/start-sdk'
import { long, short } from './i18n'

export const manifest = setupManifest({
  id: 'manyfold',
  title: 'Manyfold',
  license: 'AGPL-3.0-only',
  packageRepo: 'https://github.com/bobodread876/manyfold-startos',
  upstreamRepo: 'https://github.com/manyfold3d/manyfold',
  donationUrl: 'https://opencollective.com/manyfold',
  marketingUrl: 'https://manyfold.app',
  description: { short, long },
  volumes: ['store', 'config', 'models', 'queue'],
  images: {
    manyfold: {
      source: {
        dockerBuild: {},
      },
      arch: ['x86_64', 'aarch64'],
    },
  },
})
