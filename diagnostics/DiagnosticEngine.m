
classdef DiagnosticEngine
    % DIAGNOSTICENGINE
    % Multi-channel ECU fault detection and DTC generation.

    properties (SetAccess = private)
        Config
    end

    methods
        function obj = DiagnosticEngine(cfg)
            obj.Config = cfg;
            fprintf('DiagnosticEngine initialized.\n');
        end

        function report = analyze(obj, healthyData, testData)

            reference = healthyData.channelMatrix;
            measured = testData.channelMatrix;

            [N,C] = size(measured);

            assert(isequal(size(reference),size(measured)), ...
                'Reference and test dimensions must match.');

            assert(C == obj.Config.channelCount, ...
                'Unexpected channel count.');

            assert(numel(healthyData.time) == N && ...
                numel(testData.time) == N, ...
                'Time vector dimensions do not match.');

            dt = mean(diff(testData.time));

            windowSamples = max(5, ...
                round(obj.Config.diagnostics.debounceTime/dt));

            eventTemplate = struct( ...
                'channel',0, ...
                'channelName','', ...
                'faultType','', ...
                'dtcCode','', ...
                'status','', ...
                'detectionTime',NaN, ...
                'duration',0);

            events = repmat(eventTemplate,0,1);

            for ch = 1:C

                windowTypes = {};
                windowStarts = [];

                for first = 1:windowSamples:N

                    last = min(first+windowSamples-1,N);

                    y = measured(first:last,ch);
                    r = reference(first:last,ch);

                    faultType = obj.classifyWindow(y,r,ch);

                    if ~strcmp(faultType,'normal')
                        windowTypes{end+1} = faultType;
                        windowStarts(end+1) = first;
                    end
                end

                if isempty(windowTypes)
                    continue;
                end

                [uniqueTypes,~,typeIndex] = unique(windowTypes);

                counts = accumarray(typeIndex(:),1);

                [~,bestIndex] = max(counts);

                detectedType = uniqueTypes{bestIndex};

                selected = find(strcmp(windowTypes,detectedType));

                firstWindow = selected(1);
                firstSample = windowStarts(firstWindow);

                detectedDuration = numel(selected) * ...
                    windowSamples * dt;

                if detectedDuration >= ...
                        obj.Config.diagnostics.debounceTime
                    status = 'CONFIRMED';
                else
                    status = 'PENDING';
                end

                event = eventTemplate;

                event.channel = ch;
                event.channelName = ...
                    testData.channelNames{ch};

                event.faultType = detectedType;
                event.dtcCode = obj.codeFor(detectedType);
                event.status = status;

                event.detectionTime = ...
                    testData.time(firstSample);

                event.duration = detectedDuration;

                events(end+1,1) = event;
            end

            report.events = events;
            report.detectedFaultCount = numel(events);
            report.testedChannelCount = C;
            report.sampleCount = N;

            report.metadata.reference = ...
                'Healthy sensor dataset';

            report.metadata.algorithm = ...
                'Window-based signal residual analysis';

            report.metadata.debounceTime = ...
                obj.Config.diagnostics.debounceTime;

            fprintf('\n===== ECU DIAGNOSTIC REPORT =====\n');
            fprintf('Channels analyzed: %d\n',C);
            fprintf('Faults detected: %d\n',numel(events));

            for k = 1:numel(events)
                fprintf('\nChannel: %s\n',events(k).channelName);
                fprintf('Fault: %s\n',events(k).faultType);
                fprintf('DTC: %s\n',events(k).dtcCode);
                fprintf('Status: %s\n',events(k).status);
                fprintf('Detection time: %.2f seconds\n', ...
                    events(k).detectionTime);
            end

        end

        function faultType = classifyWindow(obj,y,r,ch)

            faultType = 'normal';

            % Missing measurement detection
            missingRatio = mean(~isfinite(y));

            if missingRatio > 0

                if missingRatio >= 0.95
                    faultType = 'open_circuit';
                else
                    faultType = 'intermittent_disconnection';
                end

                return;
            end

            valid = isfinite(y) & isfinite(r);

            y = y(valid);
            r = r(valid);

            if numel(y) < 5
                return;
            end

            residual = y-r;

            % Short circuit to ground
            if median(abs(y)) < 0.05 && median(abs(r)) > 1
                faultType = 'short_to_ground';
                return;
            end

            % Short circuit to 5 V battery supply
            if ch <= 4 && ...
                    median(y) >= obj.Config.sensor.supplyVoltage-0.05 && ...
                    median(r) < obj.Config.sensor.supplyVoltage-0.1

                faultType = 'short_to_battery';
                return;
            end

            % Stuck-at sensor
            if std(y) < 1e-9 && std(r) > 0.05
                faultType = 'stuck_at';
                return;
            end

            % Sensor drift
            if abs(mean(residual)) > 0.15 && ...
                    std(residual) < 0.15

                faultType = 'sensor_drift';
                return;
            end

            % Abnormally high measurement noise
            if std(residual) > 0.15
                faultType = 'noise_burst';
                return;
            end

        end

        function code = codeFor(~,faultType)

            switch faultType

                case 'open_circuit'
                    code = 'P0100';

                case 'short_to_ground'
                    code = 'P0101';

                case 'short_to_battery'
                    code = 'P0102';

                case 'stuck_at'
                    code = 'P0103';

                case 'sensor_drift'
                    code = 'P0104';

                case 'intermittent_disconnection'
                    code = 'P0105';

                case 'noise_burst'
                    code = 'P0106';

                otherwise
                    code = 'P0000';
            end
        end
    end
end
