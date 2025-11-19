function isLoaded = loadLongSoundToTDT(TDT, wav_orig, Fs_orig, Fs_tdt, window, boundaryBox, which_set)
    % For loading sound stimuli to TDT that are longer than the buffer size
    % (apx 40 seconds)
    % Note: This should be directly in the experiment code instead of using
    % this function if other changes need to be made during the stimulus
    % presentation (i.e. changes to display or read subject input)s
    wav = resample(wav_orig, Fs_tdt, Fs_orig)';
    bufferSize = TDT.RP.GetTagSize('wav_data_left');
    
    bufpts = bufferSize/2;
    wav_left = wav(1, :);
    if size(wav,1) == 2
        wav_right = wav(2, :);
    else
        wav_right = wav(1,:);
    end

    DrawFormattedText(window, '+', 'center', 'center', [1 1 1],...
      [], [], [], [], [], boundaryBox);
    Screen('Flip', window);

    TDT.write('dur',length(wav_left));
    
    a = TDT.write('wav_data_left', wav_left(1:bufferSize));
    b = TDT.write('wav_data_right', wav_right(1:bufferSize));
    isLoaded = a&b;

    index = bufferSize +1;


    
    TDT.trg(which_set);
    curindex = TDT.read('index');

    sz = length(wav_left);

    while index < sz

        % wait until done playing A
        while(curindex < bufpts)
            curindex = TDT.read('index');
            pause(.05);
        end

        % load the next signal segment
        top = min(index+bufpts, sz);
        TDT.write('wav_data_left', wav_left(index:top));
        TDT.write('wav_data_right', wav_right(index:top));
        index = top;

        % checks to see if the data transfer rate is fast enough
        curindex = TDT.read('index');
        disp(['Current buffer index: ' num2str(curindex)]);
        if(curindex < bufpts)
            warning('Transfer rate is too slow');
        end

        % wait until start playing A 
        while(curindex > bufpts)
            curindex = TDT.read('index');
            pause(.05);
        end

        % load segment B
        top = min(index+bufpts, sz);
        TDT.write('wav_data_left', wav_left(index:top), 'OFFSET', bufpts);
        TDT.write('wav_data_right', wav_right(index:top), 'OFFSET', bufpts);
        index = top;

        % make sure we're still playing A 
        curindex = TDT.read('index');
        disp(['Current index: ' num2str(curindex)]);
        if(curindex > bufpts)
            warning('Transfer rate too slow');
        end

    end

    while TDT.read('playback') > 0
        pause(0.05);
    end
    
    % stop playing
    TDT.trg(4);
    TDT.halt;

end