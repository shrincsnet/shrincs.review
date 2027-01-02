# writes a minimal JOB in the order climb.c load() reads it (lines 39-70); nform and nsrc set the unit's counts
import sys
def job(nform, nsrc=0, nu=1):
    t=['1']*25+['0']+['1.0']*7+['1','0']+['1']*12+['0.0']*6+['90']*11+['0']+['0']*14+['1']
    t+=[str(nu),'0','0','0','0','0','0','64','0','0','1.0']
    for k in range(nu):
        t+=['0','0','0',str(nform)]+['0']*nform+[str(nsrc)]+['0 0']*nsrc+['0']*11+['0']+['0']*6
    return ' '.join(t+['0','0'])+'\n'
open(sys.argv[1],'w').write(job(int(sys.argv[2])))
