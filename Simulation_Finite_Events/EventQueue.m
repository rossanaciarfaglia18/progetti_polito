classdef EventQueue < handle
    properties
        Events = Event.empty;
    end

    methods
        function AddEvent(obj, event)
            obj.Events(end+1) = event;
            [~, idxAll] = sort([obj.Events.Time]);
            obj.Events = obj.Events(idxAll);
        end

        function event = GetNextEvent(obj)
            event = obj.Events(1);
            obj.Events = obj.Events(2:end);
        end

    end
end