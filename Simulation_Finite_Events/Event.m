
classdef Event < handle
    properties
        Time
        Type  % 'Arrival' oppure 'Service'
    end
    methods
        function obj = Event(time, type)
            obj.Time = time;
            obj.Type = string(type);
        end
    end
end
