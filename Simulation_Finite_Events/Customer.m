classdef Customer
    properties
        arrivalTime
        priority
    end
    
    methods
        function obj = Customer(arrivalTime, priority)
            if nargin < 2
                priority = rand();  % default
            end
            obj.arrivalTime = arrivalTime;
            obj.priority = priority;
        end
    end
end
