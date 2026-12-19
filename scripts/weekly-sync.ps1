#Requires -Version 5.1
# Weekly sync: regenerate docs/vault-weekly.md in the Griot-Personal-Vault docs repo
# from the Griot vault git history, then commit and push. Run every Saturday 00:00 local.
$ErrorActionPreference = 'Stop'
$VaultPath = 'C:\Users\jleon\Box\Griot'
$DocsPath  = 'C:\Users\jleon\Griot-Personal-Vault'
$LogPath   = Join-Path $DocsPath 'scripts\weekly-sync.log'
$OutFile   = Join-Path $DocsPath 'docs\vault-weekly.md'

function Write-Log($msg) {
  $line = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' ' + $msg
  Add-Content -Path $LogPath -Value $line
}

try {
  Write-Log '=== weekly sync start ==='
  $now = Get-Date
  $daysSinceSaturday = ([int]$now.DayOfWeek - 6 + 7) % 7
  $windowEnd = $now.Date.AddDays(-$daysSinceSaturday)
  $windowStart = $windowEnd.AddDays(-7)
  Write-Log ("window: " + $windowStart.ToString('yyyy-MM-dd HH:mm') + " to " + $windowEnd.ToString('yyyy-MM-dd HH:mm'))

  git -C $VaultPath pull --ff-only
  git -C $DocsPath pull --ff-only

  $since = $windowStart.ToString('yyyy-MM-dd HH:mm:ss')
  $until = $windowEnd.ToString('yyyy-MM-dd HH:mm:ss')
  $commitCount = (git -C $VaultPath log --since=$since --until=$until --oneline | Measure-Object -Line).Lines
  $commits = git -C $VaultPath log --since=$since --until=$until --pretty=format:'- %h %ad %s' --date=iso

  $allFiles = git -C $VaultPath ls-files
  $totalFiles = ($allFiles | Measure-Object -Line).Lines
  $mdFiles = ($allFiles | Where-Object { $_ -like '*.md' } | Measure-Object -Line).Lines
  $byFolder = $allFiles | Group-Object { ($_ -split '/')[0] } | Sort-Object Count -Descending | ForEach-Object { '- ' + $_.Name + ': ' + $_.Count }

  $auditPath = Join-Path $VaultPath 'Vault_Audit_Log.md'
  $auditRuns = 0
  if (Test-Path $auditPath) { $auditRuns = (Select-String -Path $auditPath -Pattern '^## ' | Measure-Object -Line).Lines }

  $lines = @(
    '# Vault weekly sync',
    '',
    'Auto-generated every Saturday at 00:00 local time from the Griot vault git history. Do not edit by hand.',
    '',
    '## Window',
    '',
    ('- From: ' + $windowStart.ToString('yyyy-MM-dd HH:mm')),
    ('- To: ' + $windowEnd.ToString('yyyy-MM-dd HH:mm')),
    '',
    '## Changes in window',
    '',
    ('- Commits: ' + $commitCount),
    ''
  )
  if ($commitCount -gt 0) { $lines += $commits; $lines += '' } else { $lines += '- No commits in this window.'; $lines += '' }
  $lines += '## Vault snapshot'
  $lines += ''
  $lines += ('- Total tracked files: ' + $totalFiles)
  $lines += ('- Markdown notes: ' + $mdFiles)
  $lines += ('- Audit-log run sections: ' + $auditRuns)
  $lines += ''
  $lines += '### Files by top-level folder'
  $lines += ''
  $lines += $byFolder
  $lines += ''
  $lines += ('- Generated: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
  $lines += ''

  $lines | Set-Content -Path $OutFile -Encoding UTF8

  Push-Location $DocsPath
  git add docs/vault-weekly.md
  $status = git status --porcelain
  if ($status) {
    git commit -m ("docs: weekly vault sync " + $windowEnd.ToString('yyyy-MM-dd'))
    git push
    Write-Log 'committed and pushed weekly sync'
  } else {
    Write-Log 'no changes; nothing to push'
  }
  Pop-Location
  Write-Log '=== weekly sync done ==='
} catch {
  Write-Log ("ERROR: " + $_.Exception.Message)
  throw
}
