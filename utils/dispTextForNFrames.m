function dispTextForNFrames(window, text, nFrames, boundaryBox)
for i = 1:nFrames
  DrawFormattedText(window, text, 'center', 'center', [1 1 1],...
    [], [], [], [], [], boundaryBox);
  Screen('Flip', window);
end
end