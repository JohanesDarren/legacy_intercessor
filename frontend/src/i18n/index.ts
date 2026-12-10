import { createI18n } from 'vue-i18n'
import id from './id-ID'
import en from './en-US'

/**
 * Bahasa Indonesia is the default locale (PRD Q-04 assumption), with English
 * available from Settings. Every user-visible string comes from these files.
 */
const stored = typeof localStorage !== 'undefined' ? localStorage.getItem('li.locale') : null
const initialLocale = stored === 'en-US' ? 'en-US' : 'id-ID'
if (typeof document !== 'undefined') document.documentElement.lang = initialLocale.slice(0, 2)

export const i18n = createI18n({
  legacy: false,
  locale: initialLocale,
  fallbackLocale: 'en-US',
  messages: { 'id-ID': id, 'en-US': en },
})

export function setLocale(locale: string) {
  i18n.global.locale.value = locale as 'id-ID' | 'en-US'
  localStorage.setItem('li.locale', locale)
  document.documentElement.setAttribute('lang', locale.slice(0, 2))
}

export default i18n
