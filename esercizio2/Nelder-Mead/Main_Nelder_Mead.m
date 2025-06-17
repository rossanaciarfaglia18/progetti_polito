%% funziona ma per valori di n piccoli, man mano che crescono servirebbero moltissime piu iterazioni per arrivare a quello che stiamo cercando
% clc;
rng(min(343341, 345926));         
n_vals = [10, 25, 50];      
f_vals = [1, 2, 3];           
n_vals = 10;
f_vals = 3;


%Loop per ogni dimensione n e per ogni funzione
for k = 1:length(n_vals)
    n = n_vals(k);            % current dimension

    % ========================🌀Initialization ===========================
    for f_idx = 1:length(f_vals)
        f = f_vals(f_idx);    
        
        x0 = Initialization_Nelder_Mead(n, f);
        disp(['Punto iniziale x0: ', mat2str(round(x0, 4))]);

                
        % ========================🌀Nelder-Mead ===========================
        if f == 1
            tic
            [x_min, f_min, last_iter, rate, distance_norm] = Method_Nelder_Mead(n, x0, @f1, ones(n,1));
            disp(['tempo necessario: ', mat2str(toc)]);
            
        elseif f == 2
            tic
            [x_min, f_min, last_iter, rate, distance_norm] = Method_Nelder_Mead(n, x0, @f2, ones(n,1));
            disp(['Tempo per Convergenza di x0: ',  mat2str(toc)]);
        elseif f == 3
            tic
            [x_min, f_min, last_iter, rate, distance_norm] = Method_Nelder_Mead(n, x0, @f3, zeros(n,1));
            disp(['Tempo per Convergenza di x0: ',  mat2str(toc)]);
        end
        
       % Stampa i risultati per la funzione corrente con 4 cifre significative
        disp(['Funzione ', num2str(f), ' - Dimensione n = ', num2str(n)]);
        disp(['Punto minimo: ', mat2str(round(x_min, 4))]);  % Arrotonda a 4 cifre
        disp(['Valore minimo: ', num2str(f_min, '%.4g')]);  % Usa 4 cifre significative
        disp(['Ultima iterazione: ', num2str(last_iter, '%.4g')]); 
        

        x = 0:length(distance_norm)-1;  % Indici da 0 in poi
        y = distance_norm;              % Valori del vettore
        
        figure;
        plot(x, y, 'b-', 'LineWidth', 4);      % Linea blu spessa
        xlabel('Index of Iteration');
        ylabel('Norm of the error');
        title('Graphic of the error');
        grid on;
    end
end

% ======================== Generation of random points to evaluate the convergence ===========================
n = 25; % Change the value to get results
f = f_vals;
x0 = Initialization_Nelder_Mead(n, f);
x_opt = ones(1, n);
num_iteration = 10;
iteration = [];
random_point = ones(1, n); 
final_rates = [];
time = [];
x_min_random = ones(1, n);
for point = 1:num_iteration
    % Generate a random point in the interval [x0_rosenbrock - 1, x0_rosenbrock + 1] ^ dim
   
    random_point = (rand(n, 1) * 2 - 1)' + x0;  % Random in the range [-1, 1] and shifted by x0
    disp(['Punto random: ', mat2str(round(random_point, 4))]);
    % Modify the function used for convergence --> f1, f2, f3
    tic
    [x_min_random, f_min_random, last_iter, final_rates(point), distance_norm] = Method_Nelder_Mead(n, random_point, @f3, x_opt);
    disp(['tempo necessario: ', mat2str(toc)]);
    time = [time, toc];
    iteration = [iteration, last_iter];
    % Save the obtained value
    elapsed_time = toc;
end


% ======================== Objective Function ===========================
% ========▶️ Chained Rosenbrock function ========
function S = f1(x)
    S = sum(100 * (x(1:end-1).^2 - x(2:end)).^2 + (x(1:end-1) - 1).^2);
end


% ========▶️ Chained Wood function ========
function F = f2(x)
    n = length(x);        
    
    k = (n - 2) / 2;       % numer of terms
    F = 0;               

    for j = 1:k
        i = 2 * j;         
        
        term1 = 100 * (x(i-1)^2 - x(i))^2;
        term2 = (x(i-1) - 1)^2;
        term3 = 90 * (x(i+1)^2 - x(i+2))^2;
        term4 = (x(i+1) - 1)^2;
        term5 = 10 * (x(i) + x(i+2) - 2)^2;
        term6 = (x(i) - x(i+2))^2 / 10;
        
        % Compute the value of the function
        F = F + term1 + term2 + term3 + term4 + term5 + term6;
    end
end


% ========▶️ Chained Powel singular function ========
function F = f3(x)
    n = length(x);  
    k = (n - 2) / 2;  
    F = 0;

    for j = 1:k
        i = 2 * j; 
        
        term1 = (x(i-1) + 10*x(i))^2;
        term2 = 5 * (x(i+1) - x(i+2))^2;
        term3 = (x(i) - 2*x(i+1))^4;
        term4 = 10 * (x(i-1) - x(i+2))^4;

        % Compute the value of the function
        F = F + term1 + term2 + term3 + term4;
    end
end