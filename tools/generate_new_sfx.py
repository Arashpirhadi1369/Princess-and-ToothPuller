"""Generate original, synthetic non-speech effects for mission, spotting and boss attack.
These are intentionally synthesized and do not contain or imitate copyrighted recordings.
The user-supplied evil_laugh.wav is never touched.
"""
from pathlib import Path
import math, random, wave
import numpy as np
ROOT = Path(__file__).resolve().parents[1]
SR=22050

def write(name,samples):
 a=np.asarray(samples,dtype=np.float64)
 a=np.clip(a,-1.0,1.0)
 with wave.open(str(ROOT/'audio'/name),'wb') as f:
  f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((a*32000).astype('<i2').tobytes())

def note(t,f,a=0.35):
 return np.sin(2*np.pi*f*t)*a*np.exp(-8*t)

# First spotted: playful three descending staccato notes
n=int(SR*0.65)
a=np.zeros(n)
for onset,f in [(0,590),(0.16,510),(0.32,410)]:
 start=int(onset*SR);length=int(0.21*SR)
 t=np.arange(length)/SR
 env=np.minimum(1,t/.012)*np.exp(-11*t)
 a[start:start+length]+=0.25*(np.sin(2*np.pi*f*t)+0.22*np.sin(2*np.pi*f*2*t))*env
write('spotted.wav',a)

# Mission: rising bell arpeggio
n=int(SR*1.05)
a=np.zeros(n)
for onset,f in [(0,523.25),(0.15,659.26),(0.31,783.99),(0.51,1046.5)]:
 start=int(onset*SR);length=min(int(0.47*SR),n-start)
 t=np.arange(length)/SR
 env=np.minimum(1,t/.006)*np.exp(-7*t)
 a[start:start+length]+=0.18*(np.sin(2*np.pi*f*t)+0.27*np.sin(2*np.pi*f*2*t))*env
write('mission.wav',a)

# Boss: windy rising pitch + warning ticks
n=int(SR*1.05)
t=np.arange(n)/SR
phase=2*np.pi*(170*t+240*t*t)
env=np.minimum(1,t/0.06)*np.minimum(1,(1.05-t)/0.14)
a=0.19*np.sin(phase)*env + 0.10*np.sin(phase*1.77)*env
for onset in [0.12,0.47,0.81]:
 idx=int(onset*SR); length=min(int(0.1*SR),n-idx)
 tt=np.arange(length)/SR
 a[idx:idx+length]+=0.21*np.sin(2*np.pi*810*tt)*np.exp(-27*tt)
write('boss_charge.wav',a)
