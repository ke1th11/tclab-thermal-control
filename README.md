# Thermal System Modelling and Control — TCLab (MATLAB · Simulink)

Mathematical modelling, simulation and real-time **On/Off** and **PID** control of a small
thermal system, the [Temperature Control Lab (TCLab)](https://apmonitor.com/pdc/index.php/Main/ArduinoTemperatureControl):
an Arduino-based kit with a power-transistor heater and an analog temperature sensor (TMP36).

The project goes from first-principles modelling to experiments on real hardware:
the model is derived from an energy balance, identified from a measured step response,
used to tune a PID controller (Ziegler–Nichols), and then validated against the physical plant.

> 📄 The full report is written in **Portuguese** ([`docs/Relatorio_TCLab_PT.pdf`](docs/Relatorio_TCLab_PT.pdf)).
> This README summarises it in English. Plot labels in the figures below are in Portuguese.

---

## What was done

| # | Topic | Highlights |
|---|-------|-----------|
| 1 | **Physical model** | First-order ODE from an energy balance (heat in = convection loss + heat stored), Laplace-domain solution, theoretical time constant |
| 2 | **Open-loop experiments** | Step response at 80 % heater power on the real plant; time constant estimated at 63.2 % and 98.2 % of the final value |
| 3 | **Steady-state error** | Closed-loop analysis of a proportional controller and why a large `Kp` is not practical (saturation, noise amplification) |
| 4 | **On/Off control** | Relay with ±2 °C hysteresis around 50 °C: ideal simulation vs. real hardware |
| 5 | **PID tuning** | FOPDT identification by the tangent method, Ziegler–Nichols (1st method) for P, PI and PID, interactive tuning dashboard |
| 6 | **PID on hardware** | Real-time validation in Simulink against the simulated response |
| 7 | **Simulation scenarios** | Successive steps, step + ramp, conditional (state-machine) reference, disturbance rejection |
| 8 | **Extra test** | Disturbance rejection on the real plant by forced convection (air flow over the heater) |

## Model and identified parameters

Energy balance on the heater assembly:

```
M·Cp · dT/dt = α·Q − U·A·(T − Ta)
```

| Parameter | Value | Description |
|---|---|---|
| `M` | 0.004 kg | Mass |
| `A` | 0.0012 m² | Convection area |
| `Cp` | 500 J/(kg·K) | Specific heat capacity |
| `U` | 10 W/(m²·K) | Natural-convection coefficient |
| `α` | 0.01 W/% | Heater power per % of command |
| `Ta` | 23 °C | Ambient temperature |

Because the real plant shows a transport delay and higher-order effects, the plant used for controller
design is a **first-order-plus-dead-time (FOPDT)** model identified from the measured step response:

```
G(s) = K · e^(−L·s) / (T·s + 1)      K = 0.797 °C/%   L = 28.2 s   T = 163.1 s
```

Controller used on the hardware (Ziegler–Nichols, 1st method): **Kp = 6.94, Ti = 56.4 s, Td = 14.1 s**.

## Results

| Controller | Where | Main outcome |
|---|---|---|
| On/Off (±2 °C) | Real hardware | Permanent limit cycle, roughly 47–55 °C around the 50 °C set-point; switching cycles longer than 100 s caused by thermal inertia and dead time |
| P only | Simulation | Settles at ≈ 45.3 °C → steady-state offset ≈ 4.7 °C |
| PI | Simulation | Zero offset, but overshoot up to ≈ 61 °C |
| PID (Z-N) | Simulation | Fastest response; derivative action damps the oscillation |
| PID (Z-N) | Real hardware | Rise time close to the simulation; lower overshoot (actuator saturates at 100 %); small limit cycle and noisy control signal caused by the derivative term |

<p align="center">
  <img src="images/results/02_onoff_ideal_vs_real.png" width="48%" alt="On/Off control: ideal simulation vs real hardware">
  <img src="images/results/04_pid_real_vs_simulation.png" width="48%" alt="PID: real hardware vs simulation">
</p>
<p align="center"><em>Left: On/Off control, ideal model vs. real hardware. Right: PID, simulation vs. real hardware.</em></p>

### Simulated PID scenarios (FOPDT model)

<p align="center">
  <img src="images/results/05_pid_successive_steps.png" width="32%" alt="Successive set-point steps">
  <img src="images/results/06_pid_step_then_ramp.png" width="32%" alt="Step followed by a ramp">
  <img src="images/results/08_pid_disturbance_rejection.png" width="32%" alt="Disturbance rejection with the second heater">
</p>
<p align="center"><em>Successive steps (23→40→75 °C) · step followed by a 0.15 °C/s ramp · disturbance by the second heater (100 % from 200 s to 500 s).</em></p>

### Extra test on the real plant

Forced convection (air flow over the heater) while holding 50 °C: the temperature drops to ≈ 42 °C, the
controller saturates at 100 % power, and the plant recovers to the set-point without critical overshoot.

<p align="center">
  <img src="images/results/09_pid_forced_convection_real.png" width="55%" alt="Disturbance rejection on the real plant by forced convection">
</p>

More figures are in [`images/results/`](images/results) and the Simulink diagrams in
[`images/block_diagrams/`](images/block_diagrams).

## Repository structure

```
tclab-thermal-control/
├── README.md
├── setup.m                      # adds folders to the path and loads the parameters
├── docs/
│   ├── Relatorio_TCLab_PT.pdf   # full report (Portuguese)
│   └── Relatorio_TCLab_PT.mlx   # MATLAB Live Script source of the report
├── models/                      # Simulink models
│   ├── 01_open_loop/            # DiagramaDeBlocos.slx (theory), Step_Test.slx (real step test)
│   ├── 02_onoff/                # On_Off_Ideal.slx (simulation), On_Off_Control.slx (hardware)
│   └── 03_pid/                  # arduino_pid.slx (hardware), arduino_pid_10a–10d.slx (scenarios)
├── scripts/
│   ├── Simulador_PID_TCLab.m    # interactive PID tuning dashboard (sliders for Kp, Ti, Td)
│   └── test_Temp_Ambiente.m     # reads the ambient temperature from the sensor
├── data/
│   ├── experimental/            # logged data from the real TCLab
│   └── simulation/              # logged data from the simulation scenarios
├── images/
│   ├── block_diagrams/
│   └── results/
├── third_party/                 # not written by the authors — see THIRD_PARTY_NOTICES.md
├── THIRD_PARTY_NOTICES.md
└── LICENSE
```

### Models ↔ report sections

| Model | Report section |
|---|---|
| `01_open_loop/DiagramaDeBlocos.slx` | 4–5: theoretical step response |
| `01_open_loop/Step_Test.slx` | 5.2: step on the real plant |
| `02_onoff/On_Off_Ideal.slx` / `On_Off_Control.slx` | 8.1 / 8.2: On/Off, simulation / hardware |
| `03_pid/arduino_pid.slx` | 9.4 and 11: PID on hardware |
| `03_pid/arduino_pid_10a.slx` … `10d.slx` | 10.1–10.4: successive steps, ramp, conditional logic, disturbance |

### Data files

| File | Content |
|---|---|
| `data/experimental/grafico.mat` | Real step response (80 % power) |
| `data/experimental/dados_onoff_real.mat` | Real On/Off run |
| `data/experimental/Ensaio_Real_PID.mat` | Real PID run |
| `data/experimental/dados_perturbacao_heaters.mat` | Real PID run with forced-convection disturbance |
| `data/simulation/Dados_OnOff_Ideal.mat` | Simulated On/Off |
| `data/simulation/Dados_Alinea_A…D.mat` | Simulated PID scenarios (a–d) |

## Requirements

- **MATLAB** and **Simulink** (models saved with R2026a — older releases may need *Export to previous version*)
- **Control System Toolbox** (`tf`, `pid`, `feedback`, `step` in the report scripts)
- For the **hardware** experiments only:
  - TCLab kit (Arduino-based)
  - *MATLAB Support Package for Arduino Hardware*
  - Real-Time Pacer block (included in `third_party/realtime_pacer`)

## How to run

**Simulation only (no hardware needed)**

```matlab
>> cd path/to/tclab-thermal-control
>> setup                                   % path + parameters
>> open_system('models/03_pid/arduino_pid_10a.slx')   % or 10b, 10c, 10d, On_Off_Ideal, ...
>> sim('arduino_pid_10a')
```

Each model logs its results to the workspace (`To Workspace` blocks), e.g. `alineaa`/`entrada` for scenario a).
The saved results used in the report are in `data/simulation/`.

**Interactive PID tuning**

```matlab
>> Simulador_PID_TCLab
```

Move the `Kp`, `Ti` and `Td` sliders and watch the closed-loop response of the identified plant
(discrete-time PID with 0–100 % actuator saturation).

**With the TCLab hardware**

1. Connect the TCLab and run `setup`.
2. Measure the ambient temperature with `test_Temp_Ambiente`.
3. Open and run `models/01_open_loop/Step_Test.slx`, `models/02_onoff/On_Off_Control.slx` or `models/03_pid/arduino_pid.slx`.

## Notes and possible improvements

- **Derivative action:** the controller on hardware has no derivative filter, so measurement noise produces a
  saturating control signal (0–100 %). A filtered derivative (or derivative on measurement) and reduced `Kp`/`Td` would
  remove most of it, at the cost of some rise time.
- **Ziegler–Nichols gains:** gains were computed as `Kp = 1.2·T/L`. Several references include the plant gain,
  `Kp = 1.2·T/(K·L)` (≈ 8.7 here, with `K` in °C/%). Comparing both tunings on the hardware would be a natural next step.
- **Simulated scenarios** (successive steps, ramp, conditional logic, disturbance) use the identified FOPDT model,
  not the hardware. Only the step, On/Off, PID and forced-convection tests were run on the real plant.
- **Model mismatch:** the real plant is not an ideal first-order system (heating and cooling are asymmetric and the
  time constant differs depending on how it is measured), which the report discusses in sections 6 and 8.3.

## Authors

- Ana Henriques
- Beatriz Arribada
- Bruno Sousa
- Micael Pereira

University project — *Teoria de Controlo*, *Universidade do Minho*, 2026.

## License

Original code and documentation are released under the [MIT License](LICENSE).
Files in [`third_party/`](third_party) keep their original licenses — see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
