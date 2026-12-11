close all; clear all; clc;

TDT = TDTRP('C:\TDT\ActiveX\ActXExamples\RP_Files\TDTwavplay1ch.rcx', 'RZ6');
LDATA_TAG = 'Ldata';
INDEX_TAG = 'ind';

% put path of .wav file here
wav_filename = 'C:\Windows\Media\recycle.wav';

new_sample_rate = TDT.FS;

% resample it
[data, sample_rate] = audioread(wav_filename);
[p, q] = rat(sample_rate/new_sample_rate, 0.0001);
try
    new_data = resample (data, q, p);
catch
    warning(['Problem occurred during resample. Signal Processing Toolbox is required. Assuming wav file was sampled at ' num2str(new_sample_rate)])
    new_data = data;
end

Ldata = new_data(:,1);

% normalize to 1
Ldata = Ldata ./ max(Ldata);

% set my number of samples
wav_samples = numel(Ldata);
fprintf('Total samples in wave: %d\n', wav_samples);
TDT.write('dur', wav_samples);

buff_size = TDT.check_tag(LDATA_TAG);

if wav_samples <= buff_size
    % write it to TDT
    TDT.write(LDATA_TAG, Ldata');

    % begin playback
    TDT.trg(1);

else
    % wave array longer than buffer size, need to use double buffering
    
    % serial buffer will be divided into two buffers A & B
    buff_half = buff_size / 2;

    % send array to hardware buffer
    TDT.write(LDATA_TAG, Ldata(1:buff_size)');
    index = buff_size + 1;
    fprintf('Loaded wave index %d to %d\n', 1, buff_size);
    curr_index = TDT.read(INDEX_TAG);
    fprintf('Current buffer index: %d\n', curr_index);

    % begin playback
    TDT.trg(1);

    sz = length(Ldata);

    while 1

        % wait until done playing A
        while(curr_index < buff_half && TDT.read('playback'))
            curr_index = TDT.read(INDEX_TAG);
            pause(.1);
        end

        % check if we are totally done
        if TDT.read('playback') == 0
            break
        end

        fprintf('Number of samples played: %d\n', index);
        
        % load the next signal segment into buffer A
        top = min(index + buff_half - 1, sz);
        if top <= index, break, end % nothing more to write
        TDT.write(LDATA_TAG, Ldata(index:top)', 'OFFSET', 0);
        fprintf('Loaded wave index %d to %d\n', index, top);
        index = top + 1;

        % checks to see if the data transfer rate is fast enough
        curr_index = TDT.read(INDEX_TAG);
        fprintf('Current buffer index: %d\n', curr_index);
        if(curr_index < buff_half)
            warning('Transfer rate is too slow');
        end

        % wait until start playing A
        while(curr_index > buff_half && TDT.read('playback'))
            curr_index = TDT.read(INDEX_TAG);
            pause(.1);
        end

        % check if we are totally done
        if TDT.read('playback') == 0
            break
        end

        fprintf('Number of samples played: %d\n', index);
        
        % load buffer B
        top = min(index + buff_half - 1, sz);
        if top <= index, break, end % nothing more to write
        TDT.write(LDATA_TAG, Ldata(index:top)', 'OFFSET', buff_half);
        fprintf('Loaded wave index %d to %d\n', index, top);
        index = top + 1;

        % make sure we're still playing A
        curr_index = TDT.read(INDEX_TAG);
        fprintf('Current buffer index: %d\n', curr_index);
        if(curr_index > buff_half)
            warning('Transfer rate too slow');
        end
    end
end

disp('Done writing, waiting for playback to finish');
while TDT.read('playback') > 0
    pause(.1)
end

disp('End of stimulation');
TDT.halt();