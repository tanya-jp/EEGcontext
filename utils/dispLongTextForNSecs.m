function dispLongTextForNSecs(window, text, nSecs, boundaryBox)

DrawFormattedText(window, text, 'center', 'center', [1 1 1],...
  80, [], [], [], [], boundaryBox);
Screen('Flip', window);
WaitSecs(nSecs);

end