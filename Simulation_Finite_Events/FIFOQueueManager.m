
classdef FIFOQueueManager < QueueManager
    properties
        Queue = {}
    end

    methods
        function Enqueue(obj, customer)
            obj.Queue{end+1} = customer;
        end

        function customer = Dequeue(obj)
            customer = obj.Queue{1};
            obj.Queue(1) = [];
        end
    end
end
