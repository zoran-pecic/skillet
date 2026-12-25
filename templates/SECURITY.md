# Security: what we protect, from whom (copy to docs/SECURITY.md, one page)

Claude reads this before planning and reviewing. Without it, it guesses: too careful in one place, too loose in another.

- **App and users:** <internal tool for 5 people / public site / offices that must not see each other's data>
- **Worth protecting:** <customer data, offers and prices, documents, sign-in>
- **Who could misuse it:** <a signed-in user from another company; anyone on the internet; a lost phone>
- **Must always hold:** <every query filtered by company; roles checked on the server; no personal data in logs>
- **We accept:** <no 2FA yet; an admin sees everything> because <reason>
- **Not a concern here:** <nation-state attackers; someone with access to the server>
- **Ask me first:** <auth, roles, file upload, anything that deletes customer data>
