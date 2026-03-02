% function [f_new, x_k, k, rate] = Modified_Newton_Method(h, f, grad_f, hess_f, grad_finite_diff, hess_finite_diff, x, flag_finite_diff, kmax)
%     % Parametri
%     k = 0;
%     n = length(x);
%     epsilon_m = 1e-10;   % Tolleranza per il criterio di arresto
%     delta = sqrt(epsilon_m);  % Parametro per la stabilizzazione
%     tolgrad = 1e-06;    % Tolleranza per il gradiente
%     x_k = x;           % Inizializzazione del punto iniziale    
%     % Compute gradient
%     if flag_finite_diff == 0  % Non usare differenze finite
%         h = h * ones(n, 1);        
%         grad_fk = grad_f(x_k);     % Usa il gradiente esatto
%     elseif flag_finite_diff == 1   % Usa differenze finite con h costante
%         h = h * ones(n, 1);
%         grad_fk = grad_finite_diff(x_k, h);
%     else
%         h = h .* abs(x_k); % usa la DF con h variabile quando h == 2
%         grad_fk = grad_finite_diff(x_k, h);
%     end
%     
%     gradfk_norm = norm(grad_fk);
%     
%     % Prima del ciclo while:
%     buffer_size = 4;
%     x_seq = NaN(length(x), buffer_size);  % Ogni colonna è un vettore x_k
%     buffer_index = 1;                    % Indice iniziale
%     x_k_old = 10 .* ones(length(x), 1);
%     equal = false;
%     % Dentro il ciclo while:
%     while k < kmax && gradfk_norm > tolgrad  && ~equal
%         x_k_old = x_k(:);
%         % disp(k)
%         % Calcola l'errore rispetto alla soluzione ottima
%         if k >= kmax - 2000 % conviene prendere solo le ultime iterazioni altrimenti ci mette troppo
%             x_k = x_k(:);  % Forza vettore colonna
%             x_seq(:, buffer_index) = x_k;  % Salva x_k nella colonna buffer_index
%             buffer_index = mod(buffer_index, buffer_size) + 1;
%         end
%         
%         % Calcola la Hessiana
%         if flag_finite_diff == 1
%             hess_fk = hess_finite_diff(x_k, h);  % Calcola la Hessiana usando differenze finite
%         elseif flag_finite_diff == 0
%             hess_fk = hess_f(x_k);  % Usa la Hessiana diretta
%         else
%             hess_fk = hess_finite_diff(x_k, h);  % Usa la Hessiana con le differenze finite ma h variabile            
%         end
%         
%         % Cholesky factorization with added multiple identity
%         B_k = choleski_add_identity(hess_fk, delta, n);
%         
%         % Risolvi il sistema per il passo di Newton
%         y = B_k \ (-grad_fk);
%         pk = B_k' \ y;
%         
%         % Backtracking line search
%         alpha = backtracking(f, grad_fk, x_k, pk);
%         
%         % Aggiorna il punto x_k
%         x_k = x_k + alpha * pk;
%         f_new = f(x_k);  % Calcola il nuovo valore della funzione
%         if flag_finite_diff == 0
%             grad_fk = grad_f(x_k);
%         elseif flag_finite_diff == 1
%             grad_fk = grad_finite_diff(x_k, h);
%         else
%             grad_fk = grad_finite_diff(x_k, h); 
%         end
%        % Ricalcola il gradiente per il nuovo punto
%         gradfk_norm = norm(grad_fk);  % Ricalcola la norma del gradiente
% 
%        % controllo che x_new sia diverso dal vecchio altrimenti siamo nello
%        % stesso punto
%         if norm(x_k_old - x_k) < 1e-10
%             fprintf('Mi sono fermato all'iterazione: %d\n', k);
%             equal = true;
%         end
%         k = k + 1;
%     end
% 
% Rate of convergence
%     num_saved = min(iter, buffer_size);
% 
%     if num_saved >= 4
%         indices = mod((buffer_index - 1:-1:buffer_index - num_saved) - 1, buffer_size) + 1;
%         x_seq_ordered = x_seq(:, fliplr(indices));
%         e_k_2 = x_seq_ordered(:,end) - x_seq_ordered(:,end-1);     
%         e_k = x_seq_ordered(:,end-1) - x_seq_ordered(:,end-2);
%         e_k_1 = x_seq_ordered(:,end-2) - x_seq_ordered(:,end-3);
%         rate = abs(log(norm(e_k_2) / norm(e_k)) / log(norm(e_k )/norm(e_k_1)) );
%      end
% end


% function [f_new, x_k, k, rate, x_k_trajectory] = Modified_Newton_Method(h, f, grad_f, hess_f, grad_finite_diff, hess_finite_diff, x, flag_finite_diff, kmax)
%     % Parametri iniziali
%     k = 0;
%     n = length(x);
%     epsilon_m = 1e-10;
%     delta = sqrt(epsilon_m);
%     tolgrad = 1e-5;
%     x_k = x;
% 
%     % Inizializza la traiettoria dei punti x_k
%     x_k_trajectory = x_k(:)';  % salva il primo punto come riga
% 
%     % Calcolo iniziale del gradiente
%     if flag_finite_diff == 0
%         h = h * ones(n, 1);
%         grad_fk = grad_f(x_k);
%     elseif flag_finite_diff == 1
%         h = h * ones(n, 1);
%         grad_fk = grad_finite_diff(x_k, h);
%     else
%         h = h .* abs(x_k);
%         grad_fk = grad_finite_diff(x_k, h);
%     end
% 
%     gradfk_norm = norm(grad_fk);
% 
%     % Buffer per calcolo del rate
%     buffer_size = 4;
%     x_seq = NaN(length(x), buffer_size);
%     buffer_index = 1;
%     x_k_old = 10 .* ones(length(x), 1);
%     equal = false;
% 
%     % Ciclo iterativo
%     while k < kmax && gradfk_norm > tolgrad && ~equal
%         x_k_old = x_k(:);
% 
%         % Salva x_k per il rate
%         if k >= kmax - 1000
%             x_seq(:, buffer_index) = x_k(:);
%             buffer_index = mod(buffer_index, buffer_size) + 1;
%         end
% 
%         % Calcola la Hessiana
%         if flag_finite_diff == 1
%             hess_fk = hess_finite_diff(x_k, h);
%         elseif flag_finite_diff == 0
%             hess_fk = hess_f(x_k);
%         else
%             hess_fk = hess_h_var(x_k, h);
%         end
% 
%         % Stabilizzazione Hessiana
%         B_k = choleski_add_identity(hess_fk, delta, n);
% 
%         % Calcola passo di Newton modificato
%         y = B_k \ (-grad_fk);
%         pk = B_k' \ y;
% 
%         % Line search
%         alpha = backtracking(f, grad_fk, x_k, pk);
% 
%         % Aggiorna il punto
%         x_k = x_k + alpha * pk;
%         f_new = f(x_k);
% 
%         % Salva la traiettoria
%         x_k_trajectory(end+1, :) = f(x_k);
% 
%         % Aggiorna gradiente
%         if flag_finite_diff == 0
%             grad_fk = grad_f(x_k);
%         elseif flag_finite_diff == 1
%             grad_fk = grad_finite_diff(x_k, h);
%         else
%             grad_fk = grad_finite_diff(x_k, h);
%         end
% 
%         gradfk_norm = norm(grad_fk);
% 
%         if norm(x_k_old - x_k) < 1e-10
%             fprintf('Mi sono fermato all''iterazione: %d\n', k);
%             equal = true;
%         end
% 
%         k = k + 1;
%     end
% 
%     num_saved = min(iter, buffer_size);
%     if num_saved >= 4
%         indices = mod((buffer_index - 1:-1:buffer_index - num_saved) - 1, buffer_size) + 1;
%         x_seq_ordered = x_seq(:, fliplr(indices));
%         e_k_2 = x_seq_ordered(:,end) - x_seq_ordered(:,end-1);     
%         e_k = x_seq_ordered(:,end-1) - x_seq_ordered(:,end-2);
%         e_k_1 = x_seq_ordered(:,end-2) - x_seq_ordered(:,end-3);
%         rate = abs(log(norm(e_k_2) / norm(e_k)) / log(norm(e_k )/norm(e_k_1)) );
%     else
%         rate = NaN;
%     end
% end


% only for 2D: 
function [f_new, x_k, k, rate, f_value, error, trajectory] = Modified_Newton_Method( ...
    h, f, grad_f, hess_f, grad_finite_diff, hess_finite_diff, ...
    x, flag_finite_diff, kmax)

    % Parametri
    k = 0;
    n = length(x);
    epsilon_m = 1e-10;        % Tolleranza per il criterio di arresto
    delta = sqrt(epsilon_m); % Parametro per la stabilizzazione
    tolgrad = 1e-6;           % Tolleranza per il gradiente
    x_k = x;                  % Inizializzazione del punto iniziale
    trajectory = [x_k];
    % Inizializzazione gradiente
    if flag_finite_diff == 0
        h = h * ones(n, 1);
        grad_fk = grad_f(x_k);
    elseif flag_finite_diff == 1
        h = h * ones(n, 1);
        grad_fk = grad_finite_diff(x_k, h);
    else
        h = h .* abs(x_k);
        grad_fk = grad_finite_diff(x_k, h);
    end
    gradfk_norm = norm(grad_fk);

    % Buffer per il calcolo del rate
    buffer_size = 4;
    x_seq = NaN(length(x), buffer_size);
    buffer_index = 1;
    x_k_old = 10 .* ones(length(x), 1);
    equal = false;

    % Inizializzazione vettori output
    f_value = f(x_k);
    error = norm(x_k - ones(n,1));
    
    % Ciclo di ottimizzazione
    while k < kmax && gradfk_norm > tolgrad && ~equal
        %disp(k)
        x_k_old = x_k(:);

        % Salvataggio per rate
        if k >= kmax - 100
            x_k = x_k(:);
            x_seq(:, buffer_index) = x_k;
            buffer_index = mod(buffer_index, buffer_size) + 1;
        end

        % Calcolo Hessiana
        if flag_finite_diff == 1
            hess_fk = hess_finite_diff(x_k, h);
        elseif flag_finite_diff == 0
            hess_fk = hess_f(x_k);
        else
            hess_fk = hess_finite_diff(x_k, h);
        end

        % Stabilizzazione con Cholesky modificata
        B_k = choleski_add_identity(hess_fk, delta, n);

        % Direzione di Newton
        y = B_k \ (-grad_fk);
        pk = B_k' \ y;

        % Line search
        alpha = backtracking(f, grad_fk, x_k, pk);

        % Aggiornamento
        x_k = x_k + alpha * pk;
        f_k = f(x_k);
        f_value = [f_value; f_k];
        error = [error; norm(x_k - ones(n,1))];

        % Salvataggio della traiettoria
        trajectory = [trajectory, x_k(:)];
        % Aggiorna gradiente
        if flag_finite_diff == 0
            grad_fk = grad_f(x_k);
        else
            grad_fk = grad_finite_diff(x_k, h);
        end
        gradfk_norm = norm(grad_fk);

        % Controllo se x è cambiato
        if norm(x_k_old - x_k) < 1e-10
            fprintf('Mi sono fermato all''iterazione: %d\n', k);
            equal = true;
        end
        k = k + 1;
    end
   
    e_k   = norm(x_seq(:, end)   - ones(n,1));
    e_k_1 = norm(x_seq(:, end-1) - ones(n,1));
    e_k_2 = norm(x_seq(:, end-2) - ones(n,1));
        
    rate = abs( log(e_k / e_k_1) / log(e_k_1 / e_k_2) );
    f_new = f_k;  % Ultimo valore della funzione
end



function L = choleski_add_identity(hessfk, delta, n)
    kmax = 100;
    min_diag = min(diag(hessfk));
    
    % Inizializzazione tau
    if min_diag > 0
        tauk = 0;
    else
        tauk = max(-min_diag + delta, 1e-3);
    end
    
    flag = 1;
    k = 0;
    I = speye(n);  % Prealloca solo una volta
    B_k = hessfk;  % Evita di toccare hessfk ogni iterazione

    while k < kmax && flag ~= 0
        % Solo aggiorna la diagonale, più veloce che sommare intere matrici sparse
        B_k_updated = B_k + tauk * I;
        
        % Cholesky tentativo
        [L, flag] = chol(B_k_updated, 'lower');
        
        if flag == 0
            break;
        end
        
        % Aggiorna tauk solo se fallisce
        tauk = max(5 * tauk, 1e-3);
        k = k + 1;
    end

    if tauk > 1e6
        error('Tau troppo grande. Matrice non resa positiva definita.');
    elseif k == kmax && flag ~= 0
        error('Non convergente dopo %d iterazioni.', kmax);
    end
end



% function L = choleski_add_identity(hessfk, delta, n)
%     kmax = 25;  % Maximum number of iterations
%     min_element = min(diag(hessfk)); % Min element of diagonal to check
%     
%     % Initialize tau based on the smallest diagonal element
%     if min_element > 0
%         tauk = 0; % No need to add anything
%     else
%         tauk = max(-min_element + delta, 1e-3); % Add a small perturbation if necessary
%     end
% 
%     flag_positive_def = 1;
%     k = 0;
%     B_k = hessfk; % Matrix B_k initialized as the Hessian
%     
%     while k < kmax && flag_positive_def ~= 0
%         % Add tau_k to the diagonal (sparse identity matrix for efficiency)
%         B_k = B_k + tauk * speye(n);
%         
%         % Try Cholesky factorization
%         [L, flag_positive_def] = chol(B_k, 'lower'); 
%         if flag_positive_def == 0  % Positive definite
%             break;
%         else
%             % Increase tauk if not positive definite
%             % tauk = tauk * 1.1;
%             tauk = max(5 * tauk, 1e-3);  % Increase tau and retry
%         end
%   
%         k = k + 1;
%     end
%     
%     % Check for failure to make the matrix positive definite
%     if tauk > 1e6
%         error('Tauk too large. Cannot make matrix positive definite.');
%     elseif k == kmax && flag_positive_def ~= 0
%         error('Bk not positive definite after maximum iterations.');
%     end
% end



function alpha = backtracking(f, grad_f_k, x_k, p_k)
    alpha = 1;  % Start with an initial guess for alpha
    iter = 0;
    max_iter = 100;
    rho = 0.9;
    c = 1e-3;
    % Armijo's condition
    while f(x_k + alpha * p_k) > f(x_k) + c * alpha * grad_f_k' * p_k
        if alpha <= 1e-10 % Stop if alpha becomes too small --> nella rosen non entra
            % warning('Alpha too small, stopping backtracking.');
            return
        end
        
        alpha = alpha * rho;  % Reduce alpha by a factor of rho
        iter = iter + 1;
        
        if iter > max_iter
            % warning('Maximum iterations reached in backtracking.');
            return
        end
    end
end
