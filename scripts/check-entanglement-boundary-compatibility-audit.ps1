# Run with Windows PowerShell 5.1 or PowerShell 7 from any working directory.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
Push-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
try {
    $check = 'Checks/Axiom/QuantumEntanglementBoundaryCompatibilityAxiomCheck.lean'
    $expected = @(Get-Content -LiteralPath 'Checks/Axiom/expected-axioms.txt' -Encoding UTF8)
    $pin = (Get-Content -LiteralPath 'lean-toolchain' -Raw).Trim()
    if ($pin -cne 'leanprover/lean4:v4.28.0') { throw "Unexpected toolchain pin $pin" }
    $version = (& lake env lean --version | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $version -notmatch '^Lean \(version 4\.28\.0,') {
        throw "Expected Lean 4.28.0, got $version"
    }
    Write-Host $version

    # Reject these tokens even in comments. Check standalone declarations
    # separately so that the explanatory comment in BellRepair is allowed.
    $sources = @(Get-ChildItem -Path MaleyLean, Checks -File -Filter '*.lean' -Recurse)
    $sources += @(Get-Item -LiteralPath 'MaleyLean.lean', 'Main.lean')
    $deny = '\b(sorry|sorryAx|admit|unsafe|native_decide|implemented_by|extern|ofReduceBool|ofReduceNat)\b|^\s*(?:(?:private|protected|noncomputable)\s+)*axioms?\b'
    $hits = @($sources | Select-String -Encoding UTF8 -CaseSensitive -Pattern $deny)
    if ($hits.Count) { throw ("Forbidden Lean token in " + ($hits -join '; ')) }

    & lake build MaleyLean
    if ($LASTEXITCODE -ne 0) { throw "Lake build failed with exit $LASTEXITCODE" }
    $actual = @(& lake env lean $check)
    $code = $LASTEXITCODE
    # The pretty printer may wrap a two-item dependency list. Rejoin
    # only its known continuation. Any other diagnostic is an error.
    $actual = @(($actual -join "`n" -replace ',\n +(?=Quot\.sound\])', ', ') -split "\n")
    $actual | ForEach-Object { Write-Output $_ }
    if ($code -ne 0) { throw "Lean axiom check failed with exit $code" }

    $count = 179
    if ($expected.Count -ne $count -or $actual.Count -ne $count) {
        throw "Expected $count declarations. Ledger has $($expected.Count), Lean emitted $($actual.Count) lines."
    }
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $allowed = "^'([^']+)' (does not depend on any axioms|depends on axioms: \[(propext|Quot\.sound|propext, Quot\.sound)\])$"
    for ($i = 0; $i -lt $count; $i++) {
        $line = $actual[$i]
        if ($line -cnotmatch $allowed) { throw "Unexpected dependency or output at $($i+1) -- $line" }
        if (-not $seen.Add($Matches[1])) { throw "Duplicate audit entry -- $line" }
        if ($expected[$i] -cne $line) {
            throw "Axiom mismatch at $($i+1). Expected $($expected[$i]). Got $line"
        }
    }
    Write-Host "Entanglement boundary-compatibility audit passed. $count unique reports match the ledger."
} finally {
    Pop-Location
}
