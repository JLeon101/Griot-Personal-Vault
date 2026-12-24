#Requires -Version 5.1
# Weekly sync: prepend a run section (newest-first) to docs/vault-weekly.md in the
# Griot-Personal-Vault docs repo, from the Griot vault git history, then commit and push.
# Run every Saturday 00:00 local.
$ErrorActionPreference = 'Stop'
$VaultPath = 'C:\Users\jleon\Box\Griot'
$DocsPath  = 'C:\Users\jleon\Griot-Personal-Vault'
$LogPath   = Join-Path $DocsPath 'scripts\weekly-sync.log'
$OutFile   = Join-Path $DocsPath 'docs\vault-weekly.md'
$dash      = [char]0x2014

function Write-Log($msg) {
  Add-Content -Path $LogPath -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' ' + $msg)
}

try {
  Write-Log '=== weekly sync start ==='
  $now = Get-Date
  $daysSinceSaturday = ([int]$now.DayOfWeek - 6 + 7) % 7
  $windowEnd = $now.Date.AddDays(-$daysSinceSaturday)
  $windowStart = $windowEnd.AddDays(-7)

  $ErrorActionPreference = 'Continue'
  git -C $VaultPath pull --ff-only 2>$null
  git -C $DocsPath pull --ff-only 2>$null
  $ErrorActionPreference = 'Stop'

  $since = $windowStart.ToString('yyyy-MM-dd HH:mm:ss')
  $until = $windowEnd.ToString('yyyy-MM-dd HH:mm:ss')
  $commits = git -C $VaultPath log --since=$since --until=$until --pretty=format:'%h %ad %s' --date=iso
  $commitCount = @($commits).Count

  $allFiles = git -C $VaultPath ls-files
  $totalFiles = @($allFiles).Count
  $mdFiles = @($allFiles | Where-Object { $_ -like '*.md' }).Count
  $byFolder = $allFiles | Group-Object { if ($_.Contains('/')) { ($_ -split '/')[0] } else { '(root)' } } | Sort-Object Count -Descending | ForEach-Object { 'FOLDER ' + $_.Name + ' ' + $dash + ' ' + $_.Count + ' files' }

  $runId = 'RUN-' + $windowEnd.ToString('yyyy-MM-dd')
  $section = @(
    ''
    "### $($now.ToString('yyyy-MM-dd HH:mm')) · [$runId · weekly sync · git window $($windowStart.ToString('yyyy-MM-dd'))..$($windowEnd.ToString('yyyy-MM-dd'))]"
    "- WINDOW $($windowStart.ToString('yyyy-MM-dd HH:mm')) to $($windowEnd.ToString('yyyy-MM-dd HH:mm')) $dash $commitCount commits"
  )
  if ($commitCount -gt 0) { $section += ($commits | ForEach-Object { "- $_" }) } else { $section += '- COMMIT (none)' }
  $section += @(
    "- SNAPSHOT total files: $totalFiles"
    "- SNAPSHOT markdown notes: $mdFiles"
  )
  $section += ($byFolder | ForEach-Object { "- $_" })
  $section += "- SUMMARY: weekly sync $dash $commitCount commits in window, snapshot $totalFiles files. Logged: yes"
  $section += ''

  if (-not (Test-Path $OutFile)) {
    @('# Vault weekly sync','','Auto-generated every Saturday at 00:00 local time from the Griot vault git history. Append-only; do not edit by hand.') |
      Set-Content -Path $OutFile -Encoding UTF8
  }
  # newest-first: insert the new section right after the header, before the first existing section
  $logLines = Get-Content -Path $OutFile -Encoding UTF8
  $idx = 0
  while ($idx -lt $logLines.Count -and $logLines[$idx] -notmatch '^(### |\d{4}-\d{2}-\d{2}[ ·])') { $idx++ }
  $head = if ($idx -gt 0) { $logLines[0..($idx-1)] } else { @() }
  $tail = if ($idx -lt $logLines.Count) { $logLines[$idx..($logLines.Count-1)] } else { @() }
  (@($head) + @($section) + @($tail)) | Set-Content -Path $OutFile -Encoding UTF8

  Push-Location $DocsPath
  git add docs/vault-weekly.md scripts/weekly-sync.ps1
  if (git status --porcelain) {
    git commit -m ('docs: weekly vault sync ' + $windowEnd.ToString('yyyy-MM-dd'))
    git push
    Write-Log 'committed and pushed weekly sync'
  } else {
    Write-Log 'no changes; nothing to push'
  }
  Pop-Location
  Write-Log '=== weekly sync done ==='
} catch {
  Write-Log ('ERROR: ' + $_.Exception.Message)
  throw
}
