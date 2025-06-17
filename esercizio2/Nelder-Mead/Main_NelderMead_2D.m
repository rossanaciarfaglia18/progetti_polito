clc;
rng(min(343342, 345926));  % Imposta il seme per riproducibilità

n = 2;
f_vals = 1;

% Due punti iniziali
x_first = [1.2, 1.2];
x_second = [-1.2, 1];

% Palette colori estesa e contrastante (Matlab default + alcuni personalizzati)
colors = [0.0, 0.4470, 0.7410;     % blu
          0.8500, 0.3250, 0.0980;  % arancione
          0.4660, 0.6740, 0.1880;  % verde
          0.4940, 0.1840, 0.5560]; % viola

labels = {'Trajectory from [1.2, 1.2]', 'Trajectory from [-1.2, 1]'};

% Crea la figura per le traiettorie
figure(1); clf; hold on; grid on;
xlabel('x_1'); ylabel('x_2');
title('📍 Nelder-Mead Trajectories on Rosenbrock Function');
set(gca, 'FontSize', 14);

% Prepara figure per errori e valori funzione
figure(2); clf; hold on; grid on;
xlabel('Iteration Index');
ylabel('Error ‖x_k - x*‖');
title('📉 Convergence Error');
set(gca, 'FontSize', 14);

figure(3); clf; hold on; grid on;
xlabel('Iteration Index');
ylabel('Function Value');
title('📈 Function Value per Iteration');
set(gca, 'FontSize', 14);

% Loop sui due punti iniziali
for k = 1:2
    x0 = (k == 1) * x_first + (k == 2) * x_second;

    % Esegui l'algoritmo
    fprintf('--- Initial Point %d ---\n', k);
    tic
    [x_min, f_min, last_iter, rate, trajectory, error, f_best] = ...
        Method_Nelder_Mead_2D(n, x0, @f1, ones(n,1));
    disp(['Execution Time: ', num2str(toc), ' seconds']);
    disp(['Distance to Minimum: ', num2str(norm(x_min - ones(n,1)))]);
    disp(['Rate: ', num2str(rate)]);
    disp(['Iterations: ', num2str(last_iter)]);

    % === Traiettoria (figure 1) ===
    figure(1);
    plot(trajectory(:,1), trajectory(:,2), '-', ...
        'Color', colors(k,:), 'LineWidth', 3, ...
        'DisplayName', labels{k});
    
    % Punto iniziale
    plot(x0(1), x0(2), 'o', 'MarkerSize', 10, ...
        'MarkerFaceColor', colors(k,:), 'MarkerEdgeColor', 'k', ...
        'DisplayName', ['Start x_0 (', num2str(k), ')']);
    
    % Punto finale
    plot(x_min(1), x_min(2), 's', 'MarkerSize', 10, ...
        'MarkerFaceColor', colors(k,:), 'MarkerEdgeColor', 'k', ...
        'DisplayName', ['End x_{min} (', num2str(k), ')']);

    % === Errore (figure 2) ===
    figure(2);
    plot(1:length(error), error, '-o', ...
        'LineWidth', 2, 'MarkerSize', 5, ...
        'Color', colors(k,:), ...
        'DisplayName', ['Error (start ', num2str(k), ')']);

    % === Valori della funzione (figure 3) ===
    figure(3);
    plot(1:length(f_best), f_best, '--s', ...
        'LineWidth', 2, 'MarkerSize', 5, ...
        'Color', colors(k,:), ...
        'DisplayName', ['f(x) (start ', num2str(k), ')']);
end

% Mostra le legende solo alla fine
figure(1); legend('Location', 'best');
figure(2); legend('Location', 'northeast');
figure(3); legend('Location', 'northeast');

% ========================📌 Funzione Obiettivo ===========================
function S = f1(x)
    S = sum(100 * (x(1:end-1).^2 - x(2:end)).^2 + (x(1:end-1) - 1).^2);
end
