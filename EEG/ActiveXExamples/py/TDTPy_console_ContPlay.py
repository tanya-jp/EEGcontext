import time
import os
import struct
import sys

import numpy as np
import win32com.client
import RPcoX

root = os.path.dirname(os.path.abspath(sys.argv[0]))

CIRCUIT_PATH  = os.path.join(os.path.dirname(root), "RP_files", "Continuous_Play.rcx")

INDEX_TAG = "index"
DATA_TAG = "datain"

def transerr():
	print("Error transferring data.")

def main():

    # Initialize ActiveX object
    try:
        RP = win32com.client.Dispatch('RPco.X')
    except win32com.client.pythoncom.com_error as e:
        print('Error:', e)
        return -1
    
    print("Successfully initialized TDT ActiveX interface")
    
    #TDT connect to hardware and load/run circuit
    if RP.ConnectRZ6("GB", 1):
        print("Connected to RZ6")
    else:
        print("failed to connect to RZ6")
        return -1
	
    if not RP.ClearCOF():
        print("ClearCOF failed")
        return -1
	
    if RP.LoadCOF(CIRCUIT_PATH):
        print("Circuit {0} loaded".format(CIRCUIT_PATH))
    else:
        print("Failed to load {0}".format(CIRCUIT_PATH))
        return -1
    
    if RP.Run():
        print("Circuit running")
    else:
        print("Failed to run {0}".format(CIRCUIT_PATH))
        return -1

    buffer_size = int(RP.GetTagSize(DATA_TAG))
    bufpts = buffer_size / 2
    Fs = RP.GetSFreq()

    play = True
    high = False
    samples_played = 0
    offset = 0
    curindex = 0

    freq = 1000
    n_samples = np.round(Fs,0)
    x = np.arange(n_samples)
    buffer = np.sin(2 * np.pi * freq * x / Fs)

    xxx = RP.WriteTagV(DATA_TAG, 0, buffer)

    data = RP.ReadTagV(DATA_TAG, 0, bufpts)
    
    print(data[:100])
    
    # begin acquisition
    RP.SoftTrg(1)
    
    time.sleep(2)
    RP.SoftTrg(2)
    RP.Halt()

    return 0
       
if __name__ == '__main__':
    main()
        
