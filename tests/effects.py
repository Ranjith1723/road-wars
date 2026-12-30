import numpy as np,wave
rng=np.random.default_rng(789)
t=np.arange(44100)/22050
n=rng.normal(size=len(t))
wind=np.convolve(n,np.ones(24)/5,mode='same')
for name,s in dict(wind=wind*.28,shift=(np.sin(t*510)*.5+n*.24)*np.exp(-t*39),boost=(wind*.34+np.sin(850*t+2500*t*t)*.21)*np.exp(-t*3)).items():
 with wave.open('assets/'+name+'.wav','wb') as f:
  f.setparams((1,2,22050,0,'NONE','NONE'))
  f.writeframes((s.clip(-1,1)*30000).astype('<i2').tobytes())
