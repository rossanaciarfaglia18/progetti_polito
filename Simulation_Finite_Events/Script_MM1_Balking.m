
clear all; close all; clc;

rng(343342)
ArrivalRate = 1.5;
ServiceRate = 1;
toServe = 1000;
threshold = 4;
numServers = 1; 

% [1] SIMULO PRIMA TUTTO UNA VOLTA PER ISTANZIARE I VARI OGGETTI
randomGenerator = RandomGeneratoExponential(ArrivalRate, ServiceRate);
policy = BalkingThresholdPolicy(threshold);
queueManager = PriorityQueueManager(); % o LIFOQueueManager o PriorityQueueManager
% Creazione del simulatore
simulator = MM1_Balking_Manager(ArrivalRate, ServiceRate, toServe, randomGenerator, policy, queueManager, numServers);
% Esecuzione della simulazione
[lostCustomers, avgQueueLength, avgWaitingTime] = simulator.manage();


% [2] ORA POSSO MODIFICARE I PARAMETRI
% lista dei parametri
paramList = {
    [4, 0.5,1, 2],   % threshold=4, arrivalRate=1.5, serviceRate=1, numServers
    [4, 1, 1, 4],   % threshold=4, arrivalRate=1.8, serviceRate=1, numServers
    [4, 1.5,1, 6],   % threshold=4, arrivalRate=1.2, serviceRate=1, numServers
    [4, 2,1, 8]  % threshold=4, arrivalRate=2.0, serviceRate=1.5, numServers
};
results = VaryPolicyAndSimulate(policy, randomGenerator, toServe, paramList);

% Per visualizzare i risultati
for i = 1:length(results)
    disp(results(i));
end