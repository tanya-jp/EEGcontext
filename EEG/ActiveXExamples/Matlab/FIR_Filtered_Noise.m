% This circuit and program generates FIR filtered noise
close all; clear all; clc;

TDT = TDTRP('C:\TDT\ActiveX\ActXExamples\RP_files\FIR_Filtered_Noise.rcx', 'RZ6');

% Cycles through the three FIR filters.
for i = 1:3
    % Loads one set of filter coefficients to an FIR.
    TDT.RP.SendParTable('FIRfilts', i); 
    pause(2);
end

% Stop playing
TDT.halt;
