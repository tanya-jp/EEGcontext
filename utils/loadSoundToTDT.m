function isLoaded = loadSoundToTDT(TDT, wav_orig, Fs_orig, Fs_tdt, aInfo)
  wav = resample(wav_orig, Fs_tdt, Fs_orig)';
  wav_left = wav(1, :);
  wav_right = wav(2, :);
  a = TDT.write('wav_data_left', wav_left);
  b = TDT.write('wav_data_right', wav_right);
  c = TDT.write('trigHigh_lenms', aInfo.Duration*1000);
  d = TDT.write('trigLow_lenms', 1);
  isLoaded = a&b&c&d;
end