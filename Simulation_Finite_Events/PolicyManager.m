classdef PolicyManager < handle
    methods(Abstract)
        balk = Balk(obj, queueLength)
        SetParameters(obj, params)
    end
end