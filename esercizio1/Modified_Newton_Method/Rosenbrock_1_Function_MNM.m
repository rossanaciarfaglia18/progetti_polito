% Chained Rosenbrok for dim = 10^3 %%
% this is the main of Ex 2 -- Modified Newton Method
clear all
clc
rng(min(343341, 345926));     
dim = 10^4;
kmax = 15000;

% ============================== 🌀Initialization ===============================
% =============▶️ Rosenbrock function =============
f1_rosenbrock = @(x) sum(100*(x(1:end-1).^2 - x(2:end)).^2 + (x(1:end-1) - 1).^2);


% ========= ✅ GRADIENT =========
grad_f1_rosenbrock = @(x,h) sparse([
    2 * x(1) + 400 * x(1)^3 - 400 * x(1)*x(2) - 2;
    -200 * x(1:end-2).^2 + 202 * x(2:end-1) + 400 * x(2:end-1).^3 - 400 * x(2:end-1).*x(3:end) - 2;
    -200 * x(end - 1)^2 + 200 * x(end) 
]);  


% Hessian matrix of the function
hess_f1_ros = @(x,h) spdiags([
    sparse([-400*x(1:end-1); 0]), ...
    sparse([1200 * x(1)^2 - 400 * x(2) + 2; ...
            202 + 1200 * x(2:end - 1).^2 - 400 * x(3:end); ...
            200]), ...
    sparse([0; -400*x(1:end-1)])
], [-1, 0, 1], length(x), length(x));


% ========= ✅ FINITE DIFFERENCES =========
% Implementation of centered finite differences approximation for the gradient of f1 and
% hessian of f1: 

grad_f1_ros_finite_diff = @(x,h) [ ...
    400*x(1)^3 + 400*h(1)^2*x(1) - 400*x(1)*x(2) + 2*x(1) - 2; ...
    -200*x(1:end-2).^2 + 202*x(2:end-1) + ...
    400*x(2:end-1).^3 + 400*(h(2:end-1).^2).*x(2:end-1) - ...
    400*x(2:end-1).*x(3:end) - 2; ...
    -200*x(end-1)^2 + 200*x(end) ...
];


hess_f1_ros_finite_diff = @(x, h) spdiags([
    [-400 * x(1:end-1) - 200 * h(1:end-1); 0], ...
    [1200 * x(1)^2 + 200 * h(1)^2 - 400 * x(2) + 2; ...
     1200 * x(2:end-1).^2 - 400 * x(3:end) + 200 * h(2:end-1).^2 + 202; ...
     200], ...
    [0; -400 * x(1:end-1) - 200 * h(1:end-1)]
], [-1, 0, 1], length(x), length(x));


% ========= ✅ Initialization =========
x0_rosenbrock = repmat([-1.2; 1.0], dim/2, 1); % because dim is even
x1_opt_rosenbrock = ones(1,dim); % the final real value to evaluate the error related to the method adopted


% % ============================== 🌀Gradient Method ===============================
% % We use a flag to use the same function (Modified_Newthon_Method) without create another one
% flag_finite_diff = 0;
% h = 1;
% figure;
% rate = 0;
% tic
% [f_new, x_k, k, rate, trajectory] = Modified_Newton_Method(h, f1_rosenbrock, grad_f1_rosenbrock, hess_f1_ros, ...
%                                                grad_f1_ros_finite_diff, hess_f1_ros_finite_diff, ...
%                                                x0_rosenbrock, flag_finite_diff, kmax);
% hold on
% plot(1000:size(trajectory,1), trajectory(1000:end, 1), '-o', 'Color', [0.7 0 0], 'LineWidth', 1, 'DisplayName', 'x_1 trajectory')




% ============================== 🌀Finite Difference Method ===============================
% it uses the finite differences:
% flag_finite_diff = 1;
% h_vec = 10.^[-2, -4, -6, -8, -10, -12];
% rate = [];
% for i = 1:length(h_vec)
%     disp('h_value:')
%     disp(h_vec(i))
%     tic
%     [f_new_diff, x_k_diff, k, rate(i)] = Modified_Newton_Method(h_vec(i), f1_rosenbrock, grad_f1_rosenbrock, hess_f1_ros, ...
%                                                                grad_f1_ros_finite_diff, hess_f1_ros_finite_diff,...
%                                                                x0_rosenbrock, flag_finite_diff, kmax);
%     disp(toc);
%     disp(rate(i));
%     disp(norm(x_k_diff(:) - ones(dim,1)));
%     disp(k);
% end

%%
% ============================== 🌀🌀Fix h_vec(i) and calculate the rate for each random_point🌀🌀 ===============================

% we fix the h and evaluate the convergence rate for each random point
% if we set flag_finite_diff = 2 --> it's equal to the finite difference with h_i = h * |x_i| 
% but with h variable
flag_finite_diff = 1;
%h_vec = 10.^[-2, -4, -6, -8, -10, -12];
h_vec = [0];
% Preallocate storage
final_rates = zeros(1, length(h_vec));  % Mean rate for each h
time_rates = zeros(1, length(h_vec));   % Mean time for each h

for j = 1:length(h_vec)
    current_rates = zeros(1, 10);  % Temporary array for 10 random points
    current_times = zeros(1, 10);  % Store times for averaging

    for i = 1:10
        disp('random point:')
        disp(i)
        % Generate random initial point near x0_rosenbrock
        random_point = (rand(length(x0_rosenbrock), 1) * 2 - 1) + x0_rosenbrock;
        
        % Time the method
        tic;
        [f_new_diff, x_k_diff, k, rate] = Modified_Newton_Method( ...
            h_vec(j), f1_rosenbrock, grad_f1_rosenbrock, ...
            hess_f1_ros, grad_f1_ros_finite_diff, hess_f1_ros_finite_diff, ...
            random_point, flag_finite_diff, kmax);
        elapsed_time = toc;

        % Compute error with respect to optimum
        error = norm(x_k_diff(:) - x1_opt_rosenbrock(:));

        % Save rate and time
        %current_rates(i) = rate;
        %current_times(i) = elapsed_time;
        disp(error)
        disp(rate)
        disp(toc)
        disp(k)
    end

    % Store mean values for this h
    %final_rates(j) = mean(current_rates(~isnan(current_rates)));
    %time_rates(j) = mean(current_times);
end

% Plot the final average convergence rates
Plot_Convergence_Modified_Newton_Method(final_rates);
