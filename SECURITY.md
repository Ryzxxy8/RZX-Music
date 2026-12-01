# Security Policy

## Supported versions

RZX Music is in early setup and does not yet have a published application release. Security support details will be updated when releases are available.

## Reporting a vulnerability

Please do not publish exploitable vulnerability details, credentials, API keys, signing keys, or private user data in a public issue.

Use GitHub's **Private vulnerability reporting** feature for this repository if it is enabled. Otherwise, contact the repository maintainer privately through an appropriate GitHub channel and include:

- A short description of the issue
- Steps to reproduce
- Potential impact
- A suggested mitigation, if known

Please allow reasonable time for investigation before publicly disclosing a vulnerability.

## Secrets and sensitive data

- Never commit passwords, access tokens, private keys, certificates, or production credentials.
- Keep local configuration out of version control.
- Rotate any secret that may have been exposed.
- Use placeholder values in examples and documentation.
