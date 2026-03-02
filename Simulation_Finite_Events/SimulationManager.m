classdef SimulationManager < handle
    properties 
        EventQueue
        State
        ArrivalRate
        ServiceRate
        ToServe
        RandomScenario
        Policy
        
    end

    methods
        function obj = SimulationManager(arrivalRate, serviceRate, toServe, randomGenerator, policy,queueManager, numServers) %aggiungo randomGenerator come parametro del costruttore
            obj.EventQueue = EventQueue();
            obj.State = SystemState();
            obj.ArrivalRate = arrivalRate;
            obj.State.QueueManager = queueManager;
            obj.ServiceRate = serviceRate;
            obj.ToServe = toServe; %numero di clienti che si vuole servire prima di fermare la simulazione
            obj.RandomScenario = randomGenerator; 
            obj.Policy = policy;
            obj.State.totalServers = numServers;
            
            nextArrival = obj.RandomScenario.NextArrivalTime(arrivalRate);
            firstArrival = Event(nextArrival, "Arrival");
            obj.EventQueue.AddEvent(firstArrival);
         
        end

        function [lost, avgQueueLength, avgWaitingTime] = manage(obj)
            while obj.State.count< obj.ToServe
                event = obj.EventQueue.GetNextEvent();
                obj.State.clock = event.Time;
                

                switch event.Type
                    case "Arrival"
                        obj.HandleArrival();
                        
                    case "Service"
                        obj.HandleService;
                        
                end
            end
            lost = obj.State.lost;
            avgQueueLength = mean(obj.State.queueSamples);
            avgWaitingTime = mean(obj.State.waitingTimes);
        end
    end
    methods (Abstract)
        HandleArrival(obj)
        HandleService(obj)
    end

end