function pahandle = openPTBHandle(Fs, n_chan)
  % Open the  audio device, with default mode [] (==Only playback),
  % and a required latencyclass of zero 0 == no low-latency mode, as well as
  % a frequency of freq and nrchannels sound channels.
  % This returns a handle to the audio device:
  try
    % Try with the 'freq'uency we wanted:
    pahandle = PsychPortAudio('Open', [], [], 0, Fs, n_chan);
  catch
    % Failed. Retry with default frequency as suggested by device:
    fprintf('\nCould not open device at wanted playback frequency of %i Hz. Will retry with device default frequency.\n', Fs);
    fprintf('Sound may sound a bit out of tune, ...\n\n');

    psychlasterror('reset');
    pahandle = PsychPortAudio('Open', [], [], 0, [], n_chan);
  end
end