% This circuit and program generates band-limited noise using a ParaCoef
% The user can set the center frequency, bandwidth, and gain of the filter
% and the amplitude of the noise. 
% It checks for clipping (> +/-10 volts).

close all; clear all; clc;

TDT = TDTRP('C:\TDT\ActiveX\ActXExamples\RP_files\Band_Limited_Noise.rcx', 'RZ6'); % Loads a circuit

while 1
    % User gives information about the center frequency, Bandwidth, gain of filter, and amplitude of noise
    freq = input('Enter the center frequency for the filter: ');
    gain = input('Enter the dB gain for the filter: ');
    bandwidth = input('Enter the bandwidth for the filter: ');
    amp = input('Enter the intensity for the noise: ');
    if ~isnumeric([freq gain bandwidth amp])
        fprintf('\nError: Inputs must be numbers.  Try again\n');
    else
        break
    end
end

% Sets the initial settings for the filter coefficients and the noise
TDT.write('Gain', gain); % Gain of band limited filter
TDT.write('Freq', freq); % CenterFrequency
TDT.write('BW', bandwidth); % Bandwidth of filter
TDT.write('Amp', amp); % Amplitude of the Gaussian Noise
TDT.trg(1); % Enables the coefficient generator

a = 0;
while 1
    clip = TDT.read('Clip'); % Checks to see if signal is clipped (top light on panel is on while clipping occurs)
    if clip == 1
        disp('Gain of filter or noise intensity is too high');
        a = input('Type 1 to change filter Gain, 2 for Amp, 3 for Both:' ); % Queries user for what they want changed
    end
    if bitand(a, 1) == 1
        gain = input('Enter Gain value:' );
        TDT.write('Gain', gain); % Alters coefficient Gain
    end
    if bitand(a, 2) == 1
        amp = input('Enter Amplitude value:' );
        TDT.write('Amp', amp); % Alters noise amplitude
    end
    TDT.trg(1); % Enables the coefficient generator
    quit = input('Continue testing? 1 for yes, 2 for No: ');
    if quit ~= 1
        break
    end
end

TDT.halt;