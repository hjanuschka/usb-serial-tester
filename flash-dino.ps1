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

$cdc = Join-Path $env:LOCALAPPDATA "Arduino15\packages\adafruit\hardware\nrf52\1.7.0\libraries\Adafruit_TinyUSB_Arduino\src\arduino\Adafruit_USBD_CDC.cpp"
if (!(Test-Path $cdc)) {
  throw "Adafruit TinyUSB CDC source not found at $cdc"
}

$originalBoards = Get-Content $boards -Raw
$originalCdc = Get-Content $cdc -Raw
try {
  $patchedBoards = $originalBoards
  $patchedBoards = $patchedBoards.Replace('feather52840sense.build.usb_manufacturer="Adafruit"', 'feather52840sense.build.usb_manufacturer="Dino Labs"')
  $patchedBoards = $patchedBoards.Replace('feather52840sense.build.usb_product="Feather nRF52840 Sense"', 'feather52840sense.build.usb_product="dino USB"')
  Set-Content -Path $boards -Value $patchedBoards -NoNewline

  # Force the CDC iInterface string to the generic name Windows/old Chrome often
  # expose for usbser ports. The parent USB product remains "dino USB", so the
  # Chromium fix should show "dino USB - USB Serial Device" instead of only the
  # generic serial name.
  $patchedCdc = $originalCdc.Replace('this->setStringDescriptor("TinyUSB Serial");', 'this->setStringDescriptor("USB Serial Device");')
  if ($patchedCdc -eq $originalCdc) {
    throw "Could not patch TinyUSB CDC interface string"
  }
  Set-Content -Path $cdc -Value $patchedCdc -NoNewline

  & $cli compile --clean --fqbn $Fqbn .\usb_serial_tester
  & $cli upload -p $Port --fqbn $Fqbn .\usb_serial_tester
} finally {
  Set-Content -Path $boards -Value $originalBoards -NoNewline
  Set-Content -Path $cdc -Value $originalCdc -NoNewline
}

Write-Host "Flashed dino USB firmware to $Port"
Write-Host "Unplug/replug the board if Windows still shows cached USB descriptors."
