# Simulation of AC Voltage Controller using MATLAB Simulink

Single-phase AC voltage controller with antiparallel thyristors (SCR T1/T2)
and firing-angle (phase) control, based on the GMRIT augmented experiment
report *Simulation of AC Voltage Controller using MATLAB.pdf*
(B. Ashish 20341A0207 et al., guided by Dr Ch. Hemanth Kumar &
Dr P. Praveen Kumar).

## Description
An AC voltage controller converts fixed AC to variable AC without changing
frequency. T1 is fired at angle α in the positive half-cycle and T2 at
π+α in the negative half-cycle; load voltage appears only from α to π
(and π+α to 2π) for a resistive load, so varying α varies the RMS output.
Applications: heating furnaces, pumps, induction motor soft-start, lighting,
blowers. Phase control chops the sine wave, introducing harmonics/THD.

## Equations (R load)
- vs = Vm·sin(ωt), Vm = 230√2 V, f = 50 Hz
- vo = vs for α ≤ ωt ≤ π and π+α ≤ ωt ≤ 2π, else 0
- **Vrms = Vs·√(1 − α/π + sin(2α)/(2π))**, io = vo/R, R = 23 Ω

| α | 0° | 30° | 60° | 90° | 120° | 150° | 180° |
|---|---|---|---|---|---|---|---|
| Vrms | 230 | 226.7 | 206.3 | 162.6 | 101.7 | 39.1 | 0 V |

For RL load current continues past π (extinction angle > π): continuous
conduction when α < load angle φ=atan(ωL/R), discontinuous when α > φ —
see `results/RL_continuous.png` and `results/RL_discontinuous.png`,
matching the report's R / RL-continuous / RL-discontinuous waveforms.

## How to run
MATLAB / Simulink (base Simulink only):
```matlab
build_ac_voltage_controller   % builds + runs ACVoltageController.slx
```
Change `alpha_deg` at the top of the script (0–180) and rerun.
Scope shows vs, gate pulses (×100), vo, io (×20); displays show α and Vrms.

Python verification (same equations):
```bash
python3 ac_sim.py
```

## Files
- `build_ac_voltage_controller.m` — builds `ACVoltageController.slx`
- `ac_sim.py` — Python verification + plots
- `results/` — waveforms (R load), RMS vs α, RL continuous/discontinuous, CSV table
- Report PDF/DOCX are kept alongside in the repo folder.
