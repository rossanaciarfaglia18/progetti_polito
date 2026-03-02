function Plot_Convergence_Modified_Newton_Method(final_rates)
% ====== 📊BAR PLOT ======
figure;
bar(1:length(final_rates), final_rates, 'FaceColor', [0.2 0.6 0.8]);
hold on;
yline(mean(final_rates, 'omitnan'), '--r', 'LineWidth', 2, 'Label', 'Avg Conv. Rate'); % Linea media in rosso
xlabel('Initial Point', 'FontSize', 14);
ylabel('Convergence Rate', 'FontSize', 14);
title('Experimental Convergence Rate per Initial Point', 'FontSize', 16);
grid on;
xticks(1:10);
hold off;

end