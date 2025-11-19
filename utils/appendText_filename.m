function newfilename = appendText_filename(oldfilename, condition)
  [path, filename, ext] = fileparts(oldfilename);
  if strcmp(condition, 'both')
    text = '_fadeBoth_pan30';
  elseif strcmp(condition, 'left')
    text = '_fadeRight_pan30';
  elseif strcmp(condition, 'right')
    text = '_fadeLeft_pan30';
  else
    error('Invalid condition name!');
  end
  newfilename = [path, filename, text, ext];
end