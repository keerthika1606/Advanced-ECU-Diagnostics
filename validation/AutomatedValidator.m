
classdef AutomatedValidator
    % AUTOMATEDVALIDATOR
    % Automated ECU sensor and diagnostic validation framework.

    methods (Static)

        function report = run(sensorData,faultInjector,diagnosticEngine)

            fprintf('\n====================================\n');
            fprintf(' AUTOMATED ECU VALIDATION FRAMEWORK\n');
            fprintf('====================================\n');

            testNames = {};
            testStatus = [];
            testDetails = {};

            %% TEST 1: CHANNEL COUNT

            passed = size(sensorData.channelMatrix,2)==16;

            testNames{end+1} = 'Channel Count';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'Expected 16 channels';

            %% TEST 2: SAMPLE COUNT

            passed = size(sensorData.channelMatrix,1)==3000;

            testNames{end+1} = 'Sample Count';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'Expected 3000 samples';

            %% TEST 3: HEALTHY SENSOR DATA

            passed = all(isfinite(sensorData.channelMatrix),'all');

            testNames{end+1} = 'Healthy Signal Integrity';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'No invalid sensor measurements';

            %% TEST 4: DRIFT INJECTION

            fault = struct( ...
                'channel',5, ...
                'type','drift', ...
                'startTime',5, ...
                'endTime',12);

            [driftData,~] = faultInjector.inject(sensorData,fault);

            idx = driftData.time>=5 & driftData.time<=12;

            difference = driftData.channelMatrix(idx,5) - ...
                         sensorData.channelMatrix(idx,5);

            passed = any(difference>0.1);

            testNames{end+1} = 'Sensor Drift Injection';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'Gradual deviation verified';

            %% TEST 5: SHORT TO GROUND

            fault = struct( ...
                'channel',8, ...
                'type','short_ground', ...
                'startTime',15, ...
                'endTime',20);

            [groundData,~] = faultInjector.inject(sensorData,fault);

            idx = groundData.time>=15 & groundData.time<=20;

            passed = all(groundData.channelMatrix(idx,8)==0);

            testNames{end+1} = 'Short Circuit to Ground';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'Zero voltage verified';

            %% TEST 6: STUCK-AT FAULT

            fault = struct( ...
                'channel',13, ...
                'type','stuck_at', ...
                'startTime',22, ...
                'endTime',27);

            [stuckData,~] = faultInjector.inject(sensorData,fault);

            idx = stuckData.time>=22 & stuckData.time<=27;

            passed = numel(unique( ...
                stuckData.channelMatrix(idx,13)))==1;

            testNames{end+1} = 'Stuck-at Fault';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'Constant output verified';

            %% TEST 7: SIMULTANEOUS FAULT DETECTION

            faults(1) = struct( ...
                'channel',5,'type','drift', ...
                'startTime',5,'endTime',12);

            faults(2) = struct( ...
                'channel',8,'type','short_ground', ...
                'startTime',5,'endTime',12);

            faults(3) = struct( ...
                'channel',13,'type','stuck_at', ...
                'startTime',5,'endTime',12);

            [multiData,~] = faultInjector.inject(sensorData,faults);

            diagnosticReport = diagnosticEngine.analyze( ...
                sensorData,multiData);

            passed = diagnosticReport.detectedFaultCount==3;

            testNames{end+1} = 'Simultaneous Fault Detection';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'Three simultaneous faults detected';

            %% TEST 8: DIAGNOSTIC CLASSIFICATION

            detectedTypes = {diagnosticReport.events.faultType};

            expectedTypes = { ...
                'sensor_drift', ...
                'short_to_ground', ...
                'stuck_at'};

            passed = all(cellfun( ...
                @(x) any(strcmp(detectedTypes,x)),expectedTypes));

            testNames{end+1} = 'Fault Classification';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'Expected fault types identified';

            %% TEST 9: DTC GENERATION

            passed = diagnosticReport.detectedFaultCount==3 && ...
                all(~cellfun(@isempty, ...
                {diagnosticReport.events.dtcCode}));

            testNames{end+1} = 'DTC Generation';
            testStatus(end+1) = passed;
            testDetails{end+1} = 'All detected faults have DTCs';

            %% GENERATE REPORT

            totalTests = numel(testStatus);
            passedTests = sum(testStatus);
            failedTests = totalTests-passedTests;

            report.results = table( ...
                testNames',logical(testStatus'),testDetails', ...
                'VariableNames',{'TestName','Passed','Details'});

            report.totalTests = totalTests;
            report.passedTests = passedTests;
            report.failedTests = failedTests;

            report.passPercentage = ...
                (passedTests/totalTests)*100;

            report.diagnosticReport = diagnosticReport;

            fprintf('\n===== TEST RESULTS =====\n');

            for k = 1:totalTests

                if testStatus(k)
                    status = 'PASS';
                else
                    status = 'FAIL';
                end

                fprintf('%-35s %s\n',testNames{k},status);
            end

            fprintf('\nTotal Tests: %d\n',totalTests);
            fprintf('Passed: %d\n',passedTests);
            fprintf('Failed: %d\n',failedTests);
            fprintf('Pass Percentage: %.2f%%\n', ...
                report.passPercentage);

            if failedTests==0
                fprintf('\nALL AUTOMATED TESTS PASSED!\n');
            else
                fprintf('\nSOME AUTOMATED TESTS FAILED.\n');
            end

        end
    end
end
