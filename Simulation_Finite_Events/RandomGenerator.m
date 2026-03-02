classdef (Abstract) RandomGenerator <handle
    methods (Abstract)
        nextArrival = NextArrivalTime(obj)
        nextService = NextServiceTime(obj)
        SetParameters(obj, arrivalRate, serviceRate)
    end
end