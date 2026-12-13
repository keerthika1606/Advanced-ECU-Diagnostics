
classdef DTCManager < handle
    % DTCMANAGER
    % Manages diagnostic trouble code lifecycle.

    properties (SetAccess = private)
        Config
        Records
    end

    methods
        function obj = DTCManager(cfg)

            obj.Config = cfg;

            obj.Records = struct( ...
                'dtcCode',{}, ...
                'channel',{}, ...
                'faultType',{}, ...
                'status',{}, ...
                'occurrenceCount',{}, ...
                'firstDetected',{}, ...
                'lastDetected',{}, ...
                'healingStarted',{}, ...
                'recoveryTime',{});

            fprintf('DTCManager initialized.\n');
        end

        function records = update(obj,events,timestamp)

            assert(isscalar(timestamp) && isfinite(timestamp), ...
                'Timestamp must be a finite scalar.');

            % Process currently detected faults
            for k = 1:numel(events)

                code = events(k).dtcCode;

                index = find(strcmp( ...
                    {obj.Records.dtcCode},code),1);

                if isempty(index)

                    newRecord.dtcCode = code;
                    newRecord.channel = events(k).channel;
                    newRecord.faultType = events(k).faultType;

                    newRecord.status = events(k).status;

                    newRecord.occurrenceCount = 1;

                    newRecord.firstDetected = timestamp;
                    newRecord.lastDetected = timestamp;

                    newRecord.healingStarted = NaN;
                    newRecord.recoveryTime = NaN;

                    obj.Records(end+1) = newRecord;

                else

                    record = obj.Records(index);

                    % Count a new occurrence after clearance
                    if strcmp(record.status,'CLEARED')
                        record.occurrenceCount = ...
                            record.occurrenceCount + 1;

                        record.firstDetected = timestamp;
                        record.recoveryTime = NaN;
                    end

                    record.channel = events(k).channel;
                    record.faultType = events(k).faultType;

                    if strcmp(events(k).status,'CONFIRMED')
                        record.status = 'CONFIRMED';
                    else
                        record.status = 'PENDING';
                    end

                    record.lastDetected = timestamp;
                    record.healingStarted = NaN;

                    obj.Records(index) = record;
                end
            end

            % Process faults that are no longer detected
            existingCodes = {obj.Records.dtcCode};

            activeCodes = {events.dtcCode};

            for k = 1:numel(existingCodes)

                if any(strcmp(activeCodes,existingCodes{k}))
                    continue;
                end

                record = obj.Records(k);

                if strcmp(record.status,'CLEARED')
                    continue;
                end

                if strcmp(record.status,'CONFIRMED') || ...
                   strcmp(record.status,'PENDING')

                    record.status = 'HEALING';
                    record.healingStarted = timestamp;

                elseif strcmp(record.status,'HEALING')

                    elapsed = timestamp - record.healingStarted;

                    if elapsed >= obj.Config.diagnostics.healingTime

                        record.status = 'CLEARED';
                        record.recoveryTime = timestamp;
                    end
                end

                obj.Records(k) = record;
            end

            records = obj.Records;

            fprintf('\n===== DTC LIFECYCLE UPDATE =====\n');

            for k = 1:numel(records)

                fprintf('%s | Channel %d | %s | Occurrences: %d\n', ...
                    records(k).dtcCode, ...
                    records(k).channel, ...
                    records(k).status, ...
                    records(k).occurrenceCount);
            end
        end
    end
end
