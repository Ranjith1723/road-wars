import numpy as np,wave
rng=np.random.default_rng(42)
t=np.arange(22050)/22050
for name,s in dict(motor=sum(np.sin(t*2*np.pi*k*48)/k**.7 for k in range(1,15))*.3,hit=rng.normal(size=len(t))*np.exp(-10*t),pulse=np.sin(1500*t+2200*t*t)*np.exp(-5*t),slide=rng.normal(size=len(t))*.16).items():
 with wave.open('assets/'+name+'.wav','wb') as f:
  f.setparams((1,2,22050,0,'NONE','NONE'))
  f.writeframes((s.clip(-1,1)*28000).astype('<i2').tobytes())

