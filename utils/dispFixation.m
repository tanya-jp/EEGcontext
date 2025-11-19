function dispFixation(window, nFrames)
for i = 1:nFrames
  DrawFormattedText(window, '+', 'center', 'center', [1 1 1]);
  Screen('Flip', window);
end
end