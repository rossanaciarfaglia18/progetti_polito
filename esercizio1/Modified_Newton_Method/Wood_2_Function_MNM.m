%% Wood function per dim = 10^3, 10^4, 10^5 %%
clc
clear all
close all
rng(min(343341, 345926)); 
dim = 10^3;
kmax = 2000; 
disp("dimension:")
disp(dim)

% ============================== 🌀Initialization ===============================
% =============▶️ Wood function =============
f2_wood = @(x) sum( ...
    100*(x(1:2:end-3).^2 - x(2:2:end-2)).^2 + (x(1:2:end-3) - 1).^2 + ...
     90*(x(3:2:end-1).^2 - x(4:2:end)).^2 + (x(3:2:end-1) - 1).^2 + ...
     10*(x(2:2:end-2) + x(4:2:end) - 2).^2 + ...
     (x(2:2:end-2) - x(4:2:end)).^2 / 10 ...
);


% ========= ✅ GRADIENT =========
% gradient of the function
grad_wood = @(x) grad_wood_fun(x);
% hessian of the function
hess_wood = @(x) hess_wood_fun(x);


% ========= ✅ FINITE DIFFERENCES =========
% Implementation of centered finite differences approximation for the gradient of f2 and
gradf_finite_diff_wood = @(x,h) gradf_finite_diff_wood_fun(x,h);
% hessian of f3: 
hess_finite_diff_wood = @(x,h) hess_finite_diff_wood_fun(x, h);


% ========= ✅ Initialization =========
n = 1:dim; 
x0_wood = zeros(dim,1); 
x0_wood(mod(n,2) == 1 & n <= 4) = -3;
x0_wood(mod(n,2) == 1 & n > 4) = -2; 
x0_wood(mod(n,2) == 0 & n <= 4) = -1;
x0_wood(mod(n,2) == 0 & n > 4) = 0;  
x2_opt_wood = ones(dim,1);

% % ============================== 🌀Gradient Method ===============================
% % it use the gradient: I use a flag to use the same function without create another one
% flag_finite_diff = 0;
% figure;
% h = 0.1;
% tic
% [f_new, x_k, k, rate, trajectory] = Modified_Newton_Method(h, f2_wood, grad_wood, hess_wood, ...
%                                                      gradf_finite_diff_wood, hess_finite_diff_wood, ...
%                                                      x0_wood, flag_finite_diff, kmax);
% hold on
% plot(300:size(trajectory,1), trajectory(300:end,1), '-o', 'Color', [0.7 0 0], 'LineWidth', 2, 'DisplayName', 'x_1 trajectory')

% ============================== 🌀Finite Difference Method ===============================
% it use the finite differences:
% flag_finite_diff = 0;
% rate = [];
% h_vec = 10.^[-2, -4, -6, -8, -10, -12];
% 
% for i = 1:length(h_vec)
%     disp('value of h:')
%     disp(h_vec(i))
%     tic
%     [f_new_diff, x_k_diff, k, rate(i)] = Modified_Newton_Method(h_vec(i), f2_wood, grad_wood, hess_wood, ...
%                                                                 gradf_finite_diff_wood, hess_finite_diff_wood,...
%                                                                 x0_wood, flag_finite_diff, kmax);
%     disp(norm(x_k_diff(:) - x2_opt_wood(:)))
%     disp(k)
%     disp(rate(i))
% end
% 

% ============================== 🌀🌀Fix h_vec(i) and calculate the rate for each random_point🌀🌀 ===============================
% we fix the h and value the convergence rate for each random point: 
% if we set flag_finite_diff = 2 --> it's equal to the finite difference
% but with h variable
flag_finite_diff = 0;
%h_vec = 10.^[-2, -4, -6, -8, -10, -12];
h_vec = [0];
% for each 10 values, we cicle for each h_vec(i) and save the value of the last x_k
% Ciclo per generare 10 punti casuali
final_rates = zeros(1, length(h_vec));  % Array per i valori medi per ogni h
current_rates = zeros(1, 10); 
for j = 1:length(h_vec)
    disp('value of h')
    disp(h_vec(j))
    current_rates = zeros(1, 10);  % Array temporaneo per i 10 punti casuali
    for i = 1:10
        % Generation of random points
        random_point = (rand(length(x0_wood), 1) * 2 - 1) + x0_wood;
        fprintf('Random point numero: %d\n', i);
        tic
        % Modified Newton Method
        [f_new_diff, x_k_diff, k, current_rates(i)] = Modified_Newton_Method(h_vec(j), f2_wood, grad_wood, ...
                                                                             hess_wood, gradf_finite_diff_wood, hess_finite_diff_wood,...
                                                                             x0_wood , flag_finite_diff, kmax);
        disp(norm(x_k_diff(:) - x2_opt_wood(:)))
        disp(k)
        disp(current_rates(i))
    end

    %final_rates(j) = mean(current_rates(~isnan(current_rates)));
end

% ================================= 🌀Function Definition =================================
% ======== ✔️ Gradient =========
function g = grad_wood_fun(x)
    n = length(x);
    g = sparse(n,1); 

    g(1) = 400 * x(1)^3 - 400 * x(1) * x(2) + 2 * x(1) - 2;
    g(2) = -200 * x(1)^2 + (1101/5) * x(2) + (99/5) * x(4) - 40;
 
    g(4:2:n-2) = (99/5) * x(2:2:n-4) - 380 * x(3:2:n-3).^2 + (2102/5) * x(4:2:n-2) + (99/5) * x(6:2:n) - 80;
    
    g(3:2:n-3) = 760 * x(3:2:n-3).^3 + 4 * x(3:2:n-3) - 760 * x(3:2:n-3) .* x(4:2:n-2) - 4;

    g(n-1) = 360 * x(n-1)^3 - 360 * x(n-1) * x(n) + 2 * x(n-1) - 2;
    g(n) = (99/5) * x(n-2) - 180 * x(n-1)^2 + (1001/5) * x(n) - 40;
end



function H = hess_wood_fun(x)
    n = length(x);

    % Initialization of diagonals
    main_diag = zeros(n, 1);
    sub_diag1 = zeros(n, 1);  % sotto diagonale -1
    sup_diag1 = zeros(n, 1);  % sopra diagonale +1
    sub_diag2 = zeros(n, 1);  % sotto diagonale -2
    sup_diag2 = zeros(n, 1);  % sopra diagonale +2

    % Boundary elements
    main_diag(1) = 1200 * x(1)^2 - 400 * x(2) + 2;
    sup_diag1(1) = -400 * x(1);

    main_diag(2) = 1101 / 5;
    sub_diag1(2) = -400 * x(1);
    sup_diag2(2) = 99 / 5;

    main_diag(n-1) = 1080 * x(n-1)^2 - 360 * x(n) + 2;
    sup_diag1(n-1) = -360 * x(n-1);

    main_diag(n) = 1001 / 5;
    sub_diag1(n) = -360 * x(n-1);
    sub_diag2(n) = 99 / 5;

    % Loop for odd index (i = 3,5,...,n-3)
    odd_idx = 3:2:n-3;
    main_diag(odd_idx) = 2280 * x(odd_idx).^2 + 4 - 760 * x(odd_idx + 1);
    sup_diag1(odd_idx) = -760 * x(odd_idx);

    % Loop for even index (i = 4,6,...,n-2)
    even_idx = 4:2:n-2;
    sub_diag2(even_idx) = 99 / 5;
    sub_diag1(even_idx) = -760 * x(even_idx - 1);
    main_diag(even_idx) = 2102 / 5;
    sup_diag2(even_idx) = 99 / 5;

    % Sparse Matrix
    H = spdiags([sub_diag2, sub_diag1, main_diag, sup_diag1, sup_diag2], ...
                [-2, -1, 0, 1, 2], n, n);
end














% ======== ✔️ Gradient with Finite Differences =========  

function g =  gradf_finite_diff_wood_fun(x, h)
    n = length(x);
    g = zeros(n, 1);  % dense più veloce per vettori gradiente

    % === Estremi ===
    g(1) = 400 * x(1)^3 - 400 * x(1) * x(2) + 2 * x(1) - 2 + 400 * h(1)^2 * x(1);
    g(2) = -200 * x(1)^2 + (1101/5) * x(2) + (99/5) * x(4) - 40;

    g(n-1) = 360 * x(n-1)^3 - 360 * x(n-1) * x(n) + 2 * x(n-1) - 2 + 180 * h(n-1) * x(n-1)^2;
    g(n)   = (99/5) * x(n-2) - 180 * x(n-1)^2 + (1001/5) * x(n) - 40;

    % === Indici centrali ===
    idx_odd = 3:2:n-3;     % odd indices (3,5,...)
    idx_even = 4:2:n-2;    % even indices (4,6,...)

    x_odd = x(idx_odd);
    x_even = x(idx_even);
    h_odd = h(idx_odd);

    g(idx_odd) = 760 * x_odd.^3 + 4 * x_odd - 760 * x_odd .* x(idx_odd+1) - 4 + 760 * h_odd .* x_odd;
    
    g(idx_even) = (99/5) * x(idx_even - 2) - 380 * x(idx_even - 1).^2 + ...
                  (2102/5) * x_even + (99/5) * x(idx_even + 2) - 80;
end

function H = hess_finite_diff_wood_fun(x, h)
    n = length(x);

    % Initialization of the diagonals
    main_diag = zeros(n, 1);
    sub_diag1 = zeros(n, 1);  % sotto diagonale -1
    sup_diag1 = zeros(n, 1);  % sopra diagonale +1
    sub_diag2 = zeros(n, 1);  % sotto diagonale -2
    sup_diag2 = zeros(n, 1);  % sopra diagonale +2

    main_diag(1) = 1200 * x(1)^2 - 400 * x(2) + 2 + 200 * h(1)^2;
    sup_diag1(1) = -400 * x(1) - 200 * h(1);

    main_diag(2) = 1101/5;
    sub_diag1(2) = -400 * x(1) - 200 * h(2);
    sup_diag2(2) = 99/5;

    main_diag(n-1) = 1080 * x(n-1)^2 - 360 * x(n) + 2 + 180 * h(n-1)^2;
    sup_diag1(n-1) = -360 * x(n-1) - 180 * h(n-1);

    main_diag(n) = 1001/5;
    sub_diag1(n) = -360 * x(n-1);
    sub_diag2(n) = 99/5;

    % --- Loop for odd index (i = 3:2:n-3) ---
    odd_idx = 3:2:n-3;
    main_diag(odd_idx) = 2280 * x(odd_idx).^2 + 4 - 760 * x(odd_idx + 1) + 380 * h(odd_idx).^2;
    sup_diag1(odd_idx) = -760 * x(odd_idx) - 380 * h(odd_idx);

    % --- Loop for even index (i = 4:2:n-2) ---
    even_idx = 4:2:n-2;
    sub_diag2(even_idx) = 99/5;
    sub_diag1(even_idx) = -760 * x(even_idx - 1) - 380 * h(even_idx);
    main_diag(even_idx) = 2102/5;
    sup_diag2(even_idx) = 99/5;

    % sparse matrix
    H = spdiags([sub_diag2, sub_diag1, main_diag, sup_diag1, sup_diag2], ...
                [-2, -1, 0, 1, 2], n, n);
end


