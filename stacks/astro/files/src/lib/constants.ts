// Facts about the organization live here and are imported everywhere they
// appear. Never retype a phone number, address or date inline
// (.claude/rules/code-style.md § Structure).

export const SITE = {
  name: '{{PROJECT_NAME}}',
  description: '{{PROJECT_SUMMARY_SHORT}}',
  url: '{{SITE_URL}}',
} as const;
