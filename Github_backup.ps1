# backup_github.ps1
# Script to mirror all GitHub repositories and also have a readable clone (Windows)

# =========================
# CONFIGURATION
# =========================
$USERNAME = "YOUR_GITHUB_USERNAME"          # <- replace with your GitHub username
$BACKUP_DIR = "$env:USERPROFILE\Desktop\github_backup" 

# Create backup folder if it doesn't exist
if (-Not (Test-Path $BACKUP_DIR)) {
    New-Item -ItemType Directory -Force -Path $BACKUP_DIR | Out-Null
}

Set-Location $BACKUP_DIR

# =========================
# Fetch list of repos via GitHub CLI
# =========================
Write-Host "Fetching repo list for $USERNAME..."
$repos = gh repo list $USERNAME --limit 1000 --json nameWithOwner -q '.[].nameWithOwner'

if (-Not $repos) {
    Write-Host "No repos found or GitHub CLI error."
    exit
}

# =========================
# Mirror backup and readable clone
# =========================
foreach ($repo in $repos) {
    $repoName = $repo.Split("/")[1]
    $mirrorPath = Join-Path $BACKUP_DIR "$repoName.git"
    $clonePath  = Join-Path $BACKUP_DIR "$repoName"  # readable folder

    # --- Mirror ---
    if (-Not (Test-Path $mirrorPath)) {
        Write-Host "Creating mirror for $repo..."
        git clone --mirror "https://github.com/$repo.git" $mirrorPath
    } else {
        Write-Host "Updating mirror for $repo..."
        git --git-dir "$mirrorPath" remote update
    }

    # --- Readable clone ---
    if (-Not (Test-Path $clonePath)) {
        Write-Host "Creating readable clone for $repo..."
        git clone "$mirrorPath" $clonePath
    } else {
        Write-Host "Updating readable clone for $repo..."
        Set-Location $clonePath
        git pull
        Set-Location $BACKUP_DIR
    }
}

Write-Host "Backup and readable clones completed in $BACKUP_DIR"