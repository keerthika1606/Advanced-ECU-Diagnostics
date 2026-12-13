
classdef VehiclePlant
    % VEHICLEPLANT
    % Mathematical model of a simplified automotive powertrain.
    %
    % Models:
    % Engine, throttle, vehicle longitudinal dynamics,
    % thermal system and electrical system.
    %
    % Simulation uses discrete-time numerical integration.

    properties (SetAccess = private)
        Config
    end

    methods

        %% CONSTRUCTOR
        function obj = VehiclePlant(cfg)

            requiredFields = {'sampleTime','duration', ...
                'vehicle','engine','throttle','thermal', ...
                'electrical','sensor','channelCount'};

            for k = 1:numel(requiredFields)
                assert(isfield(cfg,requiredFields{k}), ...
                    'Missing configuration field: %s', ...
                    requiredFields{k});
            end

            obj.Config = cfg;

            fprintf('VehiclePlant initialized successfully.\n');

        end

        %% MAIN SIMULATION
        function out = simulate(obj, pedalInput, brakeInput)

            cfg = obj.Config;

            dt = cfg.sampleTime;
            N = cfg.totalSamples;

            %% INPUT VALIDATION

            pedalInput = pedalInput(:);
            brakeInput = brakeInput(:);

            if isscalar(pedalInput)
                pedalInput = repmat(pedalInput,N,1);
            end

            if isscalar(brakeInput)
                brakeInput = repmat(brakeInput,N,1);
            end

            assert(numel(pedalInput) == N, ...
                'Accelerator input must contain N samples.');

            assert(numel(brakeInput) == N, ...
                'Brake input must contain N samples.');

            assert(all(isfinite(pedalInput)) && ...
                all(isfinite(brakeInput)), ...
                'Inputs must contain finite values.');

            assert(all(pedalInput >= 0 & pedalInput <= 1), ...
                'Accelerator input must be between 0 and 1.');

            assert(all(brakeInput >= 0 & brakeInput <= 1), ...
                'Brake input must be between 0 and 1.');

            %% TIME VECTOR

            time = (0:N-1)'*dt;

            %% PREALLOCATE STATES

            throttle = zeros(N,1);
            engineRPM = zeros(N,1);
            engineTorque = zeros(N,1);

            vehicleSpeed = zeros(N,1);
            acceleration = zeros(N,1);

            coolantTemp = zeros(N,1);
            batteryVoltage = zeros(N,1);

            manifoldPressure = zeros(N,1);
            intakeTemp = zeros(N,1);

            oilPressure = zeros(N,1);
            brakePressure = zeros(N,1);

            throttleCurrent = zeros(N,1);

            %% INITIAL CONDITIONS

            throttle(1) = 0;

            engineRPM(1) = cfg.engine.idleRPM;

            vehicleSpeed(1) = 0;

            coolantTemp(1) = ...
                cfg.thermal.normalCoolantTemperature;

            batteryVoltage(1) = ...
                cfg.electrical.nominalBatteryVoltage + 1.6;

            %% VEHICLE PARAMETERS

            mass = cfg.vehicle.mass;
            radius = cfg.vehicle.wheelRadius;

            rho = cfg.vehicle.airDensity;
            Cd = cfg.vehicle.dragCoefficient;
            area = cfg.vehicle.frontalArea;

            Crr = cfg.vehicle.rollingResistance;
            gravity = cfg.vehicle.gravity;

            %% POWERTRAIN PARAMETERS

            maxTorque = cfg.engine.maximumTorque;

            idleRPM = cfg.engine.idleRPM;
            maxRPM = cfg.engine.maximumRPM;

            gearRatio = 3.5;
            finalDriveRatio = 3.2;
            drivetrainEfficiency = 0.90;

            maxBrakeForce = 8000;

            %% ACTUATOR TIME CONSTANTS

            tauThrottle = cfg.throttle.responseTime;
            tauEngine = cfg.engine.responseTime;

            alphaThrottle = dt/(tauThrottle + dt);
            alphaEngine = dt/(tauEngine + dt);

            %% NUMERICAL INTEGRATION

            for k = 1:N-1

                %% 1. THROTTLE ACTUATOR DYNAMICS

                throttleTarget = pedalInput(k)*100;

                throttle(k+1) = throttle(k) + ...
                    alphaThrottle*(throttleTarget-throttle(k));

                throttleFraction = throttle(k)/100;

                %% 2. ENGINE ROTATIONAL DYNAMICS

                targetRPM = idleRPM + ...
                    (maxRPM-idleRPM)*throttleFraction;

                engineRPM(k+1) = engineRPM(k) + ...
                    alphaEngine*(targetRPM-engineRPM(k));

                % Engine torque curve approximation

                torqueShape = 1 - ...
                    0.35*((engineRPM(k)-3500)/3500)^2;

                torqueShape = max(0.60,min(1,torqueShape));

                engineTorque(k) = ...
                    maxTorque*throttleFraction*torqueShape;

                %% 3. DRIVETRAIN FORCE

                driveTorque = engineTorque(k)* ...
                    gearRatio*finalDriveRatio* ...
                    drivetrainEfficiency;

                driveForce = driveTorque/radius;

                %% 4. AERODYNAMIC DRAG

                v = vehicleSpeed(k);

                aerodynamicDrag = ...
                    0.5*rho*Cd*area*v^2;

                %% 5. ROLLING RESISTANCE

                if v > 0.01
                    rollingForce = Crr*mass*gravity;
                else
                    rollingForce = 0;
                end

                %% 6. BRAKING FORCE

                brakingForce = maxBrakeForce*brakeInput(k);

                %% 7. LONGITUDINAL VEHICLE DYNAMICS

                netForce = driveForce - ...
                    aerodynamicDrag - ...
                    rollingForce - brakingForce;

                acceleration(k) = netForce/mass;

                nextSpeed = v + acceleration(k)*dt;

                % Prevent reverse motion in this simplified model

                if nextSpeed <= 0
                    nextSpeed = 0;
                end

                vehicleSpeed(k+1) = nextSpeed;

                %% 8. COOLANT THERMAL DYNAMICS

                loadFraction = throttleFraction;

                targetCoolant = ...
                    cfg.thermal.normalCoolantTemperature + ...
                    20*loadFraction;

                thermalTimeConstant = 80;

                coolantTemp(k+1) = coolantTemp(k) + ...
                    dt/thermalTimeConstant * ...
                    (targetCoolant-coolantTemp(k));

                %% 9. BATTERY VOLTAGE MODEL

                batteryVoltage(k+1) = ...
                    cfg.electrical.nominalBatteryVoltage + ...
                    1.6 - 0.3*loadFraction;

                %% 10. MANIFOLD PRESSURE

                manifoldPressure(k) = ...
                    30 + 70*loadFraction;

                %% 11. INTAKE AIR TEMPERATURE

                intakeTemp(k) = ...
                    cfg.thermal.ambientTemperature + ...
                    0.15*(manifoldPressure(k)-30);

                %% 12. OIL PRESSURE

                oilPressure(k) = ...
                    0.8 + 0.00025* ...
                    max(0,engineRPM(k)-idleRPM);

                %% 13. BRAKE PRESSURE

                brakePressure(k) = 100*brakeInput(k);

                %% 14. THROTTLE ACTUATOR CURRENT

                throttleCurrent(k) = ...
                    0.4 + 1.8*throttleFraction;

            end

            %% COMPLETE FINAL SAMPLE

            engineTorque(N) = engineTorque(max(1,N-1));

            manifoldPressure(N) = manifoldPressure(max(1,N-1));

            intakeTemp(N) = intakeTemp(max(1,N-1));

            oilPressure(N) = oilPressure(max(1,N-1));

            brakePressure(N) = 100*brakeInput(N);

            throttleCurrent(N) = ...
                0.4 + 1.8*throttle(N)/100;

            acceleration(N) = acceleration(max(1,N-1));

            %% WHEEL SPEED CALCULATION

            wheelSpeedKph = ...
                vehicleSpeed*3.6;

            wheelSpeedFL = wheelSpeedKph;
            wheelSpeedFR = wheelSpeedKph;
            wheelSpeedRL = wheelSpeedKph;
            wheelSpeedRR = wheelSpeedKph;

            %% REDUNDANT ACCELERATOR SENSOR OUTPUTS

            APP1 = 0.5 + 4.0*pedalInput;
            APP2 = 4.5 - 4.0*pedalInput;

            %% REDUNDANT THROTTLE SENSOR OUTPUTS

            throttleFraction = throttle/100;

            TPS1 = 0.5 + 4.0*throttleFraction;
            TPS2 = 4.5 - 4.0*throttleFraction;

            %% OUTPUT STRUCTURE

            out.time = time;

            out.acceleratorInput = pedalInput;
            out.brakeInput = brakeInput;

            out.throttlePosition = throttle;

            out.engineRPM = engineRPM;
            out.engineTorque = engineTorque;

            out.vehicleSpeedKph = wheelSpeedKph;
            out.acceleration = acceleration;

            out.coolantTemperature = coolantTemp;
            out.batteryVoltage = batteryVoltage;

            out.manifoldPressure = manifoldPressure;
            out.intakeTemperature = intakeTemp;

            out.wheelSpeedFL = wheelSpeedFL;
            out.wheelSpeedFR = wheelSpeedFR;
            out.wheelSpeedRL = wheelSpeedRL;
            out.wheelSpeedRR = wheelSpeedRR;

            out.oilPressure = oilPressure;
            out.brakePressure = brakePressure;
            out.throttleCurrent = throttleCurrent;

            %% 16-CHANNEL SENSOR MATRIX

            out.channelMatrix = [
                APP1, APP2, TPS1, TPS2, ...
                coolantTemp, intakeTemp, ...
                manifoldPressure, batteryVoltage, ...
                wheelSpeedFL, wheelSpeedFR, ...
                wheelSpeedRL, wheelSpeedRR, ...
                engineRPM, oilPressure, ...
                brakePressure, throttleCurrent
            ];

            out.channelNames = cfg.channelNames;

            %% SIMULATION METADATA

            out.metadata.sampleTime = dt;
            out.metadata.sampleCount = N;
            out.metadata.channelCount = ...
                size(out.channelMatrix,2);

            fprintf('\nVEHICLE PLANT SIMULATION COMPLETE\n');
            fprintf('Duration: %.2f seconds\n',time(end));
            fprintf('Channels: %d\n', ...
                out.metadata.channelCount);
            fprintf('Maximum RPM: %.2f\n',max(engineRPM));
            fprintf('Maximum speed: %.2f km/h\n', ...
                max(wheelSpeedKph));

        end
    end
end