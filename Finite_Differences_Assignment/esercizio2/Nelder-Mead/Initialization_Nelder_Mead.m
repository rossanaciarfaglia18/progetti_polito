% ========================🌀 Initialization ===========================
function x0 = Initialization_Nelder_Mead (n, f) 
x0 = zeros(1, n);       
% ========▶️ Chained Rosenbrock function ========
if f == 1 
    for i = 1:n
        if mod(i, 2) == 1      % Se i è dispari
            x0(i) = -1.2;
        else                   % Se i è pari
            x0(i) = 1.0;
        end
    end
% ========▶️ Chained Wood function ========
elseif f == 2  % Seconda funzione
    for i = 1:n
        if mod(i, 2) == 1  % Se i è dispari
            if i <= 4
                x0(i) = -3;  % xi = -3, se i ≤ 4
            else
                x0(i) = -2;  % xi = -2, se i > 4
            end
        else  % Se i è pari
            if i <= 4
                x0(i) = -1;  % xi = -1, se i ≤ 4
            else
                x0(i) = 0;   % xi = 0, se i > 4
            end
        end
    end
% ========▶️ Chained Powel singular function ========
elseif f == 3 
    for i = 1:n
        mod_i = mod(i, 4);  % Calcola il resto della divisione per 4
        if mod_i == 1
            x0(i) = 3;  % xi = 3, se mod(i, 4) = 1
        elseif mod_i == 2
            x0(i) = -1;  % xi = -1, se mod(i, 4) = 2
        elseif mod_i == 3
            x0(i) = 0;   % xi = 0, se mod(i, 4) = 3
        else
            x0(i) = 1;   % xi = 1, se mod(i, 4) = 0
        end
    end
end