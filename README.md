# LW001-BG PRO iOS SDK & UI Guide (Swift)

* This package only supports devices based on LW001-BG PRO.
* It is the Swift version of the Objective-C module `MKLoRaWAN-BG`, and contains **both the SDK layer and the UI layer**.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANBGSwift/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANBGSwift/Common` | Shared objects: bundle resource, connect model, cloud service injection point, notification names |
| `Sources/MKLoRaWANBGSwift/Pages` | UI layer: scan page, tab bar page, general/device/LoRa settings pages |
| `Sources/MKLoRaWANBGSwift/Assets` | Image resources (`bg_*`) |

## Design instructions

* We divide the communications between SDK and devices into two stages: Scanning stage, Connection stage.
* For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKBGSwiftCentralManager`: global manager, check system's bluetooth status, listen status changes, the most important is scan and connect to devices;

`MKBGSwiftInterface` (Read): when the device is successfully connected, the device data can be read through the interfaces in `MKBGSwiftInterface+Read.swift`;

`MKBGSwiftInterface` (Config): when the device is successfully connected, you can configure the device through the interfaces in `MKBGSwiftInterface+Config.swift`.

## Scanning Stage

In this stage, `MKBGSwiftCentralManager` will scan and analyze the advertisement data of LW001-BG PRO devices.
Each scanned device is reported as a dictionary, all the keys and the parsing rules are documented in `MKBGSwiftCentralManager+BLE.swift`.

## Connection Stage

The device broadcast information includes whether a password is required when connecting.

1. Enter the password to connect, then call the following method to connect:
   `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. You do not need to enter a password to connect, call the following method to connect:
   `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANBGSwift` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MKLoRa/MKLoRa-LW001-BG-PRO-Swift.git", branch: "main")
```

Or add it via Xcode: File -> Add Package Dependencies... and enter the repository URL.

Then import the module:

```swift
import MKLoRaWANBGSwift
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `MKSwiftBleModule` | BLE base central manager |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base view controller, base table view, cells, alert, picker, HUD |
| `MKLoRaSwiftCommonModule` | Shared LoRa pages (LoRa settings, BLE settings, device info, debugger, OTA, about) |
| `SnapKit` | Auto layout |
| `IQKeyboardManagerSwift` | Keyboard avoiding |

## Start Developing (SDK)

### Get the shared instance of the manager

```swift
let manager = MKBGSwiftCentralManager.shared
```

#### 1. Start scanning task to find devices around you

```swift
manager.delegate = self
manager.startScan()
```

```swift
extension ViewController: MKBGSwiftCentralManagerScanDelegate {

    func mk_bg_receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel keys are documented in MKBGSwiftCentralManager+BLE.swift
    }
}
```

#### 2. Connect to device

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKBGSwiftCentralManager.shared.connectPeripheral(peripheral,
                                            password: "12345678",
                                            sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // (error as NSError).userInfo["errorInfo"]
})
```

Disconnect the device:

```swift
MKBGSwiftCentralManager.shared.disconnect()
```

#### 3. Get state

```swift
let status = MKBGSwiftCentralManager.shared.centralStatus()
let connectStatus = MKBGSwiftCentralManager.shared.connectStatus
```

Notifications:

* `mk_bg_centralManagerStateChangedNotification` - the bluetooth status of the phone changes.
* `mk_bg_peripheralConnectStateChangedNotification` - the device connection status changes.
* `mk_bg_deviceDisconnectTypeNotification` - the disconnect reason, read `userInfo["type"]`.

#### 4. Read data from the device

All read interfaces are declared in `MKBGSwiftInterface+Read.swift`, every interface uses the same callback style:

```swift
MKBGSwiftInterface.bg_readDeviceModel(sucBlock: { returnData in
    if let result = returnData as? [String: Any],
       let data = result["result"] as? [String: Any] {
        print(data)
    }
}, failedBlock: { error in
    // handle error
})
```

#### 5. Configure the device

All configuration interfaces are declared in `MKBGSwiftInterface+Config.swift`:

```swift
MKBGSwiftInterface.bg_configDeviceName("LW001-BG PRO", sucBlock: {
    // success
}, failedBlock: { error in
    // failure
})
```

## Start Developing (UI)

### Entry point

`MKBGSwiftModuleRouter` replaces the Objective-C `CTMediator` target:

```swift
let scanController = MKBGSwiftModuleRouter.scanController(needCharging: false)
let aboutController = MKBGSwiftModuleRouter.aboutController()
```

Or create it directly:

```swift
let controller = MKBGSwiftScanController()
let navController = MKSwiftBaseNavigationController(rootViewController: controller)
window?.rootViewController = navController
```

### Pages implemented in this package

| Page | Controller |
| --- | --- |
| ActiveStatePage | `MKBGSwiftActiveStateController` |
| AuxiliaryPage | `MKBGSwiftAuxiliaryController` |
| BatteryConsumptionPage | `MKBGSwiftBatteryConsumptionController` |
| BlePositionPage | `MKBGSwiftBlePositionController` |
| BleSettingsPage | `MKBGSwiftBleSettingsController` |
| BroadcastSettingsPage | `MKBGSwiftBroadcastSettingsController` |
| DevicePage | `MKBGSwiftDeviceController` |
| FilterConditionPage | `MKBGSwiftFilterConditionController` |
| GPSPositionPage | `MKBGSwiftGpsPositionController` |
| GeneralPage | `MKBGSwiftGeneralController` |
| IndicatorSettingsPage | `MKBGSwiftIndicatorSettingsController` |
| LGpsFixPage | `MKBGSwiftLGpsFixController` |
| OnOffSettingsPage | `MKBGSwiftOnOffSettingsController` |
| OptionsPage | `MKBGSwiftOptionsController` |
| PositionPage | `MKBGSwiftPositionController` |
| ScanPage | `MKBGSwiftScanController` |
| SelftestPage | `MKBGSwiftSelftestController` |
| TabBarPage | `MKBGSwiftTabBarController` |
| WifiPositionPage | `MKBGSwiftWifiPositionController` |

Pages shared with other LoRa products come from `MKLoRaSwiftCommonModule` (for example `MKLoRaSwiftController`,
`MKLoRaSwiftFullSettingController`, `MKLoRaSwiftBleSettingsController`, `MKLoRaSwiftDeviceInfoController`,
`MKLoRaSwiftDebuggerController`, `MKLoRaSwiftUpdateController` and the `MKLoRaSwiftFilterBy*` pages).
Each of them accepts a `pageProtocol` object that is implemented by this package.

### Cloud service (MOKO IoT DM)

The Objective-C module depends on `MKIoTDM_iOS` for login and for creating devices on the cloud.
The Swift package does not bundle that module; instead the capability is injected:

```swift
MKBGSwiftCloudService.shared.service = MyCloudService()
```

When no implementation is injected, the LoRa settings page works in "not logged in" mode.

### Keyboard handling

`MLInputDodger` is replaced by `IQKeyboardManagerSwift`. Pages that contain text fields call
`MKLoRaSwiftKeyboardManager.registerDodgeView(view)` in `viewDidLoad`.

## Migration notes (Objective-C -> Swift)

| Objective-C | Swift |
| --- | --- |
| `MKBGCentralManager` | `MKBGSwiftCentralManager` |
| `MKBGInterface` / `MKBGInterface+MKBGConfig` | `MKBGSwiftInterface` / `MKBGSwiftInterface+Config` |
| `MKBGXxxController` / `Model` / `Cell` | `MKBGSwiftXxxController` / `Model` / `Cell` |
| `protocol` property of a controller | `pageProtocol` |
| `LOADICON(@"MKLoRaWAN-BG", ..., @"bg_xxxIcon.png")` | `MKBGSwiftResource.icon(name: "bg_xxxIcon")` |
| `CTMediator` target `Target_LoRaWANBG_Module` | `MKBGSwiftModuleRouter` |
| `MKIoTDM_iOS` | `MKBGSwiftCloudService` injection point |
| `MLInputDodger` | `IQKeyboardManagerSwift` |
| Masonry | SnapKit |

## Changelog

### 1.0.0

* First Swift release, converted from the Objective-C module `MKLoRaWAN-BG`.
* SDK layer and UI layer are both included, the behavior is aligned with the Objective-C implementation.
