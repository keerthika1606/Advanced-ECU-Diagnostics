
function ECUDiagnosticsDashboard(sensorData, faultyData, ...
    diagnosticReport, performanceMetrics)

% INTERACTIVE ECU DIAGNOSTICS DASHBOARD

fig = uifigure( ...
    'Name','Advanced ECU Diagnostics Platform', ...
    'Position',[100 100 1150 750], ...
    'Color',[0.94 0.96 0.98]);

mainGrid = uigridlayout(fig,[5 2]);

mainGrid.RowHeight = {55,40,'1x','1.1x',65};
mainGrid.ColumnWidth = {'1x','1x'};
mainGrid.Padding = [15 15 15 15];
mainGrid.RowSpacing = 10;
mainGrid.ColumnSpacing = 12;

%% HEADER

header = uilabel(mainGrid);

header.Text = 'ADVANCED ECU DIAGNOSTICS PLATFORM';
header.FontSize = 20;
header.FontWeight = 'bold';
header.HorizontalAlignment = 'center';

header.Layout.Row = 1;
header.Layout.Column = [1 2];

%% CHANNEL SELECTION

channelLabel = uilabel(mainGrid);
channelLabel.Text = 'Select Sensor Channel:';
channelLabel.FontWeight = 'bold';

channelLabel.Layout.Row = 2;
channelLabel.Layout.Column = 1;

channelDropdown = uidropdown(mainGrid);

channelDropdown.Items = sensorData.channelNames;
channelDropdown.Value = sensorData.channelNames{1};

channelDropdown.Layout.Row = 2;
channelDropdown.Layout.Column = 2;

%% SIGNAL AXES

healthyAxes = uiaxes(mainGrid);
healthyAxes.Layout.Row = 3;
healthyAxes.Layout.Column = 1;

title(healthyAxes,'Healthy vs Faulty Signal');
xlabel(healthyAxes,'Time (seconds)');
ylabel(healthyAxes,'Sensor Measurement');
grid(healthyAxes,'on');

residualAxes = uiaxes(mainGrid);
residualAxes.Layout.Row = 3;
residualAxes.Layout.Column = 2;

title(residualAxes,'Sensor Residual');
xlabel(residualAxes,'Time (seconds)');
ylabel(residualAxes,'Faulty - Healthy');
grid(residualAxes,'on');

%% DTC TABLE

tableData = cell(numel(diagnosticReport.events),5);

for k = 1:numel(diagnosticReport.events)

    e = diagnosticReport.events(k);

    tableData{k,1} = e.channelName;
    tableData{k,2} = e.faultType;
    tableData{k,3} = e.dtcCode;
    tableData{k,4} = e.status;
    tableData{k,5} = e.detectionTime;

end

dtcTable = uitable(mainGrid);

dtcTable.Data = tableData;

dtcTable.ColumnName = { ...
    'Channel','Fault Type','DTC','Status','Detection Time (s)'};

dtcTable.Layout.Row = 4;
dtcTable.Layout.Column = [1 2];

%% PERFORMANCE SUMMARY

summary = uilabel(mainGrid);

summary.Text = sprintf( ...
    ['PRECISION: %.1f%%   |   RECALL: %.1f%%   |   ' ...
     'F1 SCORE: %.1f%%   |   FAULT COVERAGE: %.1f%%'], ...
    performanceMetrics.precision, ...
    performanceMetrics.recall, ...
    performanceMetrics.f1Score, ...
    performanceMetrics.faultCoverage);

summary.FontSize = 13;
summary.FontWeight = 'bold';
summary.HorizontalAlignment = 'center';

summary.Layout.Row = 5;
summary.Layout.Column = [1 2];

%% UPDATE PLOTS WHEN CHANNEL CHANGES

channelDropdown.ValueChangedFcn = @(src,event) ...
    updatePlots(src.Value);

updatePlots(channelDropdown.Value);

%% NESTED PLOT FUNCTION

    function updatePlots(channelName)

        channelIndex = find(strcmp( ...
            sensorData.channelNames,channelName),1);

        if isempty(channelIndex)
            return;
        end

        t = sensorData.time;

        healthy = sensorData.channelMatrix(:,channelIndex);

        faulty = faultyData.channelMatrix(:,channelIndex);

        cla(healthyAxes);

        plot(healthyAxes,t,healthy,'LineWidth',1.3);
        hold(healthyAxes,'on');

        plot(healthyAxes,t,faulty,'--','LineWidth',1.2);

        legend(healthyAxes, ...
            {'Healthy','Faulty'},'Location','best');

        title(healthyAxes,channelName);

        xlabel(healthyAxes,'Time (seconds)');
        ylabel(healthyAxes,'Measurement');

        grid(healthyAxes,'on');

        cla(residualAxes);

        plot(residualAxes,t,faulty-healthy, ...
            'LineWidth',1.2);

        title(residualAxes,'Sensor Residual');

        xlabel(residualAxes,'Time (seconds)');
        ylabel(residualAxes,'Faulty - Healthy');

        grid(residualAxes,'on');

    end

fprintf('ECU Diagnostics Dashboard launched successfully.\n');

end
