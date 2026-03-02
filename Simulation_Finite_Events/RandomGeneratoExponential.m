classdef RandomGeneratoExponential < RandomGenerator
    properties
        ArrivalRate
        ServiceRate
    end
    methods
        function obj = RandomGeneratoExponential(arrivalRate, serviceRate)
            if nargin > 0
                obj.ArrivalRate = arrivalRate;
                obj.ServiceRate = serviceRate;
            end
        end
        function nextArrival = NextArrivalTime(obj, arrivalRate)
             nextArrival = exprnd(1/obj.ArrivalRate);
        end
        function nextService = NextServiceTime(obj, serviceRate)
            nextService = exprnd(1/obj.ServiceRate);
        end

        function SetParameters(obj, arrivalRate, serviceRate)
            if nargin >= 2 && ~isempty(arrivalRate)
                obj.ArrivalRate = arrivalRate;
            end
            if nargin >= 3 && ~isempty(serviceRate)
                obj.ServiceRate = serviceRate;
            end
        end
    end
end