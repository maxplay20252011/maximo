# melodía original para FluidR3: marimba, pizzicato y shaker
import struct, json
dur=json.load(open("timing.json"))["dur"]; TPB=480; BPM=112
def vl(n):
    b=[n&127]; n>>=7
    while n: b.insert(0,(n&127)|128); n>>=7
    return bytes(b)
ev=[]
def note(t,d,ch,n,v): ev.append((int(t*TPB),bytes([0x90|ch,n,v]))); ev.append((int((t+d)*TPB),bytes([0x80|ch,n,0])))
ev += [(0,bytes([0xC0,12])),(0,bytes([0xC1,45]))]
chords=[(48,[72,76,79]),(45,[69,72,76]),(41,[69,72,77]),(43,[71,74,79])]
pat=[0,1,2,1,0,2,1,2]
for bar in range(int(dur/(240/BPM))+2):
    root,tri=chords[bar%4]; t=bar*4
    for i,p in enumerate(pat): note(t+i*0.5,0.4,0,tri[p],62 if i%2==0 else 48)
    for i,n in enumerate([root,root+7,root+12,root+7]): note(t+i,0.5,1,n,72)
    for i in range(8): note(t+i*0.5,0.2,9,70,30 if i%2 else 18)
ev.sort(key=lambda e:(e[0],e[1][0]&0xF0!=0x80))
trk=vl(0)+b"\xff\x51\x03"+int(60e6/BPM).to_bytes(3,"big"); last=0
for t,m in ev: trk+=vl(t-last)+m; last=t
trk+=vl(0)+b"\xff\x2f\x00"
open("musica.mid","wb").write(b"MThd"+struct.pack(">IHHH",6,0,1,TPB)+b"MTrk"+struct.pack(">I",len(trk))+trk)
print(dur)
