# Design and Simulation of a Fuzzy Logic-Based Adaptive Battery Charging Controller Using a DC-DC Buck Converter

**Course:** EE3053E – Soft Computing | **Institution:** National Institute of Technology, Calicut  
**Guided by:** Dr. S. N. Deepa (Associate Professor, Department of Electrical Engineering)  

**Team (Batch 7):**
- Kancharla Sai Sudheeksha (`B230370EE`)
- Nandini Nilosey (`B240075EE`)
- Jyothi Samanvitha (`B240791EE`)
- Chakka Satya Surya Sashank (`B240590EE`)
- Devrshi Goyal (`B230910EE`)

---

## Project Overview
Conventional Constant Current–Constant Voltage (CC-CV) charging applies a fixed maximum current until the voltage threshold is reached, ignoring battery temperature rise and accelerating thermal aging in Lithium-ion cells. This project implements a **Mamdani Fuzzy Logic Controller (FLC)** in MATLAB to dynamically adjust the reference charging current ($I_{\text{ref}}$) of a 3S Li-ion battery fed by a 24 V DC-DC buck converter based on real-time **State of Charge (SOC)** and **cell temperature**.

---

## System Architecture & Design Specifications

### 1. DC-DC Buck Converter Parameters
| Parameter | Value | Design Basis |
| :--- | :--- | :--- |
| **Input Voltage ($V_{\text{in}}$)** | $24\text{ V}$ | DC supply source |
| **Output Voltage ($V_o$)** | $12.6\text{ V}$ | 3S Li-ion full charge voltage |
| **Nominal Duty Cycle ($D$)** | $0.525$ | $D = V_o / V_{\text{in}}$ |
| **Switching Frequency ($f_s$)** | $50\text{ kHz}$ | Selected switching frequency |
| **Inductor ($L$)** | $150\text{ }\mu\text{H}$ | Calculated $\approx 133\text{ }\mu\text{H}$ (for $30\%$ ripple, $\Delta I_L = 0.9\text{ A}$) |
| **Capacitor ($C$)** | $100\text{ }\mu\text{F}$ | Calculated $\approx 45\text{ }\mu\text{F}$ (for $\Delta V_o = 50\text{ mV}$) |

### 2. Battery & Thermal Model
- **Configuration:** 3S Li-ion pack (scaled to $0.5\text{ Ah}$ for simulation speed)
- **Open-Circuit Voltage:** $V_{\text{oc}} = 9.9 + 2.7 \cdot \text{SOC}$
- **Internal Resistance ($R_{\text{int}}$):** $0.1\text{ }\Omega$
- **Lumped Thermal Model:** Heat generation $P_{\text{loss}} = I^2 R_{\text{int}}$ with thermal capacitance $C_{\text{th}} = 60$ and thermal resistance $R_{\text{th}} = 15$
- **Voltage Safety Limit:** Charging current is capped at every step so terminal voltage never exceeds $12.6\text{ V}$

### 3. Mamdani Fuzzy Inference System (FIS)
- **Inference & Defuzzification:** Mamdani inference with centroid defuzzification (`mamfis`, `evalfis`) using trapezoidal edge and triangular interior membership functions
- **Inputs:**
  - **SOC ($0\text{–}100\%$):** `Low`, `Medium`, `High`, `Full`
  - **Temperature ($0\text{–}60^\circ\text{C}$):** `Normal`, `Warm`, `Hot`
- **Output:**
  - **Reference Current $I_{\text{ref}}$ ($0\text{–}3\text{ A}$):** `VeryLow`, `Low`, `Medium`, `High`

#### Fuzzy Rule Base (8 Rules)
| SOC \ Temperature | Normal | Warm | Hot |
| :--- | :--- | :--- | :--- |
| **Low** | High | Medium | VeryLow |
| **Medium** | High | Medium | VeryLow |
| **High** | Low | VeryLow | VeryLow |
| **Full** | VeryLow | VeryLow | VeryLow |

---

## Simulation Results & Comparison vs. CC-CV
Evaluated across three initial conditions ($dt = 1\text{ s}$, $6000$ steps) against a baseline $3\text{ A}$ CC-CV charger:

| Test Case (Start SOC, Ambient Temp) | Method | Time to 95% SOC (s) | Peak Temp ($^\circ\text{C}$) | Peak Current (A) | Key Observation |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **20% SOC, $25^\circ\text{C}$** | CC-CV | 468 | 30.1 | 3.00 | Baseline fixed current |
| **20% SOC, $25^\circ\text{C}$** | **Fuzzy (Proposed)** | **910** | **28.0** | **2.65** | **$2.1^\circ\text{C}$ lower peak temp** |
| **50% SOC, $25^\circ\text{C}$** | CC-CV | 288 | 28.3 | 3.00 | Baseline partial charge |
| **50% SOC, $25^\circ\text{C}$** | **Fuzzy (Proposed)** | **704** | **26.4** | **2.65** | **$1.9^\circ\text{C}$ lower peak temp** |
| **20% SOC, $40^\circ\text{C}$** | CC-CV | 468 | 45.1 | 3.00 | High thermal stress |
| **20% SOC, $40^\circ\text{C}$** | **Fuzzy (Proposed)** | **2271** | **41.9** | **1.77** | **$3.2^\circ\text{C}$ lower peak temp** |

### Key Takeaways
- **Thermal Stress Reduction:** Suppresses peak temperature across all test cases—most notably capping cell temperature at $41.9^\circ\text{C}$ instead of $45.1^\circ\text{C}$ under $40^\circ\text{C}$ ambient conditions.
- **Smooth Converter Tracking:** Average buck converter duty cycle stays steady around $D \approx 0.521\text{–}0.523$ without oscillation.
- **Speed vs. Battery Health Trade-off:** Intentionally tapers charging current early to reduce $I^2R$ heating and extend Li-ion cycle life.

---

## Repository Files
- `fuzzy_battery_controller.m` — MATLAB implementation of the Mamdani FIS, averaged buck converter, thermal battery model, and CC-CV comparison benchmark.

## How to Run
1. Open **MATLAB** with the **Fuzzy Logic Toolbox** installed.
2. Open `fuzzy_battery_controller.m`.
3. Run the script to simulate all three test cases and generate the comparative SOC, current, temperature, and fuzzy rule surface plots.

## Future Scope
- Hardware-in-the-loop deployment on a `dsPIC` microcontroller driving a physical synchronous buck stage.
- Automated membership function optimization using Genetic Algorithms (GA) or Particle Swarm Optimization (PSO).
- Adaptive degradation modeling using Type-2 Fuzzy Logic or ANFIS.
