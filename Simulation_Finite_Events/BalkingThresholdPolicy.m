classdef BalkingThresholdPolicy < PolicyManager
    properties
        Threshold
    end

    methods
        function obj = BalkingThresholdPolicy(threshold)
            obj.Threshold = threshold;
        end

        function balk = Balk(obj, queueLenght)
            balk = logical(queueLenght >= obj.Threshold);
        end
        function SetParameters(obj, threshold)
            if nargin >= 2 && ~isempty(threshold)
                obj.Threshold = threshold;
            end
        end
    end
end