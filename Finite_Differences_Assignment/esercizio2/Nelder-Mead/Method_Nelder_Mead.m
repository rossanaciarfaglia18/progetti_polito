% ========================🌀 Nelder-Mead ===========================
function [x_min, f_min, iter, rate, valid_distance] = Method_Nelder_Mead(n, x0, f, x_opt)
    % Parameters
    max_iter = 2000000;  % Maximum number of iterations
    tol_f = 1e-10;  % Tolerance on the function values
    tol_x = 1e-10;  % Tolerance on the simplex vertices
    tol_x_best_worst = 1e-4; % Tolerance on best/worst change
    sigma = 0.1;    % Reduction factor for the shrinking phase
    iter = 0;
    rate = NaN;
    distance_norm = NaN(max_iter, 1);
    x_best_old = x0;
    x_worst_old = x0;

    % ========== Initialization of simplex ==========
    simplex = x0;  % The method starts with only x0 (the first vertex)
    values = f(x0);  % Function value at the first vertex

    % Add new vertices to form the simplex
    for i = 2:n+1
        new_vertex = x0;
        new_vertex(i-1) = x0(i-1) + rand() * 0.5; % Perturbation of component i with randomness 
        simplex = [simplex; new_vertex];  % Add the new vertex to the simplex
        values = [values; f(new_vertex)];  % Add the function value at the new vertex
    end

    buffer_size = 4;
    x_seq = NaN(n, buffer_size);     % Ogni colonna è una x_k
    buffer_index = 1;

    % ========== Main optimization loop ==========
    while iter < max_iter && norm(simplex(1, :)' - x_opt(:)) > tol_x
        % Sort the vertices based on function values
        [values, idx] = sort(values);
        simplex = simplex(idx, :);

        % Check for convergence: stop if the difference between the best
        % and worst values is less than tol_f and if the simplex vertices
        % are sufficiently close (based on tol_x)
        if abs(values(end) - values(1)) < tol_f && max(vecnorm(simplex - simplex(1, :), 2, 2)) < tol_x
            % Convergence is achieved, break the loop
            break;
        end

        % Salva best e worst correnti
        x_best = simplex(1, :);
        x_worst = simplex(end, :);

        % Condizione di arresto se entrambi cambiano poco rispetto alla iterazione precedente
        if norm(x_best - x_best_old) < tol_x_best_worst && norm(x_worst - x_worst_old) < tol_x_best_worst
            break;
        end

        % Save the current best point into the buffer
        x_seq(:, buffer_index) = x_best';
        buffer_index = mod(buffer_index, buffer_size) + 1;
        distance_norm(iter+1) = norm(x_best' - x_opt);

        % Aggiorna i valori old per la prossima iterazione
        x_best_old = x_best;
        x_worst_old = x_worst;

        % Compute the centroid of the best n vertices
        x_bar = mean(simplex(1:n, :), 1);
    
        % ============== 👉 Method Step ================
        [simplex, values] = reflection_phase(n, simplex, f, values, x_bar);
        iter = iter + 1;
    end

    valid_distance = distance_norm(~isnan(distance_norm));

    % Final results: return the best point and function value
    x_min = simplex(1, :);  % Best point found
    f_min = values(1);      % Function value at the minimum point

    % Rate of convergence
    num_saved = min(iter, buffer_size);

    if num_saved >= 4
        indices = mod((buffer_index - 1:-1:buffer_index - num_saved) - 1, buffer_size) + 1;
        x_seq_ordered = x_seq(:, fliplr(indices));
        e_k_2 = x_seq_ordered(:,end) - x_seq_ordered(:,end-1);     
        e_k = x_seq_ordered(:,end-1) - x_seq_ordered(:,end-2);
        e_k_1 = x_seq_ordered(:,end-2) - x_seq_ordered(:,end-3);
        rate = abs(log(norm(e_k_2) / norm(e_k)) / log(norm(e_k )/norm(e_k_1)) );
    else
        rate = NaN;
    end
end


% ======================== 👉 Method Steps ===========================
% ▶ Reflection Phase
function [new_simplex, new_values] = reflection_phase(n, simplex, f, values, x_bar)
    rho = 1;  % Reflection factor
    x_r = x_bar + rho * (x_bar - simplex(end, :));  % Reflected point
    reflection_value = f(x_r);

    % Evaluate reflection condition
    if values(1) <= reflection_value && reflection_value < values(end-1)
        simplex(end, :) = x_r;
        values(end) = reflection_value;
    elseif reflection_value < values(1)
        [simplex, values] = expansion_phase(n, simplex, f, values, x_r, x_bar);
    else
        [simplex, values] = contraction_phase(n, simplex, f, values, x_r, x_bar);
    end

    % Return updated simplex and values
    new_simplex = simplex;
    new_values = values;
end

% ▶ Expansion Phase
function [new_simplex, new_values] = expansion_phase(n, simplex, f, values, x_r, x_bar)
    chi = 1.5; % Expansion factor
    x_exp = x_bar + chi * (x_r - x_bar); % Expanded point
    expansion_value = f(x_exp);

    % Evaluate expansion condition
    if expansion_value < f(x_r)
        simplex(end, :) = x_exp;
        values(end) = expansion_value;
    else
        simplex(end, :) = x_r;
        values(end) = f(x_r);
    end

    % Return updated simplex and values
    new_simplex = simplex;
    new_values = values;
end

% ▶ Contraction Phase
function [new_simplex, new_values] = contraction_phase(n, simplex, f, values, x_r, x_bar)
    gamma = 0.6; % Contraction factor
    x_c = x_bar + gamma * (simplex(end, :) - x_bar); % Contracted point
    contraction_value = f(x_c);

    % Evaluate contraction condition
    if contraction_value < values(end)
        simplex(end, :) = x_c;
        values(end) = contraction_value;
    else
        % ▶ Reduction Phase
        [simplex, values] = shrinking_phase(n, simplex, f, values);
    end

    % Return updated simplex and values
    new_simplex = simplex;
    new_values = values;
end

% ▶ Reduction Phase
function [new_simplex, new_values] = shrinking_phase(n, simplex, f, values)
    sigma = 0.3; % Reduction factor
    epsilon = 1e-10; 
    x_best = simplex(1, :);

    % Shrink all the vertices towards the best point
    for i = 2:n+1
        simplex(i, :) = x_best + max(sigma * (simplex(i, :) - x_best), epsilon);
        values(i) = f(simplex(i, :));
    end

    % Update the simplex
    new_simplex = simplex;
    new_values = values;
end
