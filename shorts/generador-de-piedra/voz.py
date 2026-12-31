import json, numpy as np, soundfile as sf, onnxruntime as ort
from huggingface_hub import hf_hub_download
from kokoro_onnx.tokenizer import Tokenizer
R="onnx-community/Kokoro-82M-v1.0-ONNX"
sess=ort.InferenceSession(hf_hub_download(R,"onnx/model.onnx"))
voice=np.fromfile(hf_hub_download(R,"voices/ef_dora.bin"),dtype=np.float32).reshape(-1,1,256)
vocab=json.load(open(hf_hub_download(R,"tokenizer.json")))["model"]["vocab"]
tok=Tokenizer()
L=[("isla","Caíste en una isla en el cielo. Tenés un balde de agua, uno de lava, y ni una sola piedra."),
("mal","Así que tirás el agua arriba de la lava."),
("obsi","¡Obsidiana! Sin pico de diamante no la sacás, y era tu única lava."),
("rebob","Rebobiná. Esta vez cavás cuatro bloques en fila,"),
("hondo","y el segundo lo hacés más hondo."),
("agua","Agua en una punta. Corre, y cae en el pozo."),
("lava","Lava en la otra. Avanza, toca el agua,"),
("sale","y sale piedra."),
("pica","La picás, y aparece otra. Picás, otra. Otra. No se termina nunca."),
("fin","Felicitaciones: inventaste el generador de piedra.")]
SR=24000; out=[]; segs=[]; t=0.15; out.append(np.zeros(int(t*SR),np.float32))
for k,text in L:
    ph=tok.phonemize(text,"es"); ids=[vocab[c] for c in ph if c in vocab]
    a=sess.run(None,{"input_ids":np.array([[0,*ids,0]],np.int64),"style":voice[len(ids)],"speed":np.array([1.12],np.float32)})[0].squeeze()
    nz=np.where(np.abs(a)>0.008)[0]; a=a[max(nz[0]-400,0):nz[-1]+1200]
    gap=0.45 if k=="obsi" else 0.14
    segs.append({"k":k,"text":text,"s":t,"e":t+len(a)/SR}); out+= [a,np.zeros(int(gap*SR),np.float32)]; t+=len(a)/SR+gap
sf.write("voz.wav",np.concatenate(out),SR); 
from faster_whisper import WhisperModel
import difflib, re
w=WhisperModel("small",device="cpu",compute_type="int8")
full,_=sf.read("voz.wav")
words=[]
for s in segs:
    a=full[int(s["s"]*SR):int(s["e"]*SR)]; sf.write("seg.wav",a,SR)
    g,_i=w.transcribe(np.interp(np.arange(0,len(a),1.5),np.arange(len(a)),a).astype(np.float32),language="es",word_timestamps=True)
    heard=[(x.word.strip(),x.start,x.end) for sg in g for x in sg.words]
    mine=s["text"].split()
    n=lambda x:re.sub(r"\W","",x.lower())
    sm=difflib.SequenceMatcher(None,[n(m) for m in mine],[n(h[0]) for h in heard],autojunk=False)
    st=[None]*len(mine)
    for i,j,size in sm.get_matching_blocks():
        for d in range(size): st[i+d]=heard[j+d][1]
    if st[0] is None: st[0]=0.0
    dur=len(a)/SR
    for i in range(len(mine)):
        if st[i] is None:
            j=i
            while j<len(mine) and st[j] is None: j+=1
            end=st[j] if j<len(mine) else dur
            for q in range(i,j): st[q]=st[i-1]+(end-st[i-1])*(q-i+1)/(j-i+1)
    for i,m in enumerate(mine):
        words.append({"w":m,"s":round(s["s"]+st[i],3),"e":round(s["s"]+(st[i+1] if i+1<len(mine) else dur),3),"k":s["k"]})
    print(s["k"],round(s["s"],2),round(s["e"],2),"| oído:"," ".join(h[0] for h in heard))
json.dump({"segs":segs,"words":words,"dur":t+1.1},open("timing.json","w"),ensure_ascii=False,indent=1)
print("total",round(t+1.1,2),len(words),"palabras")
