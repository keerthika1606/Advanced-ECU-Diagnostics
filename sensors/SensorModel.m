
classdef SensorModel
    % Multi-channel automotive sensor measurement model

    properties (SetAccess = private)
        Config
        NoiseSigma
        Resolution
    end

    methods
        function obj = SensorModel(cfg)
            obj.Config = cfg;

            baseNoise = cfg.sensor.noiseStandardDeviation;

            noiseScale = [
                1 1 1 1 ...
                10 10 20 2 ...
                10 10 10 10 ...
                400 4 20 2
                ];

            obj.NoiseSigma = baseNoise * noiseScale;

            obj.Resolution = [
                0.001 0.001 0.001 0.001 ...
                0.01 0.01 0.01 0.01 ...
                0.01 0.01 0.01 0.01 ...
                1 0.001 0.01 0.001
                ];

            assert(numel(obj.NoiseSigma) == cfg.channelCount, ...
                'Noise configuration mismatch.');

            fprintf('SensorModel initialized.\n');
            fprintf('Configured channels: %d\n', cfg.channelCount);
        end

        function result = process(obj, plantData, calibrationOffset)

            X = plantData.channelMatrix;
            [N,C] = size(X);

            assert(C == obj.Config.channelCount, ...
                'Unexpected channel count.');

            assert(all(isfinite(X),'all'), ...
                'Plant data contains invalid values.');

            if nargin < 3
                calibrationOffset = zeros(1,C);
            end

            calibrationOffset = calibrationOffset(:)';

            assert(numel(calibrationOffset) == C, ...
                'Calibration offset must contain 16 values.');

            sigma = repmat(obj.NoiseSigma,N,1);
            noise = sigma .* randn(N,C);

            measured = X + noise + ...
                repmat(calibrationOffset,N,1);

            resolution = repmat(obj.Resolution,N,1);
            quantized = round(measured ./ resolution) .* resolution;

            % APP and TPS sensor voltage limits
            supply = obj.Config.sensor.supplyVoltage;
            quantized(:,1:4) = ...
                min(max(quantized(:,1:4),0),supply);

            assert(all(isfinite(quantized),'all'), ...
                'Invalid sensor output detected.');

            result.time = plantData.time;
            result.channelMatrix = quantized;
            result.channelNames = plantData.channelNames;
            result.noiseMatrix = noise;
            result.calibrationOffset = calibrationOffset;

            result.metadata.channelCount = C;
            result.metadata.sampleCount = N;
            result.metadata.noiseModel = 'Gaussian measurement noise';
            result.metadata.quantization = 'Uniform ADC quantization';

            fprintf('\nSENSOR PROCESSING COMPLETE\n');
            fprintf('Channels processed: %d\n',C);
            fprintf('Samples processed: %d\n',N);
        end
    end
end
