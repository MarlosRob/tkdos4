# graf.py: o que falta na V2.3 (288 de 687 nao compilam), por grupo; numeros do levantamento de 20/12
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt, sys
G=[('Fora do alcance do TK',37,'#888'),('Memoria do TK (reprojeto grande)',97,'#c74'),
   ('Funcao do usuario em conta',25,'#2a6'),('Sintaxe pequena (OPTIONAL, TIME STAMP...)',25,'#2a6'),
   ('88 com FALSE / com indice',11,'#2a6'),('Numeros nas colunas 1-6',8,'#2a6'),('ALTERNATE RECORD KEY',8,'#2a6'),
   ('typedef (Micro Focus)',7,'#2a6'),('Funcoes novas (SUM, CHAR, datas)',7,'#2a6'),('SORT de tabela',4,'#2a6'),
   ('Programa dentro de programa',3,'#2a6'),('Casos de 1 programa',56,'#9ab')]
fig,a=plt.subplots(figsize=(11,6))
a.barh([g[0] for g in G][::-1],[g[1] for g in G][::-1],color=[g[2] for g in G][::-1])
for i,g in enumerate(G[::-1]): a.text(g[1]+0.8,i,str(g[1]),va='center')
a.set_title('V2.3: os 288 de 687 que nao compilam, pelo primeiro erro (simulador)\ncinza: fora do alcance; laranja: memoria; verde: tem conserto')
plt.tight_layout(); plt.savefig(sys.argv[1],dpi=90); print(sum(g[1] for g in G))
