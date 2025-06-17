%% Powell function per dim = 10^3, 10^4, 10^5 %%
clc
clear all
close all
rng(min(343341, 345926)); 
dim = 10^5; % change it
disp("dimension:")
kmax = 100;    
disp(dim)

% ============================== 🌀Initialization ===============================
% =============▶️ Powel function =============
f3_powell = @(x) sum( ...
    (x(1:4:end) + 10*x(2:4:end)).^2 + ...
    5*(x(3:4:end) - x(4:4:end)).^2 + ...
    (x(2:4:end) - 2*x(3:4:end)).^4 + ...
    10*(x(1:4:end) - x(4:4:end)).^4 ...
);


% ========= ✅ GRADIENT =========
% gradient of the function
grad_powell = @(x) grad_powell_fun(x);

% Hessian matrix of the function
hess_powell = @(x) hess_powell_fun(x);

% ========= ✅ FINITE DIFFERENCES =========
% Implementation of centered finite differences approximation for the gradient of f1 and
gradf_finite_diff_powell = @(x,h) gradf_finite_diff_powell_fun(x,h);
% hessian of f3: 
hess_finite_diff_powell = @(x,h) hess_finite_diff_powell_fun(x,h);


% ========= ✅ Initialization =========
n = 1:dim; 
x0_powell = zeros(dim, 1); 
x0_powell(mod(n,4) == 1) = 3;   
x0_powell(mod(n,4) == 2) = -1; 
x0_powell(mod(n,4) == 3) = 0;  
x0_powell(mod(n,4) == 0) = 1;  
x3_opt_powell = zeros(dim,1);

% 
% % ============================== 🌀Gradient Method ===============================
% % it use the gradient: I use a flag to use the same function without create another one
% flag_finite_diff = 0;
% h = 0.1;
% tic
% %figure;
% [f_new, x_k, k, rate] = Modified_Newton_Method(h, f3_powell, grad_powell, hess_powell, ...
%                                                       gradf_finite_diff_powell, hess_finite_diff_powell, x0_powell , ...
%                                                       flag_finite_diff, kmax);
% disp(rate)
% disp(k)
% disp(norm(x_k - x3_opt_powell))
% %hold on
% %plot(1:size(trajectory,1), trajectory(:,1), '-o', 'Color', [0.7 0 0], 'LineWidth', 3, 'DisplayName', 'x_1 trajectory')
% 



% ============================== 🌀Finite Difference Method ===============================
% it use the finite differences:
flag_finite_diff = 2;
rate = [];
%figure; 
h_vec = 10.^[-2, -4, -6, -8, -10, -12];

% for i = 1:length(h_vec)
%     disp('h value')
%     disp(h_vec(i))
%     tic
%     [f_new_diff, x_k_diff, k, rate(i)] = Modified_Newton_Method(h_vec(i), f3_powell, grad_powell, hess_powell, ...
%                                                               gradf_finite_diff_powell, hess_finite_diff_powell, ...
%                                                               x0_powell , ...
%                                                               flag_finite_diff, kmax);
% end


% ============================== 🌀🌀Fix h_vec(i) and calculate the rate for each random_point🌀🌀 ===============================

% we fix the h and value the convergence rate for each random point: 
% if we set flag_finite_diff = 2 --> it's equal to the finite difference
% but with h variable
flag_finite_diff = 0;
%h_vec = 10.^[-2, -4, -6, -8, -10, -12];
h_vec = [0]; % for exact gradient
num_random_points = 10;

final_rates = zeros(1, length(h_vec));  % Array per i valori medi per ogni h

for j = 1:length(h_vec)
    
    current_rates = zeros(1, num_random_points);
    current_iters = zeros(1, num_random_points);
    current_errors = zeros(1, num_random_points);
    for i = 1:num_random_points
        disp('random point:')
        disp(i)
        % Generazione punto casuale
        random_point = (rand(length(x0_powell), 1) * 2 - 1) + x0_powell;
        
        % Metodo di Newton modificato
        [f_new, x_k, k, current_rates(i)] = Modified_Newton_Method( ...
            h_vec(j), f3_powell, grad_powell, hess_powell, ...
            gradf_finite_diff_powell, hess_finite_diff_powell, ...
            random_point, flag_finite_diff, kmax);
        
        % Calcolo errore rispetto alla soluzione ottima
        disp(current_rates(i))
        disp(k)
        disp(norm(x_k - x3_opt_powell))
    end
    %final_rates(j) = mean(current_rates(~isnan(current_rates)));
end

Plot_Convergence_Modified_Newton_Method(final_rates);
%%
% ================================= 🌀Function Definition =================================
% ======== ✔️ Gradient =========
function g = grad_powell_fun(x)
    n = length(x);
    g = sparse(n,1); 

    g(1) = 40 * x(1)^3 + 2 * x(1) + 20 * x(2) - 120 * x(1)^2 * x(4) + 120 * x(1) * x(4)^2 - 40 * x(4)^3; 
    g(2) = 20 * x(1) + 200 * x(2) + 4 * x(2)^3 - 24 * x(2)^2 * x(3) + 48 * x(2) * x(3)^2 - 32 * x(3)^3; 
 
    idx_odd = 3:2:n-3;

    g(idx_odd) = 12 * x(idx_odd) + 10 * x(idx_odd-1) - 8 * x(idx_odd-1).^3 + 48 * x(idx_odd-1).^2 .* x(idx_odd) ...
        - 96 * x(idx_odd-1) .* x(idx_odd).^2 + 104 * x(idx_odd).^3 - 120 * x(idx_odd).^2 .* x(idx_odd+3) + 120 * x(idx_odd) .* x(idx_odd+3).^2 ...
        - 40 * x(idx_odd+3).^3; 

    g(idx_odd+1) = 10 * x(idx_odd) + 210 * x(idx_odd+1) - 40 * x(idx_odd-2).^3 + ...
        120 * x(idx_odd-2).^2 .* x(idx_odd+1) - 120 * x(idx_odd-2) .* x(idx_odd+1).^2 + ...
        44 * x(idx_odd+1).^3 - 24 * x(idx_odd+1).^2 .* x(idx_odd+2) + 48 * x(idx_odd+1) .* x(idx_odd+2).^2 - 32 * x(idx_odd+2).^3; 
    

    g(n-1) = 10 * x(n-1) - 10 * x(n) - 8 * x(n-2)^3 + 48 * x(n-2)^2 * x(n-1) - 96 * x(n-2) * x(n-1)^2 + 64 * x(n-1)^3; 
    g(n) = - 10 * x(n-1) + 10 * x(n) - 40 * x(n-3)^3 + 120 * x(n-3)^2 * x(n) - 120 * x(n-3) * x(n)^2 + 40 * x(n)^3;
end



% ======== ✔️ Hessian =========
function H = hess_powell_fun(x)
    n = length(x);
     
    % Pre-allocate vectors for diagonals
    main_diag = sparse(n,1);
    sup_diag1 = sparse(n,1); % sup-diagonal +1
    sup_diag3 = sparse(n,1); % sup-diagonal +3

    % Diagonal elements
    main_diag(1) = 120 * x(1)^2 + 2 - 240 * x(1) * x(4) + 120 * x(4)^2; 
    main_diag(2) = 200 - 48 * x(2) * x(3) + 48 * x(3)^2 + 12 * x(2)^2; 
    main_diag(n-1) = 10 + 48 * x(n-2)^2 - 192 * x(n-2) * x(n-1) + 192 * x(n-1)^2; 
    main_diag(n) = 10 + 120 * x(n-3)^2 - 240 * x(n-3) * x(n) + 120 * x(n)^2;  
    
    % --- Special elements --- %
    sup_diag1(2) = 20; 
    sup_diag3(4) = -120 * x(1)^2 + 240 * x(1) * x(4) - 120 * x(4)^2;
    sup_diag1(3) = -24 * x(2)^2 + 96 * x(2) * x(3) - 96 * x(3)^2;  
    sup_diag1(n) = -10;

    % --- odd i = 3,5,...,n-3 --- %
    idx_odd = 3:2:n-3;
    main_diag(idx_odd) = 12 + 48 * x(idx_odd-1).^2 - 192 * x(idx_odd-1) .* x(idx_odd) + 312 * x(idx_odd).^2 - 240 * x(idx_odd) .* x(idx_odd+3) + 120 * x(idx_odd+3).^2;
    sup_diag1(idx_odd+1) = 10;
    sup_diag3(idx_odd+3) = -120 * x(idx_odd).^2 + 240 * x(idx_odd) .* x(idx_odd+3) - 120 * x(idx_odd+3).^2; 
    
    % --- even i = 4,6,...,n-2 --- %
    main_diag(idx_odd+1) = 210 + 120 * x(idx_odd-2).^2 - 240 * x(idx_odd-2) .* x(idx_odd+1) + 132 * x(idx_odd+1).^2 - 48 * x(idx_odd+1) .* x(idx_odd+2) + 48 * x(idx_odd+2).^2;
    sup_diag1(idx_odd+2) = -24 * x(idx_odd+1).^2 + 96 * x(idx_odd+1) .* x(idx_odd+2) - 96 * x(idx_odd+2).^2;
    sup_diag1(n-1) = -24 * x(n-2)^2 + 96 * x(n-2) * x(n-1) - 96 * x(n-1)^2; 
    
    sub_diag1 = [sup_diag1(2:n); 0];
    sub_diag3 = [sup_diag3(4:n); zeros(3,1)];
     
    % Final construction of the sparse hessian matrix
    H = spdiags([sub_diag3, sub_diag1, main_diag, sup_diag1, sup_diag3], ...
                [-3, -1, 0, 1, 3], n, n);
end





% ======== ✔️ Gradient with Finite Differences =========
function g = gradf_finite_diff_powell_fun(x,h)
    n = length(x);
    g = sparse(n,1);
    g(1) = 40 * x(1)^3 + 2 * x(1) + 20 * x(2) - 120 * x(1)^2 * x(4) + 120 * x(1) * x(4)^2 - 40 * x(4)^3 + 40 * h(1)^2 * x(1);
    g(2) = 20 * x(1) + 200 * x(2) + 4 * x(2)^3 - 24 * x(2)^2 * x(3) + 48 * x(2) * x(3)^2 - 32 * x(3)^3 - 8 * h(2)^2 * x(3); 
    
    idx_odd = 3:2:n-3;
    
    % elements 3:2:n-3
    g(idx_odd) = 12 * x(idx_odd) + 10 * x(idx_odd+1) - 8 * x(idx_odd-1).^3 + 48 * x(idx_odd-1).^2 .* x(idx_odd) - ...
        96 * x(idx_odd-1) .* x(idx_odd).^2 + 104 * x(idx_odd).^3 - 120 * x(idx_odd).^2 .* x(idx_odd+3) + 120 * x(idx_odd) .* x(idx_odd+3).^2 - ...
        40 * x(idx_odd+3).^3 + 104 * h(idx_odd).^2 .* x(idx_odd) - 40 * h(idx_odd).^2 .* x(idx_odd+2); 

    % elements 4:2:n-2
    g(idx_odd+1) = 10 * x(idx_odd) + 210 * x(idx_odd+1) - 40 * x(idx_odd-2).^3 + ...
        120 * x(idx_odd-2).^2 .* x(idx_odd+1) - 120 * x(idx_odd-2) .* x(idx_odd+1).^2 + ...
        44 * x(idx_odd+1).^3 - 24 * x(idx_odd+1).^2 .* x(idx_odd+2) + 48 * x(idx_odd+1) .* x(idx_odd+2).^2 - 32 * x(idx_odd+2).^3 + ...
        - 40 * h(idx_odd+1).^2 .* x(idx_odd-2) + 40 * h(idx_odd+1).^2 .* x(idx_odd+1) - 16 * h(idx_odd+1).^2 .* x(idx_odd+2); 

    g(n-1) =  10 * x(n-1) - 10 * x(n) - 8 * x(n-2)^3 + 48 * x(n-2)^2 * x(n-1) - 96 * x(n-2) * x(n-1)^2 + 64 * x(n-1)^3 + 64 * h(n-1)^2 * x(n-1);
    g(n) = - 10 * x(n-1) + 10 * x(n) - 40 * x(n-3)^3 + 120 * x(n-3)^2 * x(n) - 120 * x(n-3) * x(n)^2 + 40 * x(n)^3 - 40 * h(n)^2 * x(n-3) + 40 * h(n)^2 * x(n);

end


% ======== ✔️ Hessian with Finite Differences =========
function H = hess_finite_diff_powell_fun(x, h)
    n = length(x);
     
    % Pre-allocate vectors for diagonals
    main_diag = sparse(n,1);
    sup_diag1 = sparse(n,1); % sup-diagonal +1
    sup_diag3 = sparse(n,1); % sup-diagonal +3

    % Diagonal elements
    main_diag(1) = 120 * x(1)^2 + 2 - 240 * x(1) * x(4) + 120 * x(4)^2 + 20 * h(1)^2; 
    main_diag(2) = 200 - 48 * x(2) * x(3) + 48 * x(3)^2 + 12 * x(2)^2 + 2 * h(2)^2; 
    main_diag(n-1) = 10 + 48 * x(n-2)^2 - 192 * x(n-2) * x(n-1) + 192 * x(n-1)^2 + 2 * h(n-1)^2; 
    main_diag(n) = 10 + 120 * x(n-3)^2 - 240 * x(n-3) * x(n) + 120 * x(n)^2 + 20 * h(n)^2;  
    
    % --- Special elements --- %
    sup_diag1(2) = 20; 
    sup_diag3(4) = -120 * x(1)^2 + 240 * x(1) * x(4) - 120 * x(4)^2 - 20 * h(4)^2;
    sup_diag1(3) = -24 * x(2)^2 + 96 * x(2) * x(3) - 96 * x(3)^2 -16 * h(3)^2 - 48 * h(3) * x(3) + 24 * h(2) * x(2);  
    sup_diag1(n) = -10;

    % --- odd i = 3,5,...,n-3 --- %
    idx_odd = 3:2:n-3;
    main_diag(idx_odd) = 12 + 48 * x(idx_odd-1).^2 - 192 * x(idx_odd-1) .* x(idx_odd) + 312 * x(idx_odd).^2 - 240 * x(idx_odd) .* x(idx_odd+3) + 120 * x(idx_odd+3).^2 + 22 * h(idx_odd).^2;
    sup_diag1(idx_odd+1) = 10;
    sup_diag3(idx_odd+3) = -120 * x(idx_odd).^2 + 240 * x(idx_odd) .* x(idx_odd+3) - 120 * x(idx_odd+3).^2 - 20 * h(idx_odd+3).^2; 
    
    % --- even i = 4,6,...,n-2 --- %
    main_diag(idx_odd+1) = 210 + 120 * x(idx_odd-2).^2 - 240 * x(idx_odd-2) .* x(idx_odd+1) + 132 * x(idx_odd+1).^2 - 48 * x(idx_odd+1) .* x(idx_odd+2) + 48 * x(idx_odd+2).^2 + 22 * h(idx_odd+1).^2;
    sup_diag1(idx_odd+2) = -24 * x(idx_odd+1).^2 + 96 * x(idx_odd+1) .* x(idx_odd+2) - 96 * x(idx_odd+2).^2 ...
                       - 48 * h(idx_odd+2) .* x(idx_odd+2) + 24 * h(idx_odd+1) .* x(idx_odd+1) - 16 * h(idx_odd+2).^2;
    sup_diag1(n-1) = -24 * x(n-2)^2 + 96 * x(n-2) * x(n-1) - 96 * x(n-1)^2 - 16 * h(n-1)^2 - 48 * h(n-1) * x(n-1) + 24 * h(n-2) * x(n-2); 
    
    sub_diag1 = [sup_diag1(2:n); 0];
    sub_diag3 = [sup_diag3(4:n); zeros(3,1)];
     
    % Final construction of the sparse hessian matrix
    H = spdiags([sub_diag3, sub_diag1, main_diag, sup_diag1, sup_diag3], ...
                [-3, -1, 0, 1, 3], n, n);
end


