
%% ADVANCED ECU DIAGNOSTICS PLATFORM
% Complete end-to-end project execution

clc;
close all;

fprintf('\n============================================\n');
fprintf(' ADVANCED ECU DIAGNOSTICS PLATFORM\n');
fprintf(' FULL SYSTEM EXECUTION\n');
fprintf('============================================\n');

%% 1. PROJECT INITIALIZATION

projectRoot = fileparts(mfilename('fullpath'));
cd(projectRoot);
addpath(genpath(projectRoot));

if ~isfolder('reports')
    mkdir('reports');
end

fprintf('\n[1/9] Project initialized.\n');

%% 2. ECU CONFIGURATION

cfg = ecu_config();

fprintf('[2/9] ECU configuration loaded.\n');
fprintf('Channels: %d\n',cfg.channelCount);
fprintf('Simulation duration: %.1f seconds\n',cfg.duration);

%% 3. VEHICLE PLANT SIMULATION

plant = VehiclePlant(cfg);

t = (0:cfg.totalSamples-1)' * cfg.sampleTime;

pedal = zeros(size(t));
pedal(t >= 2 & t < 8) = 0.20;
pedal(t >= 8 & t < 14) = 0.40;
pedal(t >= 14 & t < 18) = 0.60;

brake = zeros(size(t));
brake(t >= 22 & t < 25) = 0.30;

vehicleData = plant.simulate(pedal,brake);

fprintf('[3/9] Vehicle plant simulation completed.\n');

%% 4. SENSOR MEASUREMENT MODEL

rng(cfg.randomSeed,'twister');

sensorModel = SensorModel(cfg);
sensorData = sensorModel.process(vehicleData);

fprintf('[4/9] Sensor measurement generation completed.\n');

%% 5. FAULT INJECTION

faultInjector = FaultInjector(cfg);

faults(1) = struct('channel',5, ...
    'type','drift','startTime',5,'endTime',12);

faults(2) = struct('channel',8, ...
    'type','short_ground','startTime',5,'endTime',12);

faults(3) = struct('channel',13, ...
    'type','stuck_at','startTime',5,'endTime',12);

[faultyData,faultLog] = faultInjector.inject(sensorData,faults);

fprintf('[5/9] Three simultaneous sensor faults injected.\n');

%% 6. DIAGNOSTIC ENGINE

diagnosticEngine = DiagnosticEngine(cfg);

diagnosticReport = diagnosticEngine.analyze( ...
    sensorData,faultyData);

fprintf('[6/9] Diagnostic analysis completed.\n');
fprintf('Detected faults: %d\n', ...
    numel(diagnosticReport.events));

%% 7. DTC LIFECYCLE MANAGEMENT

dtcManager = DTCManager(cfg);

dtcRecords = dtcManager.update( ...
    diagnosticReport.events,max(faultyData.time));

fprintf('[7/9] DTC lifecycle management completed.\n');

%% 8. AUTOMATED VALIDATION AND PERFORMANCE ANALYSIS

validationReport = AutomatedValidator.run( ...
    sensorData,faultInjector,diagnosticEngine);

performanceMetrics = PerformanceAnalyzer.analyze( ...
    faults,diagnosticReport);

fprintf('\nVALIDATION RESULTS\n');
fprintf('Tests passed: %d/%d\n', ...
    validationReport.passedTests,validationReport.totalTests);

fprintf('Precision: %.2f%%\n',performanceMetrics.precision);
fprintf('Recall: %.2f%%\n',performanceMetrics.recall);
fprintf('F1 Score: %.2f%%\n',performanceMetrics.f1Score);
fprintf('Fault Coverage: %.2f%%\n',performanceMetrics.faultCoverage);

%% 9. REPORT GENERATION AND DATA EXPORT

writetable(validationReport.results, ...
    fullfile('reports','ECU_Validation_Report.csv'));

metricNames = {
    'Precision_Percent'
    'Recall_Percent'
    'F1_Score_Percent'
    'Fault_Coverage_Percent'
    'True_Positives'
    'False_Positives'
    'False_Negatives'
    'Average_Detection_Latency_Seconds'
    'Maximum_Detection_Latency_Seconds'
};

metricValues = [
    performanceMetrics.precision
    performanceMetrics.recall
    performanceMetrics.f1Score
    performanceMetrics.faultCoverage
    performanceMetrics.truePositives
    performanceMetrics.falsePositives
    performanceMetrics.falseNegatives
    performanceMetrics.averageDetectionLatency
    performanceMetrics.maximumDetectionLatency
];

performanceTable = table(metricNames,metricValues);

writetable(performanceTable, ...
    fullfile('reports','ECU_Performance_Report.csv'));

save(fullfile('reports','ECU_Project_Results.mat'), ...
    'cfg','sensorData','faultyData','faultLog', ...
    'diagnosticReport','dtcRecords', ...
    'validationReport','performanceMetrics');

fprintf('\n[8/9] Reports and simulation results exported.\n');

%% FINAL SYSTEM CHECK

assert(validationReport.failedTests == 0, ...
    'Some automated validation tests failed.');

assert(performanceMetrics.truePositives == 3, ...
    'Expected three correctly detected faults.');

assert(performanceMetrics.falseNegatives == 0, ...
    'Some injected faults were missed.');

fprintf('\nALL FINAL SYSTEM CHECKS PASSED.\n');

%% 10. LAUNCH INTERACTIVE DASHBOARD

fprintf('\n[9/9] Launching diagnostic dashboard...\n');

ECUDiagnosticsDashboard( ...
    sensorData,faultyData,diagnosticReport,performanceMetrics);

fprintf('\n============================================\n');
fprintf(' PROJECT EXECUTION COMPLETED SUCCESSFULLY\n');
fprintf('============================================\n');
