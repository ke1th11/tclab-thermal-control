# Third-party notices

The files in `third_party/` were **not written by the authors of this project**.
They are included only so that the Simulink models run out of the box, and they
remain under their original licenses and copyrights.

| Folder | Content | Origin |
|---|---|---|
| `third_party/tclab/` | `tclab.m`, `arduino_lab.m`, `arduino_lab1.m`, `arduino_lab2.m`, `On_Off_Control.m` | Based on the **Temperature Control Lab (TCLab)** MATLAB/Arduino interface by J. D. Hedengren et al. (APMonitor). https://apmonitor.com/pdc/index.php/Main/ArduinoTemperatureControl |
| `third_party/realtime_pacer/` | `msfun_realtime_pacer.m`, `msfun_realtime_elapsed.m`, `realtime_pacer_lib.mdl`, `slblocks.m` | **Real-Time Pacer for Simulink**, Copyright 2009 The MathWorks, Inc. |

> **Before publishing:** check the license terms of each upstream source and, if
> they do not allow redistribution, delete these folders and instead document
> where to download them (see "Requirements" in the README).

The TCLab hardware kit, the MATLAB Support Package for Arduino and Simulink are
products of their respective owners.
