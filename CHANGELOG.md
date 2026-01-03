# Changelog

All notable changes to Cryptobsidian Secure Shutdown will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-03

### Added
- Initial release of Cryptobsidian Secure Shutdown
- Browser history cleanup (Chrome, Edge, Firefox)
- Windows temporary file removal
- File Explorer history cleanup (recent files, jump lists, run history)
- Clipboard clearing
- RAM overwrite with cryptographically secure random data (3-pass DoD standard)
- Configurable RAM wipe passes via `-RAMPasses` parameter
- Test mode via `-Shutdown:$false` parameter
- Optional RAM wipe skip via `-WipeRAM:$false` parameter
- Automated installer (INSTALL.bat)
- Desktop shortcut creation
- Comprehensive error handling with graceful fallbacks
- Color-coded status output (green = success, yellow = in progress, red = error)

### Security Features
- RNGCryptoServiceProvider for secure random data generation
- Multi-pass memory overwrite to prevent data recovery
- Forced garbage collection to ensure memory release
- No external dependencies (pure PowerShell)
- Open source for full auditability

### Documentation
- Complete README.md with usage examples
- Troubleshooting guide
- Performance benchmarks
- Security limitations disclosure
- MIT License

---

## [Unreleased]

### Planned Features
- SSD-specific secure deletion methods
- Network trace cleanup (DNS cache, etc.)
- Email client history cleanup (Outlook, Thunderbird)
- Scheduled shutdown automation
- GUI version for non-technical users
- Logging option for audit trails
- Custom cleanup profiles

---

## Version History

- **1.0.0** - Initial public release (2026-01-03)
