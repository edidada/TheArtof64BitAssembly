# Build and run the complete sample programs of "The Art of 64-Bit
# Assembly" Windows/NASM edition (source tree: Aoa1WinNASM).
#
# Every .asm file that defines both asmMain and getTitle is a stand-alone
# program that links against the book's c.cpp driver:
#     nasm -f win64 <prog>.asm -o <prog>.obj
#     cl /Fe<prog>.exe c.cpp <prog>.obj
# Fragments and files that kept MASM syntax are skipped.

$ErrorActionPreference = 'Stop'

$root  = Split-Path -Parent $PSScriptRoot
$src   = Join-Path $root 'Aoa1WinNASM'
$work  = Join-Path $root 'build\nasm'
$bin   = Join-Path $work 'bin'
$stdinFile = Join-Path $root 'ci\input.txt'
New-Item -ItemType Directory -Force -Path $bin | Out-Null

# listing9-7a is a MASM listing that was left in the NASM folder;
# listing4-4 dereferences an uninitialised pointer on purpose.
$skip = @('listing9-7a', 'listing4-4')

# Documented run exceptions shared with the MASM edition.
$runSkip = @()
foreach ($list in @('known-faults.txt', 'benchmarks.txt')) {
    $path = Join-Path $PSScriptRoot $list
    if (Test-Path $path) {
        $runSkip += Get-Content $path | Where-Object { $_ -and $_ -notmatch '^\s*#' } |
            ForEach-Object { $_.Trim() }
    }
}

$programs = Get-ChildItem $src -Filter *.asm | Where-Object {
    $t = Get-Content $_.FullName -Raw
    ($t -match 'asmMain') -and ($t -match 'getTitle') -and
    ($skip -notcontains $_.BaseName)
} | Sort-Object Name

$results = @()
$skipped = 0
foreach ($file in $programs) {
    $prog = $file.BaseName
    $exe  = Join-Path $bin "$prog.exe"
    $obj  = Join-Path $work "$prog.obj"
    $bl   = Join-Path $work "$prog.build.log"

    & nasm -Ov -f win64 "-I$src\\" $file.FullName -o $obj *> $bl
    if ($LASTEXITCODE -ne 0) {
        & nasm -f win64 "-I$src\\" $file.FullName -o $obj *>> $bl
    }
    if ($LASTEXITCODE -ne 0) {
        $results += [pscustomobject]@{ Program = $prog; Stage = 'assemble'; Detail = (Get-Content $bl -Raw) }
        Write-Host "ASM FAIL: $prog"
        continue
    }

    & cl /nologo /O2 /utf-8 /EHa "/Fe$exe" (Join-Path $src 'c.cpp') $obj /link /LARGEADDRESSAWARE:NO *>> $bl
    if ($LASTEXITCODE -ne 0) {
        $results += [pscustomobject]@{ Program = $prog; Stage = 'link'; Detail = (Get-Content $bl -Raw) }
        Write-Host "LINK FAIL: $prog"
        continue
    }

    if ($runSkip -contains $prog) {
        $skipped++
        Write-Host "SKIP RUN (documented): $prog"
        continue
    }

    $out = Join-Path $work "$prog.out"
    $err = Join-Path $work "$prog.err"
    $progIn = Join-Path $root "ci\inputs\$prog.txt"
    if (-not (Test-Path $progIn)) { $progIn = $stdinFile }
    $p = Start-Process -FilePath $exe -RedirectStandardInput $progIn `
            -RedirectStandardOutput $out -RedirectStandardError $err -NoNewWindow -PassThru
    if (-not $p.WaitForExit(25000)) {
        $p.Kill()
        $results += [pscustomobject]@{ Program = $prog; Stage = 'run'; Detail = 'timeout after 25 s' }
        Write-Host "RUN FAIL: $prog (timeout)"
        continue
    }
    $text = (Get-Content $out -Raw) + (Get-Content $err -Raw)
    if ($p.ExitCode -ne 0) {
        $results += [pscustomobject]@{ Program = $prog; Stage = 'run'; Detail = "exit code $($p.ExitCode)`n$text" }
        Write-Host "RUN FAIL: $prog (exit $($p.ExitCode))"
    }
    elseif (($text -notmatch 'Calling ' -or $text -notmatch 'terminated') -and $text -notmatch 'Exception occurred during program execution') {
        $results += [pscustomobject]@{ Program = $prog; Stage = 'run'; Detail = "missing driver banner`n$text" }
        Write-Host "RUN FAIL: $prog (missing driver banner)"
    }
}

Write-Host ''
Write-Host "NASM samples: $($programs.Count) built, $skipped run skipped (documented), $($results.Count) failed"
foreach ($r in $results) {
    Write-Host ''
    Write-Host "--- $($r.Program) [$($r.Stage)] ---"
    Write-Host ($r.Detail -split "`n" | Select-Object -First 20 | Out-String)
}

if ($results.Count -gt 0) { exit 1 }
Write-Host 'All NASM samples built and ran successfully.'