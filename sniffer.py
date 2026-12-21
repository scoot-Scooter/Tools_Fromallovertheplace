
import socket
from capture import PCAPFile
from nettypes import EthernetFrame, IPHeader, TCPSegment, UDPSegment

def main():
    ##make a connection with address family-packet, read from raw socket data, and then shift the order, in a particular way, by 3
    conn = socket.socket(socket.AF_PACKET, socket.SOCK_RAW, socket.ntohs(3))
    #pcap = PCAPFile('packets.pcap')
    while True:
        #receiving data from all possible ports (up to the number set)
        raw_data, addr = conn.recvfrom(65535)
        ethframe = EthernetFrame(raw_data)
        #print(ethframe)
        if ethframe.protocol == 8:
            ipheader = IPHeader(ethframe.leftover_data)
            print(ipheader)
            if ipheader.protocol == 6:
                tcp = TCPSegment(ipheader.leftover_data)
                #print(tcp)
            elif ipheader.protocol == 17:
                udp = UDPSegment(ipheader.leftover_data)
                print(udp)
        #pcap.write(raw_data)
    #pcap.close()


if __name__ == '__main__':
    main()