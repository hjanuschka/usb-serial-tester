param(
  [string]$Port = "COM4",
  [string]$Fqbn = "adafruit:nrf52:feather52840sense"
)

$ErrorActionPreference = "Stop"

$cli = Join-Path $env:LOCALAPPDATA "Programs\Arduino IDE\resources\app\lib\backend\resources\arduino-cli.exe"
if (!(Test-Path $cli)) {
  throw "arduino-cli.exe not found at $cli"
}

$boards = Join-Path $env:LOCALAPPDATA "Arduino15\packages\adafruit\hardware\nrf52\1.7.0\boards.txt"
if (!(Test-Path $boards)) {
  throw "Adafruit nRF52 boards.txt not found at $boards"
}

$original = Get-Content $boards -Raw
try {
  $patched = $original
  $patched = $patched.Replace('feather52840sense.build.usb_manufacturer="Adafruit"', 'feather52840sense.build.usb_manufacturer="Dino Labs"')
  $patched = $patched.Replace('feather52840sense.build.usb_product="Feather nRF52840 Sense"', 'feather52840sense.build.usb_product="dino USB"')
  Set-Content -Path $boards -Value $patched -NoNewline

  & $cli compile --clean --fqbn $Fqbn .\usb_serial_tester
  & $cli upload -p $Port --fqbn $Fqbn .\usb_serial_tester
} finally {
  Set-Content -Path $boards -Value $original -NoNewline
}

Write-Host "Flashed dino USB firmware to $Port"
Write-Host "Unplug/replug the board if Windows still shows cached USB descriptors."
