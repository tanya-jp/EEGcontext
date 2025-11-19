function isLoaded = loadMonoSoundToTDT(TDT, wav_orig, Fs_orig, Fs_tdt)
  wav = resample(wav_orig, Fs_tdt, Fs_orig)';
  sz = length(wav);
  
  TDT.write('dur',length(wav));

  a = TDT.write('wav_data_left', wav);
  b = TDT.write('wav_data_right', wav);
  isLoaded = a&b;

  % Start playing
  TDT.trg(1);
  
  % wait until done playing A
  curindex = TDT.read('index');
  while(curindex < sz)
    % disp(curindex);
    curindex = TDT.read('index');
    pause(.5);
  end

  while TDT.read('playback') > 0
    pause(0.05);
  end
  
  % stop playing
  TDT.halt;

end