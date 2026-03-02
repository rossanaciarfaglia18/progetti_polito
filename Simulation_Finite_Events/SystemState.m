classdef SystemState < handle
    properties
        count = 0;
        lost = 0;
        clock = 0;
        numInService = 0; %numero di serventi occupati
        totalServers = 1;
        queue = 0; %quante persone ci sono in coda (non contando quelle servite)
        queueSamples = []; % salvataggio lunghezza coda nel tempo
        waitingTimes = []; % salvataggio tempi di attesa
        QueueManager
    end
end