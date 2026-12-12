
function cfg = ecu_config()
% ADVANCED ECU DIAGNOSTICS PLATFORM
% Central configuration module

    %% PROJECT INFORMATION
    cfg.projectName = 'Advanced ECU Diagnostics Platform';
    cfg.version = '1.0.0';

    %% SIMULATION SETTINGS
    cfg.sampleTime = 0.01;
    cfg.duration = 30;
    cfg.fs = 1/cfg.sampleTime;
    cfg.totalSamples = round(cfg.duration/cfg.sampleTime);

    %% SENSOR CHANNELS
    cfg.channelCount = 16;

    cfg.channelNames = {
        'APP_SENSOR_1'
        'APP_SENSOR_2'
        'TPS_SENSOR_1'
        'TPS_SENSOR_2'
        'COOLANT_TEMP'
        'INTAKE_TEMP'
        'MANIFOLD_PRESSURE'
        'BATTERY_VOLTAGE'
        'WHEEL_SPEED_FL'
        'WHEEL_SPEED_FR'
        'WHEEL_SPEED_RL'
        'WHEEL_SPEED_RR'
        'ENGINE_RPM'
        'OIL_PRESSURE'
        'BRAKE_PRESSURE'
        'THROTTLE_CURRENT'
    };

    %% VEHICLE PARAMETERS
    cfg.vehicle.mass = 1400;
    cfg.vehicle.wheelRadius = 0.31;
    cfg.vehicle.gravity = 9.81;
    cfg.vehicle.dragCoefficient = 0.32;
    cfg.vehicle.frontalArea = 2.2;
    cfg.vehicle.airDensity = 1.225;
    cfg.vehicle.rollingResistance = 0.012;

    %% ENGINE PARAMETERS
    cfg.engine.idleRPM = 800;
    cfg.engine.maximumRPM = 6500;
    cfg.engine.maximumTorque = 220;
    cfg.engine.inertia = 0.25;
    cfg.engine.damping = 0.08;
    cfg.engine.responseTime = 0.8;

    %% THROTTLE PARAMETERS
    cfg.throttle.minimumPosition = 0;
    cfg.throttle.maximumPosition = 100;
    cfg.throttle.responseTime = 0.15;

    %% SENSOR PARAMETERS
    cfg.sensor.supplyVoltage = 5.0;
    cfg.sensor.noiseStandardDeviation = 0.005;
    cfg.sensor.appTolerance = 0.05;
    cfg.sensor.tpsTolerance = 0.05;

    %% ELECTRICAL PARAMETERS
    cfg.electrical.nominalBatteryVoltage = 12.6;
    cfg.electrical.minimumBatteryVoltage = 9.0;
    cfg.electrical.maximumBatteryVoltage = 16.0;

    %% THERMAL PARAMETERS
    cfg.thermal.ambientTemperature = 25;
    cfg.thermal.normalCoolantTemperature = 90;
    cfg.thermal.maximumCoolantTemperature = 120;

    %% DIAGNOSTIC PARAMETERS
    cfg.diagnostics.debounceTime = 0.5;
    cfg.diagnostics.healingTime = 2.0;
    cfg.diagnostics.residualThreshold = 0.10;
    cfg.diagnostics.noiseThreshold = 0.15;

    %% REPRODUCIBILITY
    cfg.randomSeed = 42;

    %% VALIDATION
    assert(cfg.channelCount == numel(cfg.channelNames), ...
        'Channel count mismatch.');

    assert(cfg.sampleTime > 0, ...
        'Sample time must be positive.');

    assert(cfg.duration > 0, ...
        'Simulation duration must be positive.');

    fprintf('\nECU CONFIGURATION INITIALIZED\n');
    fprintf('Channels: %d\n', cfg.channelCount);
    fprintf('Sampling Rate: %.0f Hz\n', cfg.fs);
    fprintf('Duration: %.1f seconds\n', cfg.duration);
    fprintf('Samples: %d\n', cfg.totalSamples);

end
