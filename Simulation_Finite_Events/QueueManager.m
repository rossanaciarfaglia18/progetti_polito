 
classdef (Abstract) QueueManager < handle
    methods (Abstract)
        Enqueue(obj, customer)
        customer = Dequeue(obj)
    end
end
