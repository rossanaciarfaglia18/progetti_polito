% ========================🌀 Nelder-Mead ===========================
function [x_min, f_min, iter, rate, X_hist, error, f_best] = Method_Nelder_Mead_2D(n, x0, f, x_opt)
    % Parameters
    max_iter = 1e6;              % Maximum number of iterations
    tol_f = 1e-14;               % Tolerance on function values
    tol_x = 1e-14;               % Tolerance on simplex vertices
    tol_x_best_worst = 1e-4;     % Tolerance on best/worst point change
    sigma = 0.1;                 % Reduction factor for shrinking phase
    iter = 0;
    rate = NaN;
    error = [];
    f_best = [];  

    % ========== Initialization of simplex ==========
    simplex = x0;
    values = f(x0);

    for i = 2:n+1
        new_vertex = x0;
        new_vertex(i-1) = x0(i-1) + rand() * 0.5;
        simplex = [simplex; new_vertex];
        values = [values; f(new_vertex)];
    end

    buffer_size = 4;
    x_seq = NaN(n, buffer_size);
    buffer_index = 1;

    X_hist = [];

    % Init best/worst tracking
    x_best_old = x0;
    x_worst_old = x0;

    % ========== Main optimization loop ==========
    while iter < max_iter && norm(simplex(1, :)' - x_opt(:)) > tol_x
        [values, idx] = sort(values);
        simplex = simplex(idx, :);

        x_best = simplex(1, :);
        x_worst = simplex(end, :);

        % Save best point history
        X_hist = [X_hist; x_best];

        % Convergence test
        if abs(values(end) - values(1)) < tol_f && ...
           max(vecnorm(simplex - simplex(1, :), 2, 2)) < tol_x
            break;
        end

        % 👉 Additional convergence criterion (best/worst stability)
        if norm(x_best - x_best_old) < tol_x_best_worst && ...
           norm(x_worst - x_worst_old) < tol_x_best_worst
            break;
        end

        % Save error and best function value
        x_seq(:, buffer_index) = x_best';
        error(iter + 1) = norm(x_best' - x_opt(:));
        f_best(iter + 1) = values(1);

        buffer_index = mod(buffer_index, buffer_size) + 1;

        % Update old best/worst
        x_best_old = x_best;
        x_worst_old = x_worst;

        % Compute centroid
        x_bar = mean(simplex(1:n, :), 1);

        % Method step
        [simplex, values] = reflection_phase(n, simplex, f, values, x_bar);
        iter = iter + 1;
    end

    x_min = simplex(1, :);
    f_min = values(1);

    % ========== Estimate convergence rate ==========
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
function [new_simplex, new_values] = reflection_phase(n, simplex, f, values, x_bar)
    rho = 1;
    x_r = x_bar + rho * (x_bar - simplex(end, :));
    reflection_value = f(x_r);

    if values(1) <= reflection_value && reflection_value < values(end-1)
        simplex(end, :) = x_r;
        values(end) = reflection_value;
    elseif reflection_value < values(1)
        [simplex, values] = expansion_phase(n, simplex, f, values, x_r, x_bar);
    else
        [simplex, values] = contraction_phase(n, simplex, f, values, x_r, x_bar);
    end

    new_simplex = simplex;
    new_values = values;
end

function [new_simplex, new_values] = expansion_phase(n, simplex, f, values, x_r, x_bar)
    chi = 2;
    x_exp = x_bar + chi * (x_r - x_bar);
    expansion_value = f(x_exp);

    if expansion_value < f(x_r)
        simplex(end, :) = x_exp;
        values(end) = expansion_value;
    else
        simplex(end, :) = x_r;
        values(end) = f(x_r);
    end

    new_simplex = simplex;
    new_values = values;
end

function [new_simplex, new_values] = contraction_phase(n, simplex, f, values, x_r, x_bar)
    gamma = 0.5;
    x_c = x_bar + gamma * (simplex(end, :) - x_bar);
    contraction_value = f(x_c);

    if contraction_value < values(end)
        simplex(end, :) = x_c;
        values(end) = contraction_value;
    else
        [simplex, values] = shrinking_phase(n, simplex, f, values);
    end

    new_simplex = simplex;
    new_values = values;
end

function [new_simplex, new_values] = shrinking_phase(n, simplex, f, values)
    sigma = 0.5;
    epsilon = 1e-10;
    x_best = simplex(1, :);

    for i = 2:n+1
        simplex(i, :) = x_best + max(sigma * (simplex(i, :) - x_best), epsilon);
        values(i) = f(simplex(i, :));
    end

    new_simplex = simplex;
    new_values = values;
end
