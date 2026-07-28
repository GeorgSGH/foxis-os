# GitHub Repository Setup for FOXIS OS

## Repository Structure

```
foxis-os/
├── .github/
│   ├── workflows/
│   │   └── build.yml                 ← Main build workflow
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug_report.md
│   │   └── feature_request.md
│   └── PULL_REQUEST_TEMPLATE.md
│
├── device/samsung/a20s/              ← Device configuration
│   ├── device.mk
│   ├── AndroidProducts.mk
│   ├── AndroidBoard.mk
│   ├── init.rc
│   ├── init.a20s.rc
│   ├── ueventd.rc
│   ├── recovery.fstab
│   ├── sepolicy/
│   │   ├── file_contexts
│   │   └── domain.te
│   ├── proprietary/                  ← (optional) Vendor blobs
│   │   └── .gitkeep
│   └── patches/
│       └── kernel-panic.patch
│
├── kernel/
│   ├── msm-4.9_foxis_defconfig       ← Kernel config
│   └── README.md                      ← Kernel notes
│
├── scripts/
│   ├── build.sh                       ← Local build script
│   ├── flash.sh                       ← Flashing helper
│   ├── setup-env.sh                   ← Environment setup
│   └── download-aosp.sh               ← AOSP downloader
│
├── docs/
│   ├── BUILDING.md                    ← Build guide
│   ├── FLASHING.md                    ← Flash guide
│   ├── TROUBLESHOOTING.md             ← Common issues
│   ├── KERNEL_NOTES.md                ← Kernel specifics
│   └── ARCHITECTURE.md                ← System design
│
├── .gitignore                         ← Git ignore rules
├── README.md                          ← Project overview
├── LICENSE                            ← GPLv3 full text
├── CHANGELOG.md                       ← Version history
└── CONTRIBUTING.md                    ← Contribution guide
```

## Initial Setup Steps

### 1. Create GitHub Repository

```bash
# Login to GitHub and create new repository: foxis-os

# Clone locally
git clone https://github.com/yourusername/foxis-os.git
cd foxis-os

# Initialize git
git init
git config user.name "Your Name"
git config user.email "your.email@example.com"
```

### 2. Create Directory Structure

```bash
mkdir -p .github/workflows
mkdir -p .github/ISSUE_TEMPLATE
mkdir -p device/samsung/a20s/{sepolicy,proprietary,patches}
mkdir -p kernel
mkdir -p scripts
mkdir -p docs

touch .gitignore
touch device/samsung/a20s/proprietary/.gitkeep
```

### 3. Place Configuration Files

```bash
# Copy device configs
cp device_mk device/samsung/a20s/device.mk
cp AndroidProducts_mk device/samsung/a20s/AndroidProducts.mk
cp init_rc device/samsung/a20s/init.rc
cp msm-4.9_foxis_defconfig kernel/msm-4.9_foxis_defconfig

# Copy workflow
cp github_actions_workflow.yml .github/workflows/build.yml

# Create Android board makefile
touch device/samsung/a20s/AndroidBoard.mk
touch device/samsung/a20s/init.a20s.rc
touch device/samsung/a20s/ueventd.rc
touch device/samsung/a20s/sepolicy/file_contexts
touch device/samsung/a20s/sepolicy/domain.te
```

## GitHub Actions Configuration

### Create .github/workflows/build.yml

Copy `github_actions_workflow.yml` to `.github/workflows/build.yml`

### Workflow Features

- **Automatic builds** on push to main/develop branches
- **Tag-based releases** when tagging commits with `v*`
- **Manual trigger** via GitHub Actions UI
- **Parallel builds** (user, userdebug, eng)
- **Artifact storage** (30-day retention)
- **Automated releases** with flashable zips

## Create Supporting Documentation

### 1. README.md

```markdown
# FOXIS OS

Custom AOSP 9.0 Pie ROM for Samsung Galaxy A20s

- **Device:** Samsung Galaxy A20s (SM-A207F)
- **Platform:** Qualcomm Snapdragon 450 (msm8953)
- **AOSP:** Android 9.0 Pie
- **License:** GPLv3

## Quick Start

### Build Locally
```bash
./scripts/setup-env.sh
./scripts/build.sh
```

### Flash to Device
```bash
./scripts/flash.sh
```

## Documentation

- [Building Guide](docs/BUILDING.md)
- [Flashing Guide](docs/FLASHING.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)

## Repository

- **Main Repo:** [GitHub](https://github.com/yourusername/foxis-os)
- **Kernel:** [yiesko/android_kernel_samsung_a20s](https://github.com/yiesko/android_kernel_samsung_a20s)
- **AOSP:** [android.googlesource.com](https://android.googlesource.com)

## Features

✓ Pure AOSP without Samsung/Google apps
✓ Permissive SELinux for development
✓ Custom kernel (Linux 4.9)
✓ BusyBox initramfs pre-boot layer
✓ Framebuffer console support
✓ No encryption (FBE/FDE disabled)

## Legal

Licensed under GNU General Public License v3.0

See [LICENSE](LICENSE) for full text.
```

### 2. CHANGELOG.md

```markdown
# Changelog

## [Unreleased]

## [1.0.0] - 2024-01-XX

### Added
- Initial FOXIS OS release
- Device config for Samsung Galaxy A20s
- Kernel 4.9 with custom defconfig
- BusyBox initramfs layer
- GitHub Actions CI/CD pipeline

### Changed
- Removed Samsung bloatware
- Removed Google services (no GAPPS)
- Forced permissive SELinux

### Fixed
- Kernel compilation errors
- Thermal zone detection

[1.0.0]: https://github.com/yourusername/foxis-os/releases/tag/v1.0.0
```

### 3. CONTRIBUTING.md

```markdown
# Contributing to FOXIS OS

## Pull Request Process

1. Fork the repository
2. Create feature branch: `git checkout -b feature/my-feature`
3. Make changes
4. Test locally: `./scripts/build.sh`
5. Commit: `git commit -am 'Add feature'`
6. Push: `git push origin feature/my-feature`
7. Open Pull Request

## Code Style

- Follow AOSP code style
- Use meaningful commit messages
- Comment complex kernel changes

## Reporting Issues

Use GitHub Issues with:
- Device info (A20s/SM-A207F)
- Build type (user/userdebug/eng)
- Error logs/logs
- Steps to reproduce

## License

All contributions must be compatible with GPLv3
```

### 4. .gitignore

```
# Build artifacts
out/
build/
*.img
*.zip
*.apk
*.dex
*.so
*.o
*.a

# Temporary files
*.tmp
*.swp
*.swo
*~
.DS_Store

# IDE
.idea/
.vscode/
*.iml
*.swp

# Logs
*.log
build.log

# AOSP specific
.python-version
prebuilts/
.repo/

# Local configs
local.properties

# ccache
.ccache/
```

## GitHub Secrets Setup

Go to **Settings → Secrets and variables → Actions** and add:

### Optional Secrets (for releases)

- `RELEASE_TOKEN`: GitHub token for creating releases (auto-generated)
- `TELEGRAM_TOKEN`: (optional) For build notifications

### Example Secrets Management

```bash
# GitHub CLI example
gh secret set RELEASE_TOKEN -b "your-token"

# Or manually via GitHub Web UI:
# Settings → Secrets and variables → Actions → New repository secret
```

## GitHub Pages Setup (Optional)

Create GitHub Pages for documentation:

```bash
# Create docs branch
git checkout --orphan gh-pages
git rm -rf .

# Create docs structure
mkdir -p docs/_includes
touch docs/index.md
touch docs/CNAME (if using custom domain)

# Commit and push
git add .
git commit -m "Initial GitHub Pages setup"
git push origin gh-pages
```

Edit `Settings → Pages` and select `gh-pages` branch.

## Branch Strategy

```
main (stable releases)
  └── develop (integration branch)
       ├── feature/kernel-update
       ├── feature/security-patch
       └── bugfix/thermal-issue
```

## Versioning

Follow Semantic Versioning: `MAJOR.MINOR.PATCH`

- **MAJOR**: Major kernel/AOSP updates
- **MINOR**: New features/device variants
- **PATCH**: Bug fixes, security patches

Example tags:
```bash
git tag -a v1.0.0 -m "FOXIS OS v1.0.0 Release"
git push origin v1.0.0
```

## Release Checklist

- [ ] Update CHANGELOG.md
- [ ] Bump version numbers
- [ ] Test build locally
- [ ] Create git tag (v*.*.*)
- [ ] Push tag to GitHub
- [ ] Verify automated release created
- [ ] Test flashable zip on device
- [ ] Publish release notes

## CI/CD Pipeline Status

Check workflow status at: `https://github.com/yourusername/foxis-os/actions`

### Build Triggers

1. **Push to main/develop** → Auto build
2. **Pull requests** → Run tests
3. **Tag v*.*.* ** → Create release
4. **Manual trigger** → Via Actions UI with options

## Troubleshooting Workflows

### Build Fails

1. Check logs: Actions tab → Failed workflow
2. Common issues:
   - AOSP download timeout (increase timeout in workflow)
   - Kernel compile error (check defconfig)
   - Disk space (GitHub runner has 14GB limit)

### Release Not Created

1. Ensure tag is pushed: `git push origin v1.0.0`
2. Check workflow secrets are set
3. Verify tag format matches `v*.*.*`

## Repository Statistics

Track via GitHub Insights:
- **Commits:** Shown in Insights → Network
- **Contributors:** Shown in Insights → Contributors
- **Issues:** Tracked in Issues tab
- **Releases:** Shown in Releases tab

## Links

- Repository: https://github.com/yourusername/foxis-os
- Issues: https://github.com/yourusername/foxis-os/issues
- Discussions: https://github.com/yourusername/foxis-os/discussions
- Wiki: https://github.com/yourusername/foxis-os/wiki

---

**License:** GPLv3
