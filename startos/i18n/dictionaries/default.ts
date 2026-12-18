export const DEFAULT_LANG = 'en_US'

const dict = {
  'Set primary URL': 0,
  'Choose the HTTPS address for links. Manyfold restarts to apply the change.': 1,
  'Enable an HTTPS address for Manyfold.': 2,
  'Browse and manage your 3D models.': 3,
  'Set admin password': 4,
  'Generate a password for the original administrator. Stop Manyfold first.': 5,
  'This replaces the current admin password.': 6,
  'Missing service settings.': 7,
  'Could not verify the admin account.': 8,
  'Admin credentials': 9,
  'Save these details, then start Manyfold and sign in.': 10,
  Email: 11,
  Password: 12,
  'Create the admin account before opening the library.': 13,
  'Model library': 14,
  'The library is ready.': 15,
  'Waiting for the library and its job queue.': 16,
  URL: 17,
} as const

/**
 * Plumbing. DO NOT EDIT.
 */
export type I18nKey = keyof typeof dict
export type LangDict = Record<(typeof dict)[I18nKey], string>
export default dict
