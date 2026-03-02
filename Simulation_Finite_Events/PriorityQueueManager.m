
classdef PriorityQueueManager < QueueManager
    properties
        Queue = {}
    end

    methods
        function Enqueue(obj, customer)
            obj.Queue{end+1} = customer;
            [~, idx] = sort(cellfun(@(c) c.priority, obj.Queue), 'descend');
            obj.Queue = obj.Queue(idx);
        end

        function customer = Dequeue(obj)
            customer = obj.Queue{1};
            obj.Queue(1) = [];
        end
    end
end
