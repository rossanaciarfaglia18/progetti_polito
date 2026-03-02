classdef MM1_Balking_Manager < SimulationManager
    methods
        function obj = MM1_Balking_Manager(arrivalRate, serviceRate, toServe,randomGenerator, policy, queueManager, numServers)
            obj@SimulationManager(arrivalRate, serviceRate, toServe,randomGenerator, policy, queueManager, numServers);
        end

        function HandleArrival(obj)
            %cliente non accettato
            %if obj.Policy.Balk(obj.State.queue +obj.State.numInService) %considero sia persone in coda che quella servita
            if obj.Policy.Balk(obj.State.queue) %considero solo persone in coda
                obj.State.lost = obj.State.lost+1;
            else %cliente accettato
                customer = Customer(obj.State.clock);
                
                
                if obj.State.numInService < obj.State.totalServers %se ci sono servitori liberi inizio subito a servire il cliente
                    obj.State.numInService = obj.State.numInService+1;
                    disp("il numero di servitori presenti è")
                    disp(obj.State.numInService)
                    serviceTime = obj.RandomScenario.NextServiceTime();
                    serviceEvent = Event(obj.State.clock + serviceTime, "Service");
                    obj.EventQueue.AddEvent(serviceEvent);
                else
                    obj.State.queue = obj.State.queue+1; %altrimenti se c'è coda o il server è occupato lo aggiungo alla coda
                    obj.State.QueueManager.Enqueue(customer); %inserisco il customer nella coda di persone secondo una politica FIFO o LIFO
                end
            end
            % Registro la lunghezza della coda
            obj.State.queueSamples = [obj.State.queueSamples, obj.State.queue];
            %programmo il prossimo arrivo
            nextArrivalTime = obj.RandomScenario.NextArrivalTime();
            nextArrivalEvent = Event(obj.State.clock + nextArrivalTime, "Arrival");
            obj.EventQueue.AddEvent(nextArrivalEvent);
        end

        function HandleService(obj)
            if (obj.State.queue == 0)
                obj.State.numInService = obj.State.numInService - 1; % se non c'è nessuno da servire semplicemente libero il servitore
                obj.State.count        = obj.State.count + 1;         % cliente servito
                obj.State.waitingTimes = [obj.State.waitingTimes, 0];  % attesa = 0
                return 
            else %altrimenti scelgo un cliente da servire
                customer = obj.State.QueueManager.Dequeue(); %prendo il cliente
                obj.State.count = obj.State.count + 1; %dico subito che l'ho servito
                waitingTime = obj.State.clock - customer.arrivalTime; %calcolo ilsuo tempo di attesa in coda
                if waitingTime < 0
                    warning("Tempo di attesa negativo rilevato!");
                    disp("obj.State.clock")
                    disp(obj.State.clock)
                    disp("customer.arrivalTime")
                    disp(customer.arrivalTime)
                end
                obj.State.waitingTimes = [obj.State.waitingTimes, waitingTime];
                obj.State.queue =  obj.State.queue-1; % diminuisco di uno la coda
                disp("il numero di servitori presenti è")
                disp(obj.State.numInService)
       
                serviceTime = obj.RandomScenario.NextServiceTime();
                nextService = Event(obj.State.clock + serviceTime, "Service");
                obj.EventQueue.AddEvent(nextService);
            end
            % Registro la lunghezza della coda
            obj.State.queueSamples = [obj.State.queueSamples, obj.State.queue];
        end
    end
end