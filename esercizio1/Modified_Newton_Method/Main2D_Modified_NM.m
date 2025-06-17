clear; clc;
rng(min(343341, 345926)); 

% === Parametri base ===
dim = 2;
kmax = 20;
epsilon_m = 1e-10;
flag_finite_diff = 0;
x_opt_rosenbrock = ones(dim, 1);
h_vals = 10.^(-2:-2:-12);
num_h = length(h_vals);

% === Funzione, gradiente e hessiana ===
f1_rosenbrock = @(x) sum(100*(x(1:end-1).^2 - x(2:end)).^2 + (x(1:end-1) - 1).^2);

grad_f1_rosenbrock = @(x,h) sparse([ ...
    2 * x(1) + 400 * x(1)^3 - 400 * x(1)*x(2) - 2; ...
    -200 * x(1:end-2).^2 + 202 * x(2:end-1) + 400 * x(2:end-1).^3 - 400 * x(2:end-1).*x(3:end) - 2; ...
    -200 * x(end - 1)^2 + 200 * x(end) ...
]);

hess_f1_ros = @(x,h) spdiags([ ...
    [-400*x(1:end-1); 0], ...
    [1200 * x(1)^2 - 400 * x(2) + 2; ...
     1200 * x(2:end-1).^2 - 400 * x(3:end) + 202; ...
     200], ...
    [0; -400*x(1:end-1)] ...
], [-1, 0, 1], length(x), length(x));

grad_f1_ros_finite_diff = grad_f1_rosenbrock;
hess_f1_ros_finite_diff = hess_f1_ros;

% === Punti iniziali ===
x0_list = {[1.2; 1.2], [-1.2; 1]};
colors = [0.0, 0.4470, 0.7410;
          0.8500, 0.3250, 0.0980];

iters_x1 = zeros(1, num_h);
iters_x2 = zeros(1, num_h);

% === Loop su tutti i valori di h ===
for i = 1:num_h
    h = h_vals(i);
    fprintf('------ Testing h = %.0e ------\n', h);

    % Primo punto iniziale
    x0 = x0_list{1};
    tic
    [~, xk, k1, rate1, ~, ~, ~] = Modified_Newton_Method(h, f1_rosenbrock, ...
        grad_f1_rosenbrock, hess_f1_ros, ...
        grad_f1_ros_finite_diff, hess_f1_ros_finite_diff, ...
        x0, flag_finite_diff, kmax);
    disp(toc)
    disp('')
    disp(rate1)
    disp('error')
    disp(norm(xk - ones(2,1)))
    iters_x1(i) = k1;

    % Secondo punto iniziale
    tic
    x0 = x0_list{2};
    [~, ~, k2, rate2, ~, ~, ~] = Modified_Newton_Method(h, f1_rosenbrock, ...
        grad_f1_rosenbrock, hess_f1_ros, ...
        grad_f1_ros_finite_diff, hess_f1_ros_finite_diff, ...
        x0, flag_finite_diff, kmax);
    disp(toc)
    disp('rate')
    disp(rate2)
    disp('error')
    disp(norm(xk - ones(2,1)))
    iters_x2(i) = k2;
end



% % === Istogramma a barre affiancate ===
% figure; clf; hold on; grid on;
% bar_data = [iters_x1; iters_x2]';  % righe: [x1, x2] per ogni h
% bar(h_vals, bar_data, 'grouped');
% set(gca, 'XScale', 'log', 'XDir', 'reverse');  % h decresce da sinistra a destra
% set(gca, 'FontSize', 14);
% xlabel('h');
% ylabel('Number of Iterations');
% title('📊 Iterations vs h in Modified Newton Method');
% legend({'Start at [1.2, 1.2]', 'Start at [-1.2, 1]'}, 'Location', 'northwest');
% 
% 
