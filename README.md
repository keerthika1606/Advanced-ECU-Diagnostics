# Advanced ECU Diagnostics & Automated Hardware Validation Platform

### A MATLAB-Based Automotive ECU Simulation, Fault Detection and Validation Project

---

## 1. Introduction

Modern vehicles use Electronic Control Units (ECUs) to monitor sensors, process information and control different vehicle functions.

But what happens when a sensor starts giving incorrect readings?

For example:
- What if the coolant temperature sensor slowly starts reporting incorrect values?
- What if the battery voltage signal suddenly drops to zero?
- What if the engine RPM sensor gets stuck at one constant value?
- How can an ECU identify these problems and report them?

This project explores these questions by developing a virtual automotive ECU diagnostics platform using MATLAB.

I developed a simulated 16-channel automotive sensor system, introduced different sensor faults, implemented diagnostic logic to identify abnormal behaviour, managed Diagnostic Trouble Codes (DTCs), and evaluated the system using automated validation and performance analysis.

The entire project runs in MATLAB without requiring a physical ECU or automotive hardware.

### What the project does

1. Simulates vehicle operating conditions.
2. Generates measurements from 16 virtual sensor channels.
3. Introduces controlled faults into selected sensors.
4. Compares faulty measurements against healthy reference signals.
5. Detects and classifies abnormal sensor behaviour.
6. Manages the lifecycle of diagnostic fault records.
7. Runs automated validation tests.
8. Calculates diagnostic performance metrics.
9. Displays the results through an interactive MATLAB dashboard.

---

## 2. Project at a Glance

| Parameter | Details |
|---|---|
| Project | Advanced ECU Diagnostics Platform |
| Domain | Automotive Electronics |
| Software | MATLAB |
| ECU sensor channels | 16 |
| Simulation duration | 30 seconds |
| Sampling time | 0.01 seconds |
| Sampling frequency | 100 Hz |
| Total samples | 3000 |
| Fault categories | 7 |
| Main demonstration faults | 3 simultaneous faults |
| Dashboard | MATLAB UI |
| Report formats | CSV and MAT |
| Hardware requirement | None |

### Main technologies and concepts

- MATLAB programming
- Object-oriented programming
- Vehicle dynamics simulation
- Sensor measurement modelling
- Signal processing concepts
- Fault injection and classification
- Diagnostic Trouble Code management
- Automated validation
- Performance analysis
- Data visualization

---

## 3. System Architecture

The project is divided into individual modules. Each module performs one specific task and passes its output to the next stage.

### Overall workflow

```text
               ECU CONFIGURATION
                      |
                      v
              VEHICLE PLANT MODEL
                      |
                      v
            SENSOR MEASUREMENT MODEL
                      |
                      v
              FAULT INJECTION ENGINE
                      |
                      v
                DIAGNOSTIC ENGINE
                      |
                      v
             DTC LIFECYCLE MANAGER
                      |
                      v
              AUTOMATED VALIDATION
                      |
                      v
             PERFORMANCE ANALYZER
                      |
                      v
             INTERACTIVE DASHBOARD
                      |
                      v
                REPORT GENERATION
```

### Architecture explanation

**ECU Configuration**

Defines the simulation settings, vehicle parameters, sensor information and diagnostic thresholds.

**Vehicle Plant Model**

Simulates how the virtual vehicle behaves when accelerator and brake inputs are applied.

**Sensor Measurement Model**

Converts ideal simulated signals into measured sensor signals by introducing noise, calibration offsets and ADC quantization.

**Fault Injection Engine**

Introduces controlled faults into selected sensor channels.

**Diagnostic Engine**

Analyses the healthy and faulty signals to identify and classify abnormal behaviour.

**DTC Lifecycle Manager**

Maintains the status and history of detected diagnostic faults.

**Automated Validation Framework**

Checks whether the individual modules perform their expected functions.

**Performance Analyzer**

Evaluates the diagnostic engine using standard classification metrics.

**Interactive Dashboard**

Displays the sensor signals, residuals, diagnostic events and performance results.

---

## 4. Project Folder Structure

The project is organized into separate folders to make the code easier to maintain and understand.

```text
Advanced_ECU_Diagnostics/
|
|-- config/
|   |-- ecu_config.m
|
|-- plant_model/
|   |-- VehiclePlant.m
|
|-- sensors/
|   |-- SensorModel.m
|
|-- fault_injection/
|   |-- FaultInjector.m
|
|-- diagnostics/
|   |-- DiagnosticEngine.m
|   |-- DTCManager.m
|
|-- validation/
|   |-- AutomatedValidator.m
|   |-- PerformanceAnalyzer.m
|
|-- app/
|   |-- ECUDiagnosticsDashboard.m
|
|-- reports/
|   |-- ECU_Validation_Report.csv
|   |-- ECU_Performance_Report.csv
|   |-- ECU_Project_Results.mat
|
|-- documentation/
|   |-- images/
|
|-- run_project.m
|-- README.md
```

Each folder contains the MATLAB code responsible for a particular part of the project.

---

# 5. Module 1: ECU Configuration

**File:** `config/ecu_config.m`

### What does this module do?

Before simulating a vehicle, we need to define its operating conditions.

This module stores the basic parameters used throughout the project, including simulation time, vehicle properties, sensor names, electrical limits and diagnostic thresholds.

### Important configuration parameters

| Parameter | Value |
|---|---:|
| Sample time | 0.01 seconds |
| Simulation duration | 30 seconds |
| Sampling frequency | 100 Hz |
| Number of channels | 16 |
| Total samples | 3000 |
| Vehicle mass | 1400 kg |
| Wheel radius | 0.31 m |
| Nominal battery voltage | 12.6 V |
| Normal coolant temperature | 90 °C |
| Maximum coolant temperature | 120 °C |

### The 16 sensor channels

1. APP Sensor 1
2. APP Sensor 2
3. TPS Sensor 1
4. TPS Sensor 2
5. Coolant Temperature
6. Intake Temperature
7. Manifold Pressure
8. Battery Voltage
9. Front Left Wheel Speed
10. Front Right Wheel Speed
11. Rear Left Wheel Speed
12. Rear Right Wheel Speed
13. Engine RPM
14. Oil Pressure
15. Brake Pressure
16. Throttle Current

### MATLAB commands used

```matlab
addpath(genpath(pwd));
```

**What does it do?**

Adds the project folder and all its subfolders to MATLAB's search path.

**Why is it needed?**

Our project contains classes and functions in different folders. MATLAB needs to know where to find them.

**Expected result:** No error. MATLAB can access the project classes and functions.

```matlab
cfg = ecu_config();
```

**What does it do?**

Loads the ECU configuration into a MATLAB structure called `cfg`.

**Why is it needed?**

Instead of manually defining the same parameters in different modules, we maintain them in one configuration file.

**Expected result:** A configuration structure containing the simulation settings and vehicle parameters.

```matlab
cfg.channelCount
```

**Expected result:**

```text
ans =
    16
```

```matlab
cfg.totalSamples
```

**Expected result:**

```text
ans =
    3000
```

These commands verify that the configuration has loaded the expected number of channels and samples.

---

# 6. Module 2: Vehicle Plant Model

**File:** `plant_model/VehiclePlant.m`

### What is a vehicle plant model?

A plant model is a mathematical representation of the physical system being studied.

In this project, the vehicle plant model represents simplified automotive behaviour, including engine speed, throttle response, vehicle speed, temperature and electrical signals.

Instead of connecting actual sensors to a running vehicle, we generate these signals mathematically.

### Vehicle dynamics and Newton's Second Law

One of the important principles behind vehicle motion is Newton's Second Law.

It states that the acceleration of an object depends on the net force acting on it and its mass.

$$
F_{\text{net}}=ma
$$

Therefore:

$$
a=\frac{F_{\text{net}}}{m}
$$

For a simplified vehicle model, the longitudinal net force can be represented as:

$$
F_{\text{net}}=
F_{\text{traction}}
-F_{\text{drag}}
-F_{\text{rolling}}
-F_{\text{brake}}
$$

Here:

- Traction force moves the vehicle forward.
- Aerodynamic drag opposes vehicle motion.
- Rolling resistance represents tyre-road resistance.
- Braking force opposes vehicle motion during braking.

### Aerodynamic drag

Air resistance increases as vehicle speed increases.

$$
F_{\text{drag}}=
\frac{1}{2}\rho C_d A v^2
$$

Where:

- $\rho$ = air density
- $C_d$ = drag coefficient
- $A$ = frontal area
- $v$ = vehicle speed

### Rolling resistance

$$
F_{\text{rolling}}=C_{rr}mg
$$

Where:

- $C_{rr}$ = rolling resistance coefficient
- $m$ = vehicle mass
- $g$ = gravitational acceleration


### Vehicle acceleration and speed

Once acceleration is calculated, vehicle speed can be updated over time.

$$
v(t)=v(0)+\int_0^t a(\tau)\,d\tau
$$

In a discrete simulation, the speed update can be represented by:

$$
v_k=v_{k-1}+a_k\Delta t
$$

These equations explain the physical principles behind vehicle motion. The implemented plant is simplified, so the exact equations used in the MATLAB class should be distinguished from the broader theoretical model.

### Engine and throttle response

The model also represents the relationship between accelerator input and throttle position.

A first-order response can be represented conceptually as:

$$
\tau\frac{dx}{dt}+x=u
$$

Where:

- $u$ = input
- $x$ = system response
- $\tau$ = response time constant

This helps represent the fact that throttle and engine responses do not necessarily change instantaneously.

### MATLAB commands used

```matlab
plant = VehiclePlant(cfg);
```

**What does it do?**

Creates an instance of the vehicle plant model using the configuration parameters.

**Why is it needed?**

The model needs the vehicle properties and simulation settings before it can generate signals.

**Expected result:** A `VehiclePlant` object is created.

```matlab
t = (0:cfg.totalSamples-1)'*cfg.sampleTime;
```

**What does it do?**

Creates the simulation time vector.

**Why is it needed?**

Every generated signal needs a corresponding time value so that we can plot and analyse it.

**Expected result:** A column vector containing 3000 time samples from 0 to 29.99 seconds.

```matlab
pedal = zeros(size(t));

pedal(t >= 2 & t < 8) = 0.20;
pedal(t >= 8 & t < 14) = 0.40;
pedal(t >= 14 & t < 18) = 0.60;
```

**What does it do?**

Creates a simulated accelerator pedal input.

The accelerator is increased in stages:

| Time | Accelerator input |
|---|---:|
| 0–2 seconds | 0% |
| 2–8 seconds | 20% |
| 8–14 seconds | 40% |
| 14–18 seconds | 60% |
| Remaining time | 0% |

**Why is it needed?**

We need different driving conditions to observe how the vehicle model responds.

```matlab
brake = zeros(size(t));
brake(t >= 22 & t < 25) = 0.30;
```

**What does it do?**

Introduces a braking event between 22 and 25 seconds.

**Why is it needed?**

This allows us to observe the vehicle response during braking.

```matlab
vehicleData = plant.simulate(pedal,brake);
```

**What does it do?**

Runs the vehicle plant simulation using the accelerator and brake inputs.

**Expected result:** A structure containing the simulated vehicle signals, including the sensor-related channel matrix.



### Vehicle Plant Simulation Results

The following graphs show how the simulated vehicle responds
to different throttle and braking inputs.

![Vehicle Plant Response](documentation/images/vehicle_plant_response.png)


### How to understand the six graphs

**1. Engine RPM**

Shows how the simulated engine speed changes during acceleration.

When the accelerator input increases, the engine RPM responds accordingly. Different accelerator levels produce different operating responses.

**2. Electronic Throttle Position**

Shows the simulated throttle opening.

As accelerator input increases, the throttle position also increases. The response is gradual because the model includes throttle dynamics.

**3. Vehicle Speed**

Shows the vehicle's longitudinal speed.

The vehicle accelerates during the accelerator input intervals and slows down during the braking interval.

**4. Coolant Temperature**

Shows the simulated engine coolant temperature.

The temperature changes gradually, representing simplified thermal behaviour.

**5. Battery Voltage**

Shows the simulated battery voltage.

The voltage varies according to the simplified electrical model and provides a signal for electrical system monitoring.

**6. Manifold Pressure**

Shows the simulated intake manifold pressure.

The signal changes with throttle operation and represents the relationship between engine operating conditions and intake pressure.

### What does this graph prove?

It demonstrates that the virtual vehicle model produces changing signals in response to different driver inputs.

These signals form the healthy reference data used by the later sensor and diagnostic modules.

---

# 7. Module 3: Sensor Measurement Model

**File:** `sensors/SensorModel.m`

### Why do we need a sensor model?

The vehicle plant generates ideal mathematical signals.

Real sensors do not always produce perfectly clean measurements. Their outputs can be affected by noise, calibration errors and limited measurement resolution.

This module introduces those effects to make the simulated sensor measurements more realistic.

### Measurement effects

**1. Measurement noise**

Small random variations are added to the ideal sensor signal.

**2. Calibration offset**

The measured signal can be slightly shifted from the ideal value.

**3. ADC quantization**

An Analog-to-Digital Converter converts continuous measurements into discrete digital levels.

This model represents that effect using a specified resolution.

### MATLAB commands used

```matlab
sensorModel = SensorModel(cfg);
```

**What does it do?**

Creates an instance of the sensor measurement model.

**Expected result:** A `SensorModel` object is created.

```matlab
rng(42,'twister');
```

**What does it do?**

Sets the random number generator seed.

**Why is it needed?**

Sensor noise contains random values. Setting a fixed seed makes the generated noise reproducible between runs.

```matlab
sensorData = sensorModel.process(vehicleData);
```

**What does it do?**

Processes the ideal vehicle signals and generates measured sensor signals.

**Expected result:** A sensor data structure containing the time vector, 16-channel measurements and related sensor information.

### Sensor Measurement Graph
The following plots compare the original vehicle signals with the measured sensor outputs.
 The measured signals include simulated noise and calibration effects, illustrating how real-world sensor measurements can differ from ideal values.


![Sensor Measurement Analysis](documentation/images/sensor_analysis.png)

### Graph explanation

The graph compares ideal signals with their measured counterparts.

**Ideal signal:** The original signal generated by the vehicle plant.

**Measured signal:** The signal after measurement noise, calibration offsets and ADC quantization have been applied.

The two signals are expected to be similar, but not perfectly identical.

This difference is important because the diagnostic system must distinguish normal measurement variation from actual sensor faults.

### Expected validation

The sensor model was checked for:

- Correct number of channels.
- Correct number of samples.
- Finite measurements.
- Expected measurement noise.
- APP and TPS voltage limits.
- Calibration offset behaviour.

The expected outcome is that all these checks pass.

---

# 8. Module 4: Fault Injection Engine

**File:** `fault_injection/FaultInjector.m`

### What is fault injection?

Fault injection means deliberately introducing an error into a system to study how it behaves.

In real engineering validation, this helps determine whether a system can identify abnormal operating conditions.

In this project, faults are introduced into selected sensor channels at controlled time intervals.

### Seven supported fault types

| Fault type | What happens |
|---|---|
| Open circuit | Sensor measurement becomes unavailable. |
| Short to ground | Signal is forced to zero. |
| Short to battery | Signal is forced to a specified voltage. |
| Stuck-at | Signal remains fixed at its previous value. |
| Drift | Signal gradually deviates from its original value. |
| Intermittent | Signal becomes periodically unavailable. |
| Noise burst | Additional random noise is introduced. |

### MATLAB commands used

```matlab
faultInjector = FaultInjector(cfg);
```

**What does it do?**

Creates the fault injection engine.

```matlab
faults(1) = struct('channel',5, ...
    'type','drift','startTime',5,'endTime',12);

faults(2) = struct('channel',8, ...
    'type','short_ground','startTime',15,'endTime',20);

faults(3) = struct('channel',13, ...
    'type','stuck_at','startTime',22,'endTime',27);
```

**What does it do?**

Defines three different faults.

Each fault contains:

- The sensor channel to affect.
- The type of fault.
- The start time.
- The end time.

**Why is it needed?**

We need controlled faults so that the diagnostic engine's output can be compared against what was actually injected.

```matlab
[faultyData,faultLog] = faultInjector.inject(sensorData,faults);
```

**What does it do?**

Applies the faults to the original sensor measurements.

It produces:

- `faultyData`: The modified sensor measurements.
- `faultLog`: A record of the injected faults.

The original `sensorData` is preserved as the healthy reference.

### Additional fault testing

The remaining fault types were also tested using separate fault injection scenarios.

These included open circuit, short to battery, intermittent disconnection and noise burst.

### Simultaneous fault injection

The platform also supports multiple faults on different channels during the same interval.

Example:

```matlab
multiFaults(1) = struct('channel',5, ...
    'type','drift','startTime',5,'endTime',12);

multiFaults(2) = struct('channel',8, ...
    'type','short_ground','startTime',5,'endTime',12);

multiFaults(3) = struct('channel',13, ...
    'type','stuck_at','startTime',5,'endTime',12);

[multiFaultData,multiFaultLog] = ...
    faultInjector.inject(sensorData,multiFaults);
```

**Why is it important?**

Automotive systems can experience multiple abnormal sensor conditions. Testing simultaneous faults helps evaluate whether the diagnostic engine can identify more than one problem in a single simulation.

### Fault injection output

### Fault Injection Results

The following plots demonstrate three simulated sensor faults: drift, short circuit to ground, and stuck-at behavior. The faulty signals are compared with their original healthy measurements to show how each fault changes the sensor output.

![ECU Fault Injection Results](documentation/images/fault_injection.png)



### Expected validation result

The individual fault tests should confirm that:

- The specified channel is modified.
- The fault occurs within the selected time interval.
- The fault log records the injected fault.
- The healthy reference data remains available.

---

# 9. Module 5: Diagnostic Engine

**File:** `diagnostics/DiagnosticEngine.m`

### What does the diagnostic engine do?

The diagnostic engine is responsible for identifying abnormal sensor behaviour.

It compares the healthy reference measurements with the faulty sensor measurements and examines their differences.

One of the important concepts used is the residual.

### What is a residual?

A residual is the difference between the expected signal and the measured signal.

For this project:

$$
r(t)=y_{\text{faulty}}(t)-y_{\text{healthy}}(t)
$$

Where:

- $y_{\text{faulty}}$ = faulty sensor measurement.
- $y_{\text{healthy}}$ = healthy reference measurement.
- $r(t)$ = residual.


If the two signals are similar, the residual remains close to zero.

If the sensor output becomes abnormal, the residual may increase or show a different pattern.

### MATLAB commands used

```matlab
diagnosticEngine = DiagnosticEngine(cfg);
```

**What does it do?**

Creates the diagnostic engine using the configured thresholds and timing parameters.

```matlab
diagnosticReport = diagnosticEngine.analyze( ...
    sensorData,faultyData);
```

**What does it do?**

Analyses the healthy and faulty sensor datasets and identifies abnormal behaviour.

The diagnostic engine uses residual behaviour and signal characteristics to classify the implemented fault categories.

### Diagnostic detection concepts

**Missing data detection**

Identifies unavailable or intermittently missing sensor measurements.

**Short-to-ground detection**

Identifies a signal that remains close to zero even though its healthy reference is expected to be higher.

**Short-to-battery detection**

Checks for an abnormal supply-level signal on the supported voltage channels.

**Stuck-at detection**

Identifies a signal that remains constant even though the reference signal changes.

**Drift detection**

Identifies a persistent deviation between the faulty measurement and its healthy reference.

**Noise detection**

Identifies unusually large variations in the residual signal.

### Diagnostic output structure

The diagnostic report includes:

| Field | Meaning |
|---|---|
| Channel | Sensor channel number |
| Channel Name | Name of the affected sensor |
| Fault Type | Classified fault |
| DTC Code | Project-specific diagnostic code |
| Status | Diagnostic event status |
| Detection Time | Time at which the fault was detected |
| Duration | Estimated fault duration |

### Diagnostic results

### Diagnostic Results

The diagnostic engine compares healthy and faulty sensor measurements to identify abnormal signal behaviour. The following plots illustrate the detection of sensor drift, short circuit to ground, and stuck-at faults.



![Diagnostic Results](documentation/images/diagnostic_results.png)

### Main simultaneous fault demonstration

| Sensor | Injected fault |
|---|---|
| COOLANT_TEMP | Sensor drift |
| BATTERY_VOLTAGE | Short to ground |
| ENGINE_RPM | Stuck-at |

The expected result is that the diagnostic engine identifies all three faults.

The earlier validation run confirmed:

```text
PASS: Three faults detected
PASS: Drift identified
PASS: Short circuit identified
PASS: Stuck-at fault identified
PASS: DTC confirmation
PASS: DTC generation

ALL DIAGNOSTIC TESTS PASSED
```

These results demonstrate the diagnostic behaviour for the selected test case.

**Note:** The DTC codes used in this project are demonstration codes. They are not claimed to be official standardized OBD-II mappings.

---

# 10. Module 6: DTC Lifecycle Manager

**File:** `diagnostics/DTCManager.m`

### What is a DTC?

DTC stands for Diagnostic Trouble Code.

In automotive diagnostics, DTCs are used to identify and track detected faults.

For example, if a sensor is producing abnormal measurements, the diagnostic system can create a record describing the detected problem.

In this project, the DTC manager tracks the status of each detected fault.

### DTC lifecycle

```text
        PENDING
            |
            v
       CONFIRMED
            |
            v
         HEALING
            |
            v
         CLEARED
```

**PENDING**

A fault has been detected and is awaiting confirmation.

**CONFIRMED**

The fault has met the project's confirmation conditions.

**HEALING**

The fault is no longer being reported as active, and recovery is being evaluated.

**CLEARED**

The fault has satisfied the configured healing conditions.

### MATLAB commands used

```matlab
dtcManager = DTCManager(cfg);
```

**What does it do?**

Creates the DTC lifecycle manager.

```matlab
dtcRecords = dtcManager.update( ...
    diagnosticReport.events,max(faultyData.time));
```

**What does it do?**

Updates the DTC records using the detected diagnostic events and simulation timestamp.

**Expected result:** DTC records are created or updated for the detected faults.

### DTC lifecycle testing

```matlab
noFaultEvents = diagnosticReport.events([]);

dtcRecords = dtcManager.update(noFaultEvents,31);

dtcRecords = dtcManager.update(noFaultEvents,34);
```

**What does it do?**

Simulates the absence of new fault events at later timestamps so that the DTC manager can evaluate recovery.

The expected lifecycle for the tested records is:

- Initially CONFIRMED.
- Then HEALING.
- Finally CLEARED after the configured healing interval.

This is a simplified project implementation, not a complete standards-compliant automotive DTC system.

---

# 11. Module 7: Automated Validation Framework

**File:** `validation/AutomatedValidator.m`

### Why do we need automated validation?

Developing a module is only one part of engineering.

We also need to check whether it behaves correctly.

Instead of manually inspecting every output, the automated validation framework executes predefined checks and records their results.

### MATLAB command

```matlab
validationReport = AutomatedValidator.run( ...
    sensorData,faultInjector,diagnosticEngine);
```

**What does it do?**

Runs the automated test suite using the sensor data, fault injection engine and diagnostic engine.

### What does the framework validate?

The implemented framework includes nine checks covering:

1. Sensor channel count.
2. Sample count.
3. Healthy signal integrity.
4. Drift injection.
5. Short-to-ground injection.
6. Stuck-at injection.
7. Simultaneous fault detection.
8. Fault classification.
9. DTC generation.

### Validation result structure

The validation report includes:

- Test results.
- Total number of tests.
- Passed test count.
- Failed test count.
- Pass percentage.
- Diagnostic report generated during validation.

### Exporting the validation report

```matlab
writetable(validationReport.results, ...
    fullfile(pwd,'reports','ECU_Validation_Report.csv'));
```

**What does it do?**

Saves the validation results into a CSV file.

CSV files can be opened in Excel or other spreadsheet applications.


### Automated Validation Results

The automated validation framework executes a set of checks covering ECU channel configuration, signal integrity, fault injection, fault detection, classification, and DTC generation.

The graph below summarizes the validation test results.

![Automated Validation Results](documentation/images/validation_report.png)

### How to interpret the table

The validation table records the result of each predefined test.

- **Test name:** Identifies what is being checked.
- **Result/status:** Indicates whether the test passed or failed.
- **Passed tests:** Number of successful checks.
- **Failed tests:** Number of unsuccessful checks.
- **Pass percentage:** Overall proportion of successful checks.

The exact column names depend on the implementation of the validation results table.

A successful run should show no failed tests.

---

# 12. Module 8: Diagnostic Performance Analyzer

**File:** `validation/PerformanceAnalyzer.m`

### Why do we need performance analysis?

Detecting a fault is useful, but we also need to evaluate how effectively the diagnostic engine identifies the faults that were intentionally introduced.

The performance analyzer compares the expected injected faults with the actual diagnostic events.

### MATLAB command

```matlab
performanceMetrics = PerformanceAnalyzer.analyze( ...
    faults,diagnosticReport);
```

**What does it do?**

Matches expected injected faults with the diagnostic events and calculates performance metrics.

### Important performance terms

**True Positive (TP)**

An injected fault that was correctly detected.

**False Positive (FP)**

A diagnostic event that does not match an expected injected fault.

**False Negative (FN)**

An injected fault that was not detected.

### Performance formulas

**Precision**

Measures how many reported detections were correct.

$$
Precision=\frac{TP}{TP+FP}
$$

**Recall**

Measures how many expected faults were successfully detected.

$$
Recall=\frac{TP}{TP+FN}
$$

**F1 Score**

Combines precision and recall into one metric.

$$
F1=2\cdot\frac{Precision\cdot Recall}{Precision+Recall}
$$

**Fault Coverage**

Measures the percentage of expected injected faults that were detected.

$$
Coverage=\frac{\text{Detected Expected Faults}}
{\text{Total Expected Faults}}\times100
$$

**Detection Latency**

Measures the time between the injected fault's start time and its reported detection time.

$$
Latency=t_{\text{detection}}-t_{\text{injection}}
$$

### Exporting performance metrics

```matlab
writetable(performanceTable, ...
    fullfile(pwd,'reports','ECU_Performance_Report.csv'));
```

**What does it do?**

Exports the calculated performance metrics into a CSV file.

### Diagnostic Performance Table

![ECU Diagnostic Performance](documentation/images/performance_report.png)

### Expected results for the main three-fault demonstration

| Metric | Expected value |
|---|---:|
| True Positives | 3 |
| False Positives | 0 |
| False Negatives | 0 |
| Precision | 100% |
| Recall | 100% |
| F1 Score | 100% |
| Fault Coverage | 100% |

These are the expected results for the specific three-fault demonstration where all three injected faults are correctly detected and matched.

They are not a general accuracy guarantee for every possible fault, operating condition or sensor combination.

Detection latency is evaluated separately and depends on the diagnostic algorithm.

---

# 13. Module 9: Interactive ECU Diagnostics Dashboard

**File:** `app/ECUDiagnosticsDashboard.m`

### What is the purpose of the dashboard?

The dashboard provides a graphical way to inspect the diagnostic results.

Instead of manually plotting every signal and reading each diagnostic event separately, the user can select a sensor channel and examine its behaviour.

### Dashboard features

1. Sensor channel dropdown.
2. Healthy versus faulty signal plot.
3. Sensor residual plot.
4. Diagnostic event table.
5. DTC information.
6. Precision summary.
7. Recall summary.
8. F1 score.
9. Fault coverage.



### Interactive Dashboard Demonstration

The following animation demonstrates the interactive MATLAB dashboard, including sensor channel selection, signal visualization, and diagnostic monitoring.

![Interactive ECU Diagnostics Dashboard](documentation/images/diagnostics_dashboard.gif)


### How to interpret the dashboard

**Healthy vs Faulty Signal**

The first graph compares the original healthy measurement with the faulty sensor measurement.

If the signals overlap, the measurements are similar.

If they separate, the difference may indicate a sensor fault.

**Sensor Residual**

The second graph displays:

$$
Residual=Faulty-Healthy
$$

A residual close to zero indicates similarity between the two measurements.

A large positive or negative residual indicates deviation from the healthy reference.

**Diagnostic Event Table**

Displays the detected channel, fault classification, DTC code, status and detection time.

**Performance Summary**

Displays the calculated precision, recall, F1 score and fault coverage.

### How to test the dashboard

Select the following channels from the dropdown:

| Channel | Expected visual behaviour |
|---|---|
| COOLANT_TEMP | Increasing residual due to drift |
| BATTERY_VOLTAGE | Signal drops towards zero |
| ENGINE_RPM | Signal becomes constant |

The selected channel should update both plots.

For unaffected channels, the healthy and faulty signals should remain similar, apart from any normal measurement variation.

---

# 14. Module 10: Complete Project Integration

**File:** `run_project.m`

### Why did we create this file?

During development, each module was tested separately.

However, a complete engineering system should be executable through a single workflow.

The integration script connects all the modules and runs them in the correct sequence.

### Main MATLAB command

```matlab
run('run_project.m')
```

**What does it do?**

Executes the complete project from initialization to dashboard launch.

### What happens during execution?

| Stage | Operation |
|---|---|
| 1 | Project initialization |
| 2 | ECU configuration |
| 3 | Vehicle plant simulation |
| 4 | Sensor measurement generation |
| 5 | Fault injection |
| 6 | Diagnostic analysis |
| 7 | DTC lifecycle management |
| 8 | Automated validation and performance analysis |
| 9 | Report generation |
| 10 | Dashboard launch |

### Important integration commands

```matlab
assert(validationReport.failedTests == 0);
```

**Purpose:** Stops execution if the automated validation framework reports failed tests.

```matlab
assert(performanceMetrics.truePositives == 3);
```

**Purpose:** Checks that all three expected demonstration faults were correctly detected.

```matlab
assert(performanceMetrics.falseNegatives == 0);
```

**Purpose:** Checks that none of the three expected faults were missed.

These checks help prevent the integration script from silently reporting success when the expected demonstration results are not achieved.

### Expected execution output

The Command Window should display messages showing that each module has executed.

The final messages should include:

```text
ALL FINAL SYSTEM CHECKS PASSED.

PROJECT EXECUTION COMPLETED SUCCESSFULLY
```

The dashboard should also launch automatically.

---

# 15. Generated Reports and Saved Results

The project generates three important output files.

### 1. ECU_Validation_Report.csv

Contains the automated test results.

It can be opened in Excel for reviewing individual validation checks.

### 2. ECU_Performance_Report.csv

Contains diagnostic performance metrics, including:

- Precision
- Recall
- F1 score
- Fault coverage
- True positives
- False positives
- False negatives
- Average detection latency
- Maximum detection latency

### 3. ECU_Project_Results.mat

Stores the important simulation and analysis variables in MATLAB format.

This allows the simulation results to be loaded again without executing the entire project.

### MATLAB command for saving the results

```matlab
save(fullfile('reports','ECU_Project_Results.mat'), ...
    'cfg','sensorData','faultyData','faultLog', ...
    'diagnosticReport','dtcRecords', ...
    'validationReport','performanceMetrics');
```

**What does it do?**

Saves the configuration, sensor measurements, faulty measurements, diagnostic events, DTC records and performance results.

---

# 16. How to Run the Project

### Software requirements

- MATLAB
- Access to the project folder
- The MATLAB files included in the repository

### Execution steps

**Step 1: Open MATLAB.**

Navigate to the project directory.

**Step 2: Add project folders to the MATLAB path.**

```matlab
addpath(genpath(pwd));
```

**Step 3: Execute the complete project.**

```matlab
run('run_project.m')
```

**Step 4: Inspect the output.**

The project executes the simulation, performs fault injection and diagnostic analysis, generates reports and launches the dashboard.

**Step 5: Review the reports.**

Open the `reports` folder to inspect the CSV files and saved MAT-file.

---

# 17. Engineering Limitations

This project is a simulation-based engineering demonstration. It is important to understand what it does and what it does not do.

- The vehicle plant uses simplified vehicle and engine dynamics.
- Engine RPM and vehicle speed are not fully coupled through a detailed transmission and clutch model.
- The four wheel speeds are idealized for straight-line vehicle motion.
- The diagnostic engine uses fixed thresholds and healthy reference data.
- Fault detection results depend on the implemented test scenarios.
- The demonstration DTC codes are not official standardized OBD-II mappings.
- The DTC lifecycle is simplified and is not a complete implementation of an automotive diagnostic standard.
- No physical ECU or automotive sensors are connected.
- No actual CAN bus communication or HIL testing is performed.

These limitations define the current scope of the project and provide opportunities for further development.

---

# 18. Future Improvements

## 10. Future Improvements

Although the current platform demonstrates multi-channel ECU simulation, fault injection, automated diagnostics, and performance evaluation, several enhancements can further improve its capabilities.

- **Advanced Fault Detection:** Incorporate machine learning and anomaly detection techniques to identify complex sensor faults beyond fixed-threshold methods.
- **Real-Time Hardware Integration:** Extend the simulation to communicate with physical microcontrollers such as STM32 and Arduino for hardware-based validation.
- **Automotive Communication Protocols:** Integrate CAN and CAN FD communication to simulate realistic ECU message exchange.
- **Model-Based Testing:** Expand the validation framework with Simulink Test and fault simulation scenarios for more comprehensive system-level testing.
- **Advanced Vehicle Dynamics:** Improve the vehicle model by incorporating transmission dynamics, wheel-slip behavior, and more realistic engine-to-wheel coupling.
- **Enhanced Diagnostic Coverage:** Expand automated testing to cover all supported fault types, fault combinations, and recovery scenarios.
- **Data Logging and Reporting:** Add automated diagnostic report generation, historical fault tracking, and exportable test summaries.
---

# 19. Conclusion

The Advanced ECU Diagnostics Platform demonstrates an end-to-end simulation workflow for automotive sensor monitoring, fault detection and diagnostic validation.

The project begins with a virtual vehicle model and sensor network. Controlled faults are then introduced into the sensor signals, and the diagnostic engine identifies abnormal behaviour by analysing the differences between healthy and faulty measurements.

The detected faults are tracked through a simplified DTC lifecycle, while automated validation and performance analysis evaluate the behaviour of the diagnostic system.

Finally, the interactive MATLAB dashboard provides a visual representation of the sensor signals, residuals, diagnostic events and performance metrics.

Through this project, I gained practical experience in MATLAB programming, automotive system modelling, sensor signal processing, fault injection, diagnostic logic, automated testing and engineering data visualization.

---

## Author

**Keerthika**  
B.Tech Electronics and Communication Engineering

**Project:** Advanced ECU Diagnostics & Automated Hardware Validation Platform

**GitHub:**  
https://github.com/keerthika1606/Advanced-ECU-Diagnostics