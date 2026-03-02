function results = VaryPolicyAndSimulate(policy, randomGenerator, toServe, paramList)
    results = struct();
    nTests = length(paramList);
    
    for i = 1:nTests
        params = paramList{i}; % ora params è una cella contenente [threshold, arrivalRate, serviceRate, numServers]
        disp("i servitori dovrebbero iniziare da zero")
        % Aggiorna policy
        threshold = params(1);
        arrivalRate = params(2);
        serviceRate = params(3);
        numServers = params(4);
        
        policy.SetParameters(threshold);
        randomGenerator.SetParameters(arrivalRate, serviceRate);
        
        queueManager = PriorityQueueManager(); %genero una coda nuova

        % Crea nuovo simulatore
        simulator = MM1_Balking_Manager(arrivalRate, serviceRate, toServe, randomGenerator, policy, queueManager, numServers);
        
        % Esegui simulazione
        [lostCustomers, avgQueueLength, avgWaitingTime] = simulator.manage();
        
        % Salva risultati
        results(i).params = params;
        results(i).lostCustomers = lostCustomers;
        results(i).avgQueueLength = avgQueueLength;
        results(i).avgWaitingTime = avgWaitingTime;
    end
end
