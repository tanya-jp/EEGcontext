import time
import os
import struct
import sys

import win32com.client
import msvcrt
import RPcoX

root = os.path.dirname(os.path.abspath(sys.argv[0]))

OUTFILE = os.path.join(root, "noise.f32")
CIRCUIT_PATH  = os.path.join(os.path.dirname(root), "RP_files", "Continuous_Acquire.rcx")

INDEX_TAG = "index"
DATA_TAG = "dataout"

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
    samp_rate = RP.GetSFreq()
    
    with open(OUTFILE, "wb") as f:

        # begin acquisition
        print("Writing to {0}".format(OUTFILE))
        print("Press any key to halt circuit and exit")
        RP.SoftTrg(1)
	
        acquire = True
        high = False
        samples_acquired = 0
        offset = 0
        curindex = 0

        while acquire:
            curindex = RP.GetTagVal(INDEX_TAG)
            test = True
            while test:
                time.sleep(.1)
                if high:
                    test = RP.GetTagVal(INDEX_TAG) > bufpts
                else:
                    test = RP.GetTagVal(INDEX_TAG) < bufpts
            
            # read segment and write it to file
            data = RP.ReadTagV(DATA_TAG, offset, bufpts)
            if data == 0:
                transerr()
                return -1

            # write buffer
            buf = struct.pack('%sf' % len(data), *data)
            f.write(buf)

            samples_acquired += bufpts
            sys.stdout.write("{0} samples acquired\r".format(samples_acquired))
            sys.stdout.flush()
            
            # check to see if data is transferring fast enough
            curindex = RP.GetTagVal(INDEX_TAG)
            if high:
                test = curindex > bufpts
            else:
                test = curindex < bufpts
                
            if test:
                transerr()
                RP.SoftTrg(2)
                RP.Halt()
                acquire = False
            
            # set for next time
            high = not high
            offset = -offset + bufpts #; // 0->bufpts, bufpts->0

            if msvcrt.kbhit():
                acquire = False

        # clean up
        RP.SoftTrg(2)
        RP.Halt()
        return 0
       
if __name__ == '__main__':
    main()
        
