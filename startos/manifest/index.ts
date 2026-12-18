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
        dockerTag:
          'ghcr.io/manyfold3d/manyfold-solo:0.155.0@sha256:5632a72ba7a65f9fb4ea33f040a32fbaaccf8ccf5e294d9088f084afc8a84139',
      },
      arch: ['x86_64', 'aarch64'],
    },
  },
})
