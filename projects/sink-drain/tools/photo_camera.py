"""Fit a camera to inputs/IMG_0412.jpg from the known dimensions, then read the
ledge edge and the tap lever off it. Rough: 5-40 px residuals."""
import numpy as np
from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation as R
c=np.array([1194,834.])
W=np.array([[0,630,0],[40,630,-28],[0,0,0],[-120,0,0],[-120,630,0],[40,0,-28],   # drawn corners
 [80,395,-24],[80,445,-24],[105,420,-26],[80,398.5,73],[80,441.5,73]],float)
P=np.array([[1680,1141],[1637,1267],[380,707],[499,551],[1763,894],[338,785],[995,1155],[1130,1155],[1062,1208],[987,945],[1107,945]],float)
w=np.array([1,1,.5,.5,.5,.3,1,1,1,1,1])
def proj(q,X):
    Y=R.from_rotvec(q[:3]).apply(X)+q[3:6]; return Y[:,:2]/Y[:,2:]*q[6]*1000+c
def fit(idx,starts=60):
    best=None; rng=np.random.default_rng(1)
    for _ in range(starts):
        eye=np.array([rng.uniform(250,800),rng.uniform(200,700),rng.uniform(300,800)]); tgt=np.array([0,350,0]); 
        z=(tgt-eye)/np.linalg.norm(tgt-eye); x=np.cross(z,[0,0,1]); x/=np.linalg.norm(x); M=np.array([x,np.cross(z,x),z])
        q0=np.r_[R.from_matrix(M).as_rotvec(),-M@eye,rng.uniform(1.2,2.5)]
        r=least_squares(lambda q:((proj(q,W[idx])-P[idx])*w[idx,None]).ravel(),q0,loss='soft_l1',f_scale=8,max_nfev=300)
        if best is None or r.cost<best.cost: best=r
    return best.x
def ray(q,p):
    Rm=R.from_rotvec(q[:3]).as_matrix(); d=Rm.T@np.r_[(np.array(p)-c)/(q[6]*1000),1]; return -Rm.T@q[3:6],d
def plane(q,p,ax,v):
    o,d=ray(q,p); return o+d*(v-o[ax])/d[ax]
q=fit(np.arange(11)); print('eye',ray(q,c)[0].round(),'f',q[6].round(2)); print('residual px',np.linalg.norm(proj(q,W)-P,axis=1).round(0))
E=[(1100,1245),(1255,1320),(1300,1347),(1380,1375),(1620,1467),(1967,1607)]
print('ledge edge x,y:',[plane(q,e,2,-27)[:2].round().tolist() for e in E])
sp=[]
for k in range(11):
    qq=fit(np.delete(np.arange(11),k),25); sp.append([plane(qq,e,2,-27)[0] for e in E[:5]]+[plane(qq,(1164,1247),0,x)[2]+27 for x in (80,120,150)])
print('leave-one-out min/max:',np.min(sp,0).round(),np.max(sp,0).round())
print('hub bottom at x=80:',plane(q,(1200,1097),0,80).round(),' hub end:',plane(q,(1260,1055),0,80).round())
for x in (80,100,120,140,160): print('lever tip if x=',x,plane(q,(1164,1247),0,x).round())
