function [Pout] = signalStage(signals, n)
%takes power in and signals, iterates through signal gain/loss to
%calculate power out

%initializing Pout
Pout = zeros(1, n);
Pout(1) = signals(1);

%iterating through the block stages to calculate power at each stage.
for i = 2:n
    Pout(i) = Pout(i - 1) + signals(i);
end
