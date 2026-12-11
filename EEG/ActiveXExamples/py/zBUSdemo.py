import time

import win32com.client

import zBUSx

def main():

    # Initialize ActiveX object
    try:
        ZB = win32com.client.Dispatch('ZBUS.x')
    except win32com.client.pythoncom.com_error as e:
        print('Error:', e)
        return -1
    
    print("Successfully initialized TDT ActiveX interface")
    
    if ZB.ConnectZBUS("GB"):
        print("Connected to ZBUS")
    else:
        print("failed to connect to ZBUS")
        return -1
	
    print('Note: calls to set the triggers always returns 0, even if successful.')
    print('See http://www.tdt.com/technotes/#0133.htm')
    for i in range(5):
        print('go high', ZB.zBusTrigA(0, 1, 5))
        time.sleep(2)
        print('go low', ZB.zBusTrigA(0, 0, 5))
        time.sleep(2)
    
    return 0
       
if __name__ == '__main__':
    main()
        
