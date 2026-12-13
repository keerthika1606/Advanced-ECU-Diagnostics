
classdef FaultInjector
    % FAULTINJECTOR
    % Injects realistic sensor faults into simulated ECU measurements.

    properties
        Config
    end

    methods
        function obj = FaultInjector(cfg)
            obj.Config = cfg;
            fprintf('FaultInjector initialized.\n');
        end

        function [faultyData,faultLog] = inject(obj,sensorData,faults)

            faultyData = sensorData;
            X = sensorData.channelMatrix;

            [N,C] = size(X);

            faultLog = struct( ...
                'channel',{}, ...
                'faultType',{}, ...
                'startTime',{}, ...
                'endTime',{});

            for k = 1:numel(faults)

                channel = faults(k).channel;
                faultType = lower(faults(k).type);
                startTime = faults(k).startTime;
                endTime = faults(k).endTime;

                assert(channel >= 1 && channel <= C, ...
                    'Invalid channel number.');

                assert(startTime >= sensorData.time(1) && ...
                    endTime <= sensorData.time(end) && ...
                    startTime < endTime, ...
                    'Invalid fault time interval.');

                idx = sensorData.time >= startTime & ...
                    sensorData.time <= endTime;

                switch faultType

                    case 'open_circuit'
                        X(idx,channel) = NaN;

                    case 'short_ground'
                        X(idx,channel) = 0;

                    case 'short_battery'
                        X(idx,channel) = ...
                            obj.Config.sensor.supplyVoltage;

                    case 'stuck_at'
                        X(idx,channel) = X(find(idx,1)-1,channel);

                    case 'drift'
                        drift = linspace(0,1,sum(idx))';
                        X(idx,channel) = ...
                            X(idx,channel) + drift;

                    case 'intermittent'
                        positions = find(idx);
                        X(positions(1:2:end),channel) = NaN;

                    case 'noise_burst'
                        X(idx,channel) = X(idx,channel) + ...
                            0.5*randn(sum(idx),1);

                    otherwise
                        error('Unknown fault type: %s',faultType);
                end

                faultLog(k).channel = channel;
                faultLog(k).faultType = faultType;
                faultLog(k).startTime = startTime;
                faultLog(k).endTime = endTime;

            end

            faultyData.channelMatrix = X;

            faultyData.metadata.injectedFaultCount = numel(faults);

            fprintf('\nFAULT INJECTION COMPLETE\n');
            fprintf('Faults injected: %d\n',numel(faults));
            fprintf('Channels affected: %d\n', ...
                numel(unique([faults.channel])));

        end
    end
end
