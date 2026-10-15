blockNames = {'antenna', 'feedline', 'LNA', 'RF filter', 'IF/receiver amplifier'};

signals = [-92, -2.5, 18, -3, 24];
n = length(signals);
%signalStage calculates power through each stage
[Pout] = signalStage(signals, n);

% creating table
signalTable = table(blockNames(:), signals(:), [signals(1); zeros(n - 1, 1)], Pout(:), ...
    'VariableNames', {'Block', 'Gain/Loss', 'Input Power', 'Output Power'});

%creating plot, xticks and xtick labels to put characters in x axis
figure;
plot(1:n, Pout);
xticks(1:n);
xticklabels(blockNames);
xlabel('Block');
ylabel('Signal Power (dBs)');
title('Signal Power Versus Stage Number');
display(signalTable);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%recreating experiment with scenario to of LNA at 12 dB
signals = [-92, -2.5, 12, -3, 24];
n = length(signals);
[Pout] = signalStage(signals, n);

signalTable2 = table(blockNames(:), signals(:), [signals(1); zeros(n - 1, 1)], Pout(:), ...
    'VariableNames', {'Block', 'Gain/Loss', 'Input Power', 'Output Power'});

figure;
plot(1:n, Pout);
xticks(1:n);
xticklabels(blockNames);
xlabel('Block');
ylabel('Signal Power (dBs)');
title('Signal Power Versus Stage Number with Reduced LNA');
display(signalTable2);

%Reducing LNA to 12 dB seemed to reduce the power output at 
%each step past the LNA stage linearly by 6 dB when compared to the 18 dB
% LNA. The stages before are 
%unaffected. This is something that is predictable, as power in dB is 
%additive.