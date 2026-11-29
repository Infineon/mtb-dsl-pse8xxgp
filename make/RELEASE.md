# PSOC™ Edge GNU make Build System Release Notes
This repo provides the build recipe make files and scripts for building and programming PSOC™ Edge applications. Builds can be run either through a command-line interface (CLI) or through a supported IDE such as Eclipse or VS Code.

### What's Included?
This release of the PSOC™ Edge GNU make build recipe includes complete support for building, programming, and debugging PSOC™ Edge application projects. It is expected that a code example contains a top level make file for itself and references a Board Support Package (BSP) that defines specific items, like the PSOC™ Edge part, for the target board. Supported functionality includes the following:

* Supported operations:
    * Build
    * Program
    * Debug
    * IDE Integration (Eclipse, VS Code, IAR, uVision)
* Supported toolchains:
    * GCC
    * IAR
    * ARM Compiler 6
    * Arm Toolchain for Embedded

### What Changed?
#### v2.3.6
* Added DWARF debug information for assembly sources in Debug builds using Arm Toolchain for Embedded.
* Updated Debug builds using Arm Toolchain for Embedded to use `-Og` instead of `-O0`.
* Added DWARF debug information for ARM assembler sources (.s and .S) in Debug configurations to enable source-level assembly debugging.
* Added TrustZone veneer defaults for `CM33_0` and validation for conflicting `VCORE_ATTRS` settings.
* Fixed soft-float configuration for ARM and IAR toolchains for the ARM Cortex-M33 core. `VFP_SELECT=softfloat` builds no longer select the FPv5-SP hardware FPU.
* Updated IAR toolchain flags to stop forcing --no_dwarf4 and use the compiler default DWARF format.
* Renamed the Advanced KitProg3 Programming task to Advanced Programming, extended it to J-Link probes, and added the matching Eclipse launch configuration.
* Fixed the VS Code Advanced Programming task terminating ModusToolbox™ Programmer when its terminal closes on macOS/Linux.
* Changed Eclipse combiner-signer launch configuration names to no longer include the combiner-signer configuration name. Single-core projects now use the application name, and multi-core projects use the project name.

#### v2.3.5
* Fixed MVE_SELECT auto-selection not taking effect for `VFP_SELECT=softfloat` on Cortex-M55.
* Added Arm Toolchain for Embedded 22.1.0 support.
* Minor bug fixes.

#### v2.3.4
* Added Advanced KitProg3 Programming task in VS Code export.
* Enhanced project export to Keil uVision IDE.
* Resolved several issues with memory utilization reporting.

#### v2.3.3
* Improved project export for the Keil uVision IDE.
* Resolved several issues with memory utilization reporting.
* Added Advanced KitProg3 Programming support to launch the ModusToolbox Programmer GUI directly from Eclipse.

#### v2.3.2
* Removed obsolete interface_version_3 support.
* Added support for the memory report tool.

#### v2.3.1
* Improved missing toolchains handling.
* Improved FreeRTOS component flag handling for IAR toolchain.

#### v2.3.0
* Initial release.

### Product/Asset Specific Instructions
Builds require that the ModusToolbox™ tools be installed on your machine. This comes with the ModusToolbox™ install. On Windows machines, it is recommended that CLI builds be executed using the Cygwin.bat located in ModusToolBox/tools\_x.y/modus-shell install directory. This guarantees a consistent shell environment for your builds.

To list the build options, run the "help" target by typing "make help" in CLI. For a verbose documentation on a specific subject type "make help CY\_HELP={variable/target}", where "variable" or "target" is one of the listed make variables or targets.

### Supported Software and Tools
This version of the PSOC™ Edge build system was validated for compatibility with the following Software and Tools:

| Software and Tools                        | Version |
| :---                                      | :----:  |
| ModusToolbox™ Software Environment        | 3.9     |
| GCC Compiler                              | 14.2.1  |
| Arm Toolchain for Embedded                | 22.1.0  |
| IAR Compiler                              | 9.70.2  |
| ARM Compiler                              | 6.22    |

### More information
* [Infineon GitHub](https://github.com/Infineon)
* [ModusToolbox™](https://www.infineon.com/cms/en/design-support/tools/sdk/modustoolbox-software)
---
Copyright (c) 2020-2026, Infineon Technologies AG, or an affiliate of Infineon Technologies AG. All rights reserved.
