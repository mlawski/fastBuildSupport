param(
    [string]$GrammarDir = $env:GRAMMAR_DIR,
    [string]$QueryDir = (Join-Path $PSScriptRoot '..\languages\fastbuild'),
    [string]$FixtureDir = (Join-Path $PSScriptRoot '..\test\fixtures')
)
$ErrorActionPreference = 'Continue'   # tree-sitter writes warnings to stderr; 'Stop' would turn them into errors in PowerShell 5.1
if (-not $env:CC) { $env:CC = 'gcc' }

if (-not $GrammarDir) {
    # default: check out exactly the grammar commit that extension.toml pins
    $GrammarDir = Join-Path $PSScriptRoot '..\_grammar'
    $toml = Get-Content (Join-Path $PSScriptRoot '..\extension.toml') -Raw
    $repo = [regex]::Match($toml, 'repository\s*=\s*"([^"]+tree-sitter-fastbuild[^"]*)"').Groups[1].Value
    $rev  = [regex]::Match($toml, 'rev\s*=\s*"([0-9a-f]{40})"').Groups[1].Value
    if (-not (Test-Path $GrammarDir)) { git clone $repo $GrammarDir | Out-Null }
    git -C $GrammarDir fetch --all --tags --quiet
    git -C $GrammarDir checkout --quiet $rev
}

$list = Join-Path ([IO.Path]::GetTempPath()) 'fb-fixtures.txt'
[IO.File]::WriteAllLines($list, [string[]](Get-ChildItem $FixtureDir -Filter *.bff).FullName, (New-Object Text.UTF8Encoding($false)))

$minCaptures = @{ highlights = 100; outline = 5; brackets = 10; indents = 5; overrides = 5; textobjects = 5; runnables = 3; redactions = 1 }
$failed = 0
foreach ($q in Get-ChildItem $QueryDir -Filter *.scm) {
    $out = (tree-sitter query -p $GrammarDir $q.FullName --paths $list 2>&1 | Out-String)
    $count = ([regex]::Matches($out, 'capture: ')).Count
    $min = $minCaptures[$q.BaseName]
    if ($out -match 'Query compilation failed|Query error') { Write-Host "FAIL $($q.Name): $($out.Trim())"; $failed++ }
    elseif ($null -ne $min -and $count -lt $min) { Write-Host "FAIL $($q.Name): only $count captures (min $min)"; $failed++ }
    else { Write-Host ("ok   {0,-18} {1,5} captures" -f $q.Name, $count) }
}
exit $failed