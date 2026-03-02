function Plot_Convergence_Nelder_Mead(final_rates)
% ====== BAR PLOT ======
figure;
% azzurro per il tempo
%bar(1:length(final_rates), final_rates, 'FaceColor', [0.2 0.6 0.8]);
% verde per le iterazioni
bar(1:length(final_rates), final_rates, 'FaceColor', [0 0.8 0.2]);

hold on;
%yline(mean(final_rates, 'omitnan'), '--r', 'LineWidth', 2, 'Label', 'Avg Conv. Rate'); % Linea media in rosso
yline(mean(final_rates, 'omitnan'), '--r', 'LineWidth', 2, 'Label', 'Avg Iterations'); % Linea media in rosso
%yline(mean(final_rates, 'omitnan'), '--r', 'LineWidth', 2, 'Label', 'Avg Time'); % Linea media in rosso

%xlabel('Initial Point', 'FontSize', 14);
xlabel('Number of Point', 'FontSize', 14);

%ylabel('Convergence Rate', 'FontSize', 14);
ylabel('Number of Iterations', 'FontSize', 14);
%ylabel('Time for Convergence (s)', 'FontSize', 14);

%title('Experimental Convergence Rate per Initial Point', 'FontSize', 16);
title('Number of Iterations for 10 Random Points', 'FontSize', 16);
%title('Time for Convergence of 10 Random Points', 'FontSize', 16);

grid on;
xticks(1:10);
hold off;

end