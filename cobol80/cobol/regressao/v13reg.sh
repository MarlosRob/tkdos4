#!/bin/bash
cd /home/user/reg
OLD=/mnt/project-files/cobol80/trabalho/snap_m7a_20261214_antes_v13
NEW=/mnt/project-files/cobol80/trabalho/cobol
for g in g1 g2 g3 g4; do
 for v in new; do
  if [ $v = old ]; then D=$OLD; else D=$NEW; fi
  python3 -c "
import sys,subprocess
sys.argv=['x']
exec(open('groups.py').read())
c,s,t=G['$g']
r=subprocess.run(['python3','run.py','${g}_v13$v','$D',c,s,str(t)],capture_output=True,text=True)
print(r.stdout[-400:],r.stderr[-800:])
" > log13_${g}_$v.txt 2>&1
 done
done
echo FIM > log13_done.txt
