#Requires -Version 5.1
# Weekly sync v2: prepend a run section (newest-first, audit-log format) to
# docs/vault-weekly.md in the Griot-Personal-Vault docs repo.
# Section lines follow the Vault_Audit_Log convention: - ACTION path - reason.
# Run every Saturday 00:00 local.
$ErrorActionPreference = 'Stop'
$VaultPath = 'C:\\Users\\jleon\\Box\\Griot'
$DocsPath  = 'C:\\Users\\jleon\\Griot-Personal-Vault'
$LogPath   = Join-Path $DocsPath 'scripts\\weekly-sync.log'
$OutFile   = Join-Path $DocsPath 'docs\\vault-weekly.md'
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

  $pulls = 0
  $ErrorActionPreference = 'Continue'
  git -C $VaultPath pull --ff-only 2>$null; if ($LASTEXITCODE -eq 0) { $pulls++ }
  git -C $DocsPath pull --ff-only 2>$null; if ($LASTEXITCODE -eq 0) { $pulls++ }
  $ErrorActionPreference = 'Stop'

  $since = $windowStart.ToString('yyyy-MM-dd HH:mm:ss')
  $until = $windowEnd.ToString('yyyy-MM-dd HH:mm:ss')
  $commitCount = @(git -C $VaultPath log --since=$since --until=$until --pretty=format:'%h').Count
  $baseSha = git -C $VaultPath rev-list -1 --before=$since HEAD
   $changed = git -C $VaultPath diff --name-status "$baseSha..HEAD" 2>$null | Where-Object {
    $_ -match '\S' -and
    $_ -notmatch '^\w\s+\.' -and
    $_ -notmatch 'smart-env' -and
    $_ -notmatch 'Inbox/\.audit-last|Inbox/audit' -and
    $_ -notmatch 'Vault_Audit_Log\.md'
  }

  $allFiles = git -C $VaultPath ls-files
  $totalFiles = @($allFiles).Count

  $runId = 'RUN-' + $windowEnd.ToString('yyyy-MM-dd')
  $section = @(
    ''
    "### $($now.ToString('yyyy-MM-dd HH:mm')) · [$runId · weekly sync · git window $($windowStart.ToString('yyyy-MM-dd'))..$($windowEnd.ToString('yyyy-MM-dd'))]"
  )
  if ($changed) {
    $section += ($changed | Where-Object { $_ -match '\S' } | ForEach-Object {
      $parts = $_ -split '\s+', 2
      "- CHANGED $($parts[0]) $($parts[1]) - weekly sync window"
    })
  } else { $section += '- CHANGED (none)' }
  $section += "- SNAPSHOT $commitCount commits, $pulls pulls in window, $totalFiles files total - weekly sync snapshot"
  $section += "- SUMMARY: weekly sync $dash $commitCount commits, $pulls pulls, $(@($changed).Count) changed. Logged: yes"
  $section += ''

  if (-not (Test-Path $OutFile)) {
    @('# Vault weekly sync','','Auto-generated every Saturday at 00:00 local time. Append-only; do not edit by hand.') |
      Set-Content -Path $OutFile -Encoding UTF8
  }
  $logLines = Get-Content -Path $OutFile -Encoding UTF8
  $idx = 0
while ($idx -lt $logLines.Count -and $logLines[$idx] -notmatch '^(#{2,3} |\d{4}-\d{2}-\d{2}[ ·])') { $idx++ }  $head = if ($idx -gt 0) { $logLines[0..($idx-1)] } else { @() }
  $tail = if ($idx -lt $logLines.Count) { $logLines[$idx..($logLines.Count-1)] } else { @() }
  (@($head) + @($section) + @($tail)) | Set-Content -Path $OutFile -Encoding UTF8
  Write-Log "wrote section: $commitCount commits, $pulls pulls"

  git -C $DocsPath add docs/vault-weekly.md
  git -C $DocsPath commit -m "docs: weekly vault sync $($windowEnd.ToString('yyyy-MM-dd')) window (newest-first, audit format)"
  git -C $DocsPath push
  Write-Log '=== weekly sync done ==='
} catch {
  Write-Log "ERROR: $_"
  exit 1
}