# PostToolUse hook: format + analyze file .dart vừa sửa (đọc JSON từ stdin).
$raw = [Console]::In.ReadToEnd()
try { $f = ($raw | ConvertFrom-Json).tool_input.file_path } catch { exit 0 }
if (-not $f -or -not $f.EndsWith('.dart') -or $f -match '\.g\.dart$' -or -not (Test-Path $f)) { exit 0 }
$env:PATH = "C:\src\flutter\bin;$env:PATH"
dart format $f | Out-Null
$out = flutter analyze --no-pub $f 2>&1 | Out-String
if ($out -match '(error|warning|info) •') {
  [Console]::Error.WriteLine($out)
  exit 2
}
exit 0
