"""Render the original score and foley into mono PCM for Godot."""
from math import sin, exp, tau, tanh, pi
import wave, random, array, pathlib
random.seed(301)
root=pathlib.Path(__file__).resolve().parents[1]/'game/audio'
rate=24000

def track(seconds):
    global samples
    samples=[0.0]*int(seconds*rate)

def render(name):
    with wave.open(str(root/(name+'.wav')),'wb') as f:
        f.setparams((1,2,rate,0,'NONE','NONE'))
        f.writeframes(array.array('h',(int(tanh(x)*29490) for x in samples)).tobytes())

def sound(start,duration,gain,fn):
    offset=int(start*rate)
    for i in range(int(duration*rate)):
        t=i/rate
        samples[(offset+i)%len(samples)]+=fn(t)*gain*min(1,t*700,(duration-t)*60)

def string(start,hz,gain=0.22):
    for k,w in [(1,1),(2.002,.48),(3.009,.28),(4.03,.1),(6.06,.08)]:
        sound(start,2.4,gain*w,lambda t:exp(-t*(2+k*.86))*sin(tau*hz*k*(t+.00032*sin(23*t))))
    sound(start+.24,1.7,gain*.15,lambda t:exp(-t*3)*sin(tau*hz*t))

def drum(start,gain):
    sound(start,.62,gain,lambda t:exp(-9*t)*(sin(tau*(86*t-.54*exp(-46*t)))+.31*sin(tau*143*t)))
    hiss(start,.08,gain*.4,.37)

def hiss(start,dur,gain,cut):
    low=0
    def noise(t):
        nonlocal low
        low+=cut*(random.uniform(-1,1)-low)
        return low*sin(pi*t/dur)
    sound(start,dur,gain,noise)

track(32)
for bar,notes in enumerate([(0,4,7,9),(5,4,0),(0,7,12,9),(5,4,-3),(0,4,5,7),(9,12,16),(14,12,9,7),(5,4,0)]):
    base=bar*4
    drum(base,.19)
    drum(base+2.75,.1)
    if bar%2: drum(base+3.5,.11)
    string(base,146.83 if bar%2==0 else 110,.24)
    for j,n in enumerate(notes):
        string(base+[0,1.5,2,3.25][j],293.66*2**(n/12))
    if bar in (1,2,5,6):
        for j,n in enumerate(notes[:3]):
            freq=440*2**((n-7)/12)
            sound(base+.24+j*1.2,1.42,.135,lambda t:sin(pi*t/1.42)**.7*(sin(tau*freq*t+.28*sin(30*t))+.17*sin(2*tau*freq*t)))
            hiss(base+.24+j*1.2,1.3,.02,.65)
render('vale')
track(12)
for i in range(6):
    hiss(i*2,5,.29,.018)
    hiss(i*2+.7,3,.054,.32)
for i in range(4):
    sound(3+i*.18,.145,.035,lambda t:sin(pi*t/.145)*sin(tau*(2080*t-2700*t*t)))
render('brisa')
for name in ['passo','corte','pulso','impacto','raio','areia','fogo','gelo','cura','ok','voltar','cursor','vitoria','derrota']:
    track(3 if name in ('vitoria','derrota') else 1.2)
    if name=='passo':
        hiss(0,.085,.47,.19)
        hiss(.04,.1,.12,.6)
        sound(0,.11,.19,lambda t:sin(t*710)*exp(-38*t))
    elif name=='corte':
        hiss(0,.26,.5,.29)
        sound(.08,.32,.12,lambda t:sin(tau*(920*t-920*t*t))*exp(-11*t))
    elif name=='impacto':
        drum(0,.72)
        hiss(.005,.115,.5,.48)
    elif name=='raio':
        for j in range(9):hiss(.055*j,.058,.56,.8)
        drum(.32,.4)
    elif name in ['areia','fogo']:
        hiss(0,.68,.65,.12)
        for j in range(28):hiss(random.random()*.55,.025,.16,.7)
        if name=='fogo':drum(.25,.52)
    elif name=='pulso':
        hiss(0,.65,.34,.24)
        sound(0,.6,.24,lambda t:sin(pi*t/.6)*sin(tau*(130*t+395*t*t)))
    else:
        notes={'ok':[587,880],'voltar':[440,294],'cursor':[660],'cura':[587,740,880,1174],'gelo':[1568,1174,1760],'vitoria':[294,440,587,740,880,1174],'derrota':[392,349,294,220]}[name]
        for i,freq in enumerate(notes):
            t=i*(.25 if len(samples)>rate*2 else .092)
            sound(t,.7,.32,lambda x:exp(-x*(16 if name=='cursor' else 7))*(sin(tau*freq*x)+.35*sin(tau*freq*2.01*x)))
    render(name)
