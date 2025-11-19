function files_cell = getWavFilenames(filedir)
%% Gets wave files under a directory.
% returns a char cell of .wav filenames under the directory `dir`
% dir should be a char vector or a string

dir_contents = dir(filedir);

% Check for non-wav files and store the .wav files in a cell array
files_cell = {};
for i = 1:length(dir_contents)
  if ~dir_contents(i).isdir
    [~, ~, file_ext] = fileparts(dir_contents(i).name);
    if strcmpi(file_ext, '.wav')
      files_cell{end+1} = dir_contents(i).name;
    else
      error(['File ' dir_contents(i).name ' is not a .wav file.']);
    end
  end
end

% If we get here, all files are .wav files
disp('All files are .wav files!');

end