import numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt, csv, os
Vs_rms=230; f=50; Vm=Vs_rms*np.sqrt(2); R=23.0
os.makedirs('results',exist_ok=True)
def vo_wave(alpha_deg,t):
    th=np.mod(2*np.pi*f*t,2*np.pi); a=np.deg2rad(alpha_deg)
    cond=((th>=a)&(th<=np.pi))|((th>=np.pi+a)&(th<=2*np.pi))
    return Vm*np.sin(2*np.pi*f*t)*cond, cond
def vrms(alpha_deg):
    a=np.deg2rad(alpha_deg)
    return Vs_rms*np.sqrt(max(1-a/np.pi+np.sin(2*a)/(2*np.pi),0))
t=np.linspace(0,0.04,4000)
fig,axs=plt.subplots(3,1,figsize=(10,8),sharex=True)
for alpha in [30,60,90,120,150]:
    vo,_=vo_wave(alpha,t); axs[0].plot(t*1000,vo,label=f'alpha={alpha} deg')
axs[0].set_ylabel('vo (V)'); axs[0].legend(ncol=3); axs[0].grid(True); axs[0].set_title('Single-phase AC voltage controller, R load')
vo,cond=vo_wave(90,t)
axs[1].plot(t*1000,Vm*np.sin(2*np.pi*f*t),label='vs'); axs[1].plot(t*1000,vo,label='vo alpha=90'); axs[1].plot(t*1000,cond*100,label='gate x100'); axs[1].legend(); axs[1].grid(True); axs[1].set_ylabel('V')
axs[2].plot(t*1000,vo/R); axs[2].set_ylabel('io (A)'); axs[2].set_xlabel('time (ms)'); axs[2].grid(True)
plt.tight_layout(); plt.savefig('results/waveforms_R_load.png',dpi=150); plt.close()
alphas=np.linspace(0,180,181); vr=[vrms(a) for a in alphas]
plt.figure(figsize=(8,5)); plt.plot(alphas,vr); plt.xlabel('Firing angle alpha (deg)'); plt.ylabel('Output RMS voltage (V)'); plt.title('RMS output vs firing angle (R load, 230 V input)'); plt.grid(True); plt.savefig('results/rms_vs_alpha.png',dpi=150); plt.close()
# RL load numeric: alpha=120 discontinuous-ish, L=50mH
for name,L,alpha in [('RL_continuous',0.2,60),('RL_discontinuous',0.05,120)]:
    dt=1e-6; tt=np.arange(0,0.1,dt); i=0; cur=[]; volt=[]
    a=np.deg2rad(alpha)
    for ti in tt:
        th=np.mod(2*np.pi*f*ti,2*np.pi); vs=Vm*np.sin(2*np.pi*f*ti)
        gate=(a<=th<=np.pi) or (np.pi+a<=th<=2*np.pi)
        conducting=gate or abs(i)>1e-4
        # thyristor conducts until current zero; simplified latch
        if conducting and not (abs(i)<1e-3 and not gate):
            di=(vs-R*i)/L*dt; i+=di
            if (th>np.pi and i<0 and not gate) or (th<np.pi and i>0 and th>a and False): pass
            vo_i=vs
        else:
            i=0; vo_i=0
        cur.append(i); volt.append(vo_i)
    plt.figure(figsize=(10,4)); plt.plot(tt[-2000:]*1000,np.array(volt[-2000:])); plt.plot(tt[-2000:]*1000,np.array(cur[-2000:])*20); plt.legend(['vo','io x20']); plt.xlabel('time (ms)'); plt.title(f'{name} alpha={alpha} L={L}H'); plt.grid(True); plt.savefig(f'results/{name}.png',dpi=150); plt.close()
with open('results/rms_table.csv','w',newline='') as fh:
    w=csv.writer(fh); w.writerow(['alpha_deg','Vrms_V','Irms_A','P_W'])
    for a in range(0,181,15):
        v=vrms(a); w.writerow([a,round(v,2),round(v/R,3),round(v*v/R,1)])
        print(a,round(v,2))
print('alpha90 Vrms',round(vrms(90),2))
