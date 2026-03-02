classdef LIFOQueueManager < QueueManager
    properties
        Queue = {}
    end

    methods
        function Enqueue(obj, customer)
            obj.Queue{end+1} = customer;
        end

        function customer = Dequeue(obj)
            customer = obj.Queue{end};
            obj.Queue(end) = [];
        end
    end
end
