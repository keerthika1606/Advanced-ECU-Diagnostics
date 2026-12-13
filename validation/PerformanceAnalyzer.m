
classdef PerformanceAnalyzer
    % PERFORMANCEANALYZER
    % Calculates ECU diagnostic performance metrics.

    methods (Static)

        function metrics = analyze(expectedFaults,diagnosticReport)

            expectedCount = numel(expectedFaults);
            detectedEvents = diagnosticReport.events;

            detectedCount = numel(detectedEvents);

            matched = false(1,expectedCount);
            latency = [];

            fprintf('\n====================================\n');
            fprintf(' ECU DIAGNOSTIC PERFORMANCE ANALYSIS\n');
            fprintf('====================================\n');

            %% MATCH EXPECTED FAULTS WITH DETECTED EVENTS

            for i = 1:expectedCount

                expectedChannel = expectedFaults(i).channel;

                expectedType = lower(expectedFaults(i).type);

                switch expectedType
                    case 'drift'
                        expectedType = 'sensor_drift';

                    case 'short_ground'
                        expectedType = 'short_to_ground';

                    case 'short_battery'
                        expectedType = 'short_to_battery';

                    case 'intermittent'
                        expectedType = 'intermittent_disconnection';
                end

                for j = 1:detectedCount

                    if matched(i)
                        break;
                    end

                    sameChannel = ...
                        detectedEvents(j).channel == expectedChannel;

                    sameType = strcmp( ...
                        detectedEvents(j).faultType,expectedType);

                    if sameChannel && sameType

                        matched(i) = true;

                        detectionDelay = ...
                            detectedEvents(j).detectionTime - ...
                            expectedFaults(i).startTime;

                        latency(end+1) = max(0,detectionDelay);

                    end
                end
            end

            %% CONFUSION METRICS

            TP = sum(matched);

            FN = expectedCount-TP;

            FP = detectedCount-TP;

            if detectedCount > 0
                precision = TP/detectedCount;
            else
                precision = 0;
            end

            if expectedCount > 0
                recall = TP/expectedCount;
            else
                recall = 0;
            end

            if precision+recall > 0
                f1 = 2*(precision*recall)/(precision+recall);
            else
                f1 = 0;
            end

            coverage = recall*100;

            %% DETECTION LATENCY

            if isempty(latency)
                averageLatency = NaN;
                maximumLatency = NaN;
            else
                averageLatency = mean(latency);
                maximumLatency = max(latency);
            end

            %% STORE RESULTS

            metrics.truePositives = TP;
            metrics.falsePositives = FP;
            metrics.falseNegatives = FN;

            metrics.precision = precision*100;
            metrics.recall = recall*100;
            metrics.f1Score = f1*100;

            metrics.faultCoverage = coverage;

            metrics.averageDetectionLatency = averageLatency;
            metrics.maximumDetectionLatency = maximumLatency;

            metrics.expectedFaultCount = expectedCount;
            metrics.detectedFaultCount = detectedCount;

            %% DISPLAY RESULTS

            fprintf('\nTRUE POSITIVES: %d\n',TP);
            fprintf('FALSE POSITIVES: %d\n',FP);
            fprintf('FALSE NEGATIVES: %d\n',FN);

            fprintf('\nPRECISION: %.2f%%\n',metrics.precision);
            fprintf('RECALL: %.2f%%\n',metrics.recall);
            fprintf('F1 SCORE: %.2f%%\n',metrics.f1Score);
            fprintf('FAULT COVERAGE: %.2f%%\n',coverage);

            fprintf('\nAVERAGE DETECTION LATENCY: %.3f seconds\n', ...
                averageLatency);

            fprintf('MAXIMUM DETECTION LATENCY: %.3f seconds\n', ...
                maximumLatency);

            fprintf('\nPERFORMANCE ANALYSIS COMPLETED\n');

        end
    end
end
