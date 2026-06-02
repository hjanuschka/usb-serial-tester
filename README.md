# USB Serial Tester

TinyUSB CDC firmware for validating Chromium/Web Serial device naming on Windows.

This repo was created for testing a Chromium fix where Chrome should display the
real USB product/interface strings instead of Windows' generic serial-port
friendly name (`USB Serial Device`).

## Tested board

- Adafruit Feather nRF52840 Sense
- Arduino core: `adafruit:nrf52`
- FQBN: `adafruit:nrf52:feather52840sense`

## Flash

From PowerShell:

```powershell
.\flash-dino.ps1 -Port COM4
```

The script temporarily patches the Adafruit nRF52 board package to build with:

- USB manufacturer: `Dino Labs`
- USB product: `dino USB`
- CDC interface string: `USB Serial Device`

Then it compiles/uploads the sketch and restores the board package files.

Why this is needed: the Adafruit nRF52 core starts TinyUSB before `setup()`, so
changing descriptors in the sketch is too late for first enumeration. Forcing
the CDC interface string to `USB Serial Device` makes unpatched Chrome/Windows
exercise the generic serial-port naming path while the parent USB product string
stays `dino USB`.

## Windows verification

```powershell
Get-PnpDevice -Class Ports | Format-Table -AutoSize

Get-PnpDevice | Where-Object InstanceId -like 'USB\VID_239A&PID_8087*' |
  ForEach-Object {
    $_.InstanceId
    Get-PnpDeviceProperty -InstanceId $_.InstanceId |
      Where-Object KeyName -match 'BusReported|DeviceDesc|FriendlyName|Manufacturer'
  }
```

Expected signal:

- Windows serial port friendly name: `USB Serial Device (COMx)`
- USB composite device product string: `dino USB`
- CDC interface string: `USB Serial Device`
- Unpatched Chrome should show generic `USB Serial Device (COMx)`
- Chrome with the fix should show `dino USB - USB Serial Device (COMx)`, not only `USB Serial Device`.
