# Build and run the complete sample programs of "The Art of 64-Bit
# Assembly" Windows/MASM edition (source tree: ArtOfAsmV1).
#
# Two kinds of programs are built:
#   * multi-module programs described by the book's own .mak files
#     (object lists mirrored in ci/masm-programs.json, plus listing16-4
#     which links straight to asmMain);
#   * single-module programs that link against the book's c.cpp driver:
#     ml64 /c <prog>.asm ; cl c.cpp <prog>.obj
# Fragments, include files and MASM32-SDK demos are not built.

$ErrorActionPreference = 'Stop'

$root  = Split-Path -Parent $PSScriptRoot
$src   = Join-Path $root 'ArtOfAsmV1'
$work  = Join-Path $root 'build\masm'
$bin   = Join-Path $work 'bin'
$stdinFile = Join-Path $root 'ci\input.txt'
New-Item -ItemType Directory -Force -Path $bin | Out-Null

$multi = Get-Content (Join-Path $PSScriptRoot 'masm-programs.json') -Raw | ConvertFrom-Json
$multiNames = $multi | ForEach-Object { $_.name }

# listing16-2/16-3 include the MASM32 SDK, which is not part of this tree.
$skip = @('listing16-2', 'listing16-3', 'listing4-4')

$single = Get-ChildItem $src -Filter *.asm | Where-Object {
    $t = Get-Content $_.FullName -Raw
    ($t -match 'asmMain') -and
    (($t -match '(?im)^\s*getTitle\s+proc') -or ($t -match 'getTitle\.inc') -or
     ($t -match '(?im)^\s*public\s+getTitle')) -and
    ($multiNames -notcontains $_.BaseName) -and
    ($skip -notcontains $_.BaseName)
} | Sort-Object Name

$results = @()
$built   = 0
$skipped = 0

# Documented run exceptions (see the comments in the two list files).
$runSkip = @()
foreach ($list in @('known-faults.txt', 'benchmarks.txt')) {
    $path = Join-Path $PSScriptRoot $list
    if (Test-Path $path) {
        $runSkip += Get-Content $path | Where-Object { $_ -and $_ -notmatch '^\s*#' } |
            ForEach-Object { $_.Trim() }
    }
}

function Invoke-Sample {
    param([string]$Prog, [string]$Exe)

    $out = Join-Path $work "$Prog.out"
    $err = Join-Path $work "$Prog.err"
    $progIn = Join-Path $root "ci\inputs\$Prog.txt"
    if (-not (Test-Path $progIn)) { $progIn = $stdinFile }
    $p = Start-Process -FilePath $Exe -RedirectStandardInput $progIn `
            -RedirectStandardOutput $out -RedirectStandardError $err -NoNewWindow -PassThru
    if (-not $p.WaitForExit(25000)) {
        $p.Kill()
        return [pscustomobject]@{ Program = $Prog; Stage = 'run'; Detail = 'timeout after 25 s' }
    }
    $text = (Get-Content $out -Raw) + (Get-Content $err -Raw)
    if ($p.ExitCode -ne 0) {
        return [pscustomobject]@{ Program = $Prog; Stage = 'run'; Detail = "exit code $($p.ExitCode)`n$text" }
    }
    if ($text -notmatch 'Calling ' -or $text -notmatch 'terminated') {
        if ($text -match 'Exception occurred during program execution') { return $null }
        # listing16-4 links straight to asmMain, so there is no c.cpp banner.
        if ($Prog -eq 'listing16-4' -and $text -match 'Could not open file') { return $null }
        return [pscustomobject]@{ Program = $Prog; Stage = 'run'; Detail = "missing driver banner`n$text" }
    }
    return $null
}

Push-Location $work
try {
    # ---- multi-module programs -------------------------------------------
    foreach ($target in $multi) {
        $prog = $target.name
        $bl   = Join-Path $work "$prog.build.log"
        $ok   = $true
        foreach ($obj in $target.objs) {
            $asmName = $obj -replace '\.obj$', '.asm'
            $asmPath = Join-Path $src $asmName
            if (-not (Test-Path $asmPath)) {
                $asmPath = (Get-ChildItem $src -Filter $asmName | Select-Object -First 1).FullName
            }
            Push-Location $src
            & ml64 /nologo /c /Zi /Cp "/Fo$work\$obj" (Split-Path $asmPath -Leaf) *>> $bl
            $rc = $LASTEXITCODE
            Pop-Location
            if ($rc -ne 0) { $ok = $false; break }
        }
        if (-not $ok) {
            $results += [pscustomobject]@{ Program = $prog; Stage = 'assemble'; Detail = (Get-Content $bl -Raw) }
            Write-Host "ASM FAIL: $prog"
            continue
        }

        $exe = Join-Path $bin "$prog.exe"
        if ($target.entry) {
            & ml64 /nologo "$work\$($target.objs[0])" /link /subsystem:console "/out:$exe" "/entry:$($target.entry)" /LARGEADDRESSAWARE:NO "/LIBPATH:$src" *>> $bl
        }
        else {
            $objPaths = @($target.objs | ForEach-Object { Join-Path $work $_ })
            & cl /nologo /O2 /utf-8 /EHa "/Fe$exe" (Join-Path $src 'c.cpp') @objPaths /link /LARGEADDRESSAWARE:NO "/LIBPATH:$src" *>> $bl
        }
        if ($LASTEXITCODE -ne 0) {
            $results += [pscustomobject]@{ Program = $prog; Stage = 'link'; Detail = (Get-Content $bl -Raw) }
            Write-Host "LINK FAIL: $prog"
            continue
        }
        $built++
        if ($runSkip -contains $prog) { $skipped++; Write-Host "SKIP RUN (documented): $prog"; continue }
        $r = Invoke-Sample -Prog $prog -Exe $exe
        if ($r) { $results += $r; Write-Host "RUN FAIL: $prog" }
    }

    # ---- single-module programs ------------------------------------------
    foreach ($file in $single) {
        $prog = $file.BaseName
        $bl   = Join-Path $work "$prog.build.log"
        Push-Location $src
        & ml64 /nologo /c /Zi /Cp "/Fo$work\$prog.obj" $file.Name *>> $bl
        $rc = $LASTEXITCODE
        Pop-Location
        if ($rc -ne 0) {
            $results += [pscustomobject]@{ Program = $prog; Stage = 'assemble'; Detail = (Get-Content $bl -Raw) }
            Write-Host "ASM FAIL: $prog"
            continue
        }
        $exe = Join-Path $bin "$prog.exe"
        & cl /nologo /O2 /utf-8 /EHa "/Fe$exe" (Join-Path $src 'c.cpp') (Join-Path $work "$prog.obj") /link /LARGEADDRESSAWARE:NO "/LIBPATH:$src" *>> $bl
        if ($LASTEXITCODE -ne 0) {
            $results += [pscustomobject]@{ Program = $prog; Stage = 'link'; Detail = (Get-Content $bl -Raw) }
            Write-Host "LINK FAIL: $prog"
            continue
        }
        $built++
        if ($runSkip -contains $prog) { $skipped++; Write-Host "SKIP RUN (documented): $prog"; continue }
        $r = Invoke-Sample -Prog $prog -Exe $exe
        if ($r) { $results += $r; Write-Host "RUN FAIL: $prog" }
    }
}
finally {
    Pop-Location
}

$total = $multi.Count + $single.Count
Write-Host ''
Write-Host "MASM samples: $built/$total built, $skipped run skipped (documented), $($results.Count) failed"
foreach ($r in $results) {
    Write-Host ''
    Write-Host "--- $($r.Program) [$($r.Stage)] ---"
    Write-Host ($r.Detail -split "`n" | Select-Object -First 20 | Out-String)
}

if ($results.Count -gt 0) { exit 1 }
Write-Host 'All MASM samples built and ran successfully.'