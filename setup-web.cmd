@echo off
setlocal
cd /d "%~dp0"
set "PYTHONPATH=%CD%\src"
set "UV_PROJECT_ENVIRONMENT=%CD%\web-env\.venv"
set "UV=uv"
where uv.exe >nul 2>&1
if errorlevel 1 (
  set "UV=%CD%\web-env\uv.exe"
  if not exist "web-env\uv.exe" (
    echo Downloading uv for Windows x64...
    powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; Add-Type -AssemblyName System.IO.Compression.FileSystem; $zip='web-env\uv.zip'; Invoke-WebRequest -UseBasicParsing 'https://files.pythonhosted.org/packages/bf/58/06a44d31faa6c149eb8ff52b5f8788a1a7ab49a99600d648c49c96d0f53d/uv-0.14.0-py3-none-win_amd64.whl' -OutFile $zip; if ([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([IO.File]::ReadAllBytes((Join-Path $pwd $zip)))).Replace('-','') -ne 'bf2aa77b0798ddc74520593c4a89f37deca603761eec08a792587a934f42ecb3') {throw 'uv checksum mismatch'}; $a=[IO.Compression.ZipFile]::OpenRead((Resolve-Path $zip).Path); try {$e=$a.Entries | Where-Object Name -eq 'uv.exe'; [IO.Compression.ZipFileExtensions]::ExtractToFile($e, (Join-Path $pwd 'web-env\uv.tmp'), $true)} finally {$a.Dispose()}; Move-Item -LiteralPath 'web-env\uv.tmp' -Destination 'web-env\uv.exe'" || goto failed
  )
)
echo Setting up Python 3.12 and Web dependencies...
pushd web-env || goto failed
"%UV%" sync --frozen --python 3.12
if errorlevel 1 (
  popd
  goto failed
)
popd
set "BIN=web-env\.venv\Lib\site-packages\ffmpeg\binaries\bin"
"%BIN%\ffmpeg.exe" -version >nul || goto failed
"%BIN%\ffprobe.exe" -version >nul || goto failed
web-env\.venv\Scripts\python.exe -c "import setlog_web.app, uvicorn" || goto failed
echo Setup complete. Open start-web-only.cmd to launch.
if "%~1"=="" pause
exit /b 0
:failed
echo Setup failed. Check network access and Windows x64 compatibility.
if "%~1"=="" pause
exit /b 1
