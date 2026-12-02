# Locale parity rules

<!-- init.sh fills {{I18N_LOCALE}} (e.g. es) and its language name. Add the
     reason parity matters for this project's audience in one sentence. -->

A missing or stale `/{{I18N_LOCALE}}/` page is an access failure, not a polish
item.

- **Every page ships in every locale.** Default locale at `/path`,
  `{{I18N_LOCALE}}` at `/{{I18N_LOCALE}}/path`. No single-locale pages,
  including 404s, legal pages and redirect targets.
- **Every page change is double work.** Adding, editing, merging, renaming and
  deleting apply to both trees, including each tree's redirect.
- **Redirects for routes this site owns come in pairs.** Legacy inbound URLs
  that never had a localized version are the exception; don't invent twins
  for URLs that never existed.
- **Localized pages declare their locale** (`<html lang>`, `hreflang`,
  OpenGraph locale), usually through a layout prop. A page that forgets it
  reads as the default language to assistive tech and search engines.
- **Links inside localized pages point at localized destinations.** A bare
  default-locale internal link inside `src/pages/{{I18N_LOCALE}}/**` drops the
  reader back into the default language.
- **Shared components with copy have twins** in a parallel
  `{{I18N_LOCALE}}/` directory, or read strings from a per-locale dictionary.
  When one changes structurally, the other changes with it.
- **Translate meaning, not words.** If a translation is uncertain, flag it
  rather than shipping a guess.
- **Data files:** locale-neutral values (phone, address) are shared; copy
  carries every locale's variant. Never render default-locale copy on a
  localized page.

## The check

Before calling page work done, state which default-locale file and which
`{{I18N_LOCALE}}` file changed. If the answer is only one, the work isn't done.
The `post-i18n-parity` hook names the twin at edit time.
