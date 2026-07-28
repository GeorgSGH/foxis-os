# GitHub Actions Setup for FOXIS OS CI/CD

## Overview

The FOXIS OS project uses GitHub Actions to automatically build ROM images when code is pushed or tags are created.

## Workflow File Structure

**Location:** `.github/workflows/build.yml`

### Triggers

```yaml
on:
  push:
    branches:
      - main          # Auto-build on push to main
      - develop       # Auto-build on push to develop
    tags:
      - 'v*'          # Auto-build + release on version tags
  pull_request:
    branches:
      - main          # Verify PR builds
  workflow_dispatch:  # Manual trigger from GitHub UI
    inputs:
      build_type:     # Choose build variant
```

## Quick Start

### 1. Push Workflow File to GitHub

```bash
# Copy workflow file to repository
mkdir -p .github/workflows
cp github_actions_workflow.yml .github/workflows/build.yml

# Commit and push
git add .github/
git commit -m "Add GitHub Actions CI/CD workflow"
git push origin main
```

### 2. Verify Workflow in GitHub UI

Go to: **Repository → Actions**

You should see "FOXIS OS Build & Release" workflow listed.

### 3. Trigger First Build

#### Option A: Push to main branch
```bash
git commit --allow-empty -m "Trigger first build"
git push origin main
```

#### Option B: Create and push tag
```bash
git tag -a v1.0.0 -m "Initial FOXIS OS Release"
git push origin v1.0.0
```

#### Option C: Manual trigger via GitHub UI
1. Go to **Actions** tab
2. Select "FOXIS OS Build & Release"
3. Click "Run workflow"
4. Choose build type (user/userdebug/eng)
5. Click "Run workflow"

## Workflow Steps Explained

### Phase 1: Setup (5-10 minutes)

```
✓ Install build dependencies (build-essential, gcc-aarch64, etc)
✓ Setup Java 8 environment
✓ Setup Python environment
```

### Phase 2: Source Download (30-60 minutes)

```
✓ Download AOSP 9.0 Pie source tree (~40GB)
✓ Clone yiesko kernel repository
```

### Phase 3: Device Configuration (5 minutes)

```
✓ Create device directory structure
✓ Copy device.mk, init.rc, recovery.fstab
✓ Setup SELinux policies
✓ Apply kernel defconfig
```

### Phase 4: Compilation (60-120 minutes)

```
✓ Compile Linux 4.9 kernel
✓ Build BusyBox ramdisk
✓ Compile AOSP system image
```

### Phase 5: Post-Processing (10 minutes)

```
✓ Collect system.img, boot.img, recovery.img
✓ Create flashable ZIP for TWRP
✓ Upload artifacts (30-day retention)
```

### Phase 6: Release (if tag-based) (5 minutes)

```
✓ Create GitHub Release
✓ Attach .img files and flashable ZIP
✓ Publish release notes
```

## Build Artifacts

All build artifacts are stored on GitHub and available for 30 days.

### Accessing Artifacts

1. Go to **Actions** → Completed workflow
2. Scroll to **Artifacts** section
3. Download desired image set

### Available Files

- `system.img` - System partition (3GB+)
- `boot.img` - Kernel + ramdisk (~20MB)
- `recovery.img` - Recovery partition (optional)
- `userdata.img` - Initial userdata partition
- `foxis-a20s-flashable.zip` - TWRP flashable format

## Automated Releases

### Tag-Based Releases

Releases are automatically created when you push version tags:

```bash
# Create and push a version tag
git tag -a v1.0.0 -m "FOXIS OS v1.0.0 Release"
git push origin v1.0.0

# GitHub Actions will:
# 1. Build ROM
# 2. Create Release
# 3. Attach all .img files
# 4. Publish release notes
```

### Release Notes

Automatically generated from commit messages between tags:

```markdown
# FOXIS OS Release for Samsung Galaxy A20s

**Build Date:** [automatic]
**Commit:** [automatic]

## Contents
- system.img - System partition
- boot.img - Kernel + ramdisk
- flashable.zip - TWRP flashable format

## Features
✓ Pure AOSP without bloatware
✓ Custom kernel (Linux 4.9)
✓ Permissive SELinux
```

## Customization

### Build Type Selection

Modify the `build_type` input in workflow:

```yaml
inputs:
  build_type:
    description: 'Build type'
    default: 'userdebug'    # Change to 'user' or 'eng'
    options:
      - user        # Production build (minimal output)
      - userdebug   # Debug build (more logging)
      - eng         # Engineering build (verbose)
```

### Parallel Jobs

Change number of build jobs (currently nproc):

```yaml
env:
  # Add to workflow env section
  BUILD_JOBS: 4  # Reduce if runner runs out of memory
```

### Retention Policy

Change artifact retention from 30 days:

```yaml
- uses: actions/upload-artifact@v3
  with:
    retention-days: 60  # Change this value
```

## Troubleshooting

### Build Timeout (>480 minutes)

**Problem:** Workflow times out

**Solution:** GitHub runners have 360 minute timeout for free tier

```yaml
# In workflow file, increase timeout:
timeout-minutes: 480  # Already set, but can increase further
```

**Alternative:** 
- Run locally with `./scripts/build.sh`
- Use GitHub Enterprise or self-hosted runners

### Disk Space Error

**Problem:** "No space left on device"

**Solution:** GitHub runners have ~14GB available disk

- Use shallow clone: `--depth=1` (already done)
- Reduce ccache size in workflow
- Delete build artifacts between runs

### AOSP Download Fails

**Problem:** Repository sync fails/timeout

**Solution:** 
- Increase sync jobs: `-j 4` → `-j 2`
- Retry workflow (failed jobs can resume)

### Kernel Compilation Error

**Problem:** "CONFIG_ARCH_MSM8953 not found"

**Solution:**
- Verify kernel repo is cloned correctly
- Check defconfig path in workflow
- Compare with yiesko kernel branch

### Release Not Created

**Problem:** Tag pushed but no release appeared

**Solution:**
- Tag must match format: `v*.*.*` (e.g., `v1.0.0`)
- Workflow must complete successfully first
- Check GitHub token permissions

## Performance Tips

### Speed Up Builds

1. **Use ccache** (already enabled):
   ```yaml
   USE_CCACHE: 1
   CCACHE_DIR: .ccache
   CCACHE_SIZE: 50G
   ```

2. **Reduce job count** if runner OOMs:
   ```yaml
   -j $(nproc)  # → -j 4
   ```

3. **Shallow clone** (already done):
   ```yaml
   repo init --depth=1  # Only clone latest commit
   ```

4. **Prebuilt images** (advanced):
   - Store prebuilt system.img in Git LFS
   - Only rebuild on kernel/config changes

### Monitor Resource Usage

Check Actions logs for:
- Build duration trends
- Disk space usage
- Memory consumption
- CPU utilization

## Security

### GitHub Token Permissions

By default, `GITHUB_TOKEN` has limited permissions:
- Can create releases ✓
- Can upload artifacts ✓
- Cannot access private repos ✗
- Cannot trigger other workflows ✗

### Secrets Management

No secrets required for public build.

For private repos or notifications, add:

**Settings → Secrets and variables → Actions**

```bash
# Example: Telegram notifications (optional)
gh secret set TELEGRAM_TOKEN -b "your-token"
```

## Integration Examples

### Slack Notifications

Add to workflow:

```yaml
- name: Notify Slack on success
  if: success()
  uses: slackapi/slack-github-action@v1.24
  with:
    payload: |
      {
        "text": "FOXIS OS build succeeded",
        "attachments": [{
          "text": "system.img: ${{ steps.artifacts.outputs.system-size }}"
        }]
      }
  env:
    SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK }}
```

### Email Notifications

Use GitHub's built-in notifications:
- **Settings → Notifications**
- Check "Workflows" option
- Enable "Send notifications"

## Local Testing

### Test Workflow Locally

Use `act` tool:

```bash
# Install act (GitHub Actions locally)
# https://github.com/nektos/act

# Run workflow locally
act -j build

# Specify platform
act -l  # List available jobs
```

### Debug Workflow

Enable debug logging:

```bash
# Push with debug env var
ACTIONS_STEP_DEBUG=true git push origin main

# Then check Actions logs for detailed output
```

## Maintenance

### Weekly Checks

- Review failed builds (Actions tab)
- Check for stale branches
- Monitor disk usage in runner

### Monthly Tasks

- Update kernel patches
- Review dependency updates
- Test flashable zip on real device
- Archive old releases

### Quarterly

- AOSP security updates
- Kernel patches from yiesko
- Dependency version bumps

## Documentation

### Update Workflow Docs

Keep README.md in sync:

```markdown
## Automated Builds

This project uses GitHub Actions for CI/CD. Builds are triggered:

1. **On push to main/develop** - Automatic build
2. **On version tags** - Automatic build + release
3. **Manual trigger** - Via Actions UI

See [.github/workflows/build.yml](.github/workflows/build.yml) for details.
```

## Limits and Quotas

### GitHub Actions Quotas (Free Tier)

- **Concurrent jobs:** 20
- **Per-job timeout:** 360 minutes
- **Per-workflow timeout:** Unlimited (but monitor)
- **Artifact storage:** 500MB permanent
- **Artifact retention:** 90 days max

See: https://docs.github.com/en/billing/managing-billing-for-github-actions

### Storage Management

```bash
# Keep workflow artifacts clean
- name: Cleanup old artifacts
  run: |
    # Delete artifacts older than 30 days
    # (automatic with retention-days setting)
```

## References

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Workflow Syntax](https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions)
- [Artifacts API](https://docs.github.com/en/rest/actions/artifacts)
- [Releases API](https://docs.github.com/en/rest/releases)

---

**Last Updated:** 2024
**Maintainer:** FOXIS OS Team
**License:** GPLv3
