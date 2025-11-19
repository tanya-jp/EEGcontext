function [filename_left, filename_right] = getLeftRightOnlyFilename(stimfile_raw, stimtype)
  if stimtype == 'm'
    splitfilename = strsplit(stimfile_raw, {'_', '.'});
    section = splitfilename{1};
    left = erase(splitfilename{2}, 'left');
    right = erase(splitfilename{3}, 'right');
    ext = splitfilename{end};
    
    filename_left = [section '_' left '_loudnessMatched.' ext];
    filename_right = [section '_' right '_loudnessMatched.' ext];
  elseif stimtype == 's'
    splitfilename = strsplit(stimfile_raw, {'_', '.'});
    left = erase(splitfilename{1}, 'Left');
    right = erase(splitfilename{2}, 'Right');
    ext = splitfilename{end};

    left = insertBefore(insertBefore(left, 'ep', '_'), 'seg', '_');
    right = insertBefore(insertBefore(right, 'ep', '_'), 'seg', '_');
    
    filename_left = [left '_loudnessMatched.' ext];
    filename_right = [right '_loudnessMatched.' ext];
  end
end