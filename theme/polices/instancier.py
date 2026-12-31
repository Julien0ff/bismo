# Fabrique « Bismo Sans » : la source OFL figée au plus rond (ROND=100), en quatre graisses fixes.
# Qt ne retrouve pas les graisses d'une police variable sans instances nommées : il simule un faux gras.
import sys
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
F='Bismo Sans'
for nom,poids in (('Regular',400),('Medium',500),('SemiBold',600),('Bold',700)):
    f=instancer.instantiateVariableFont(TTFont(sys.argv[1]),{'ROND':100,'slnt':0,'wdth':100,'opsz':18,'wght':poids})
    n=f['name']
    for i in (1,2,3,4,6,7,16,17,21,22,25): n.removeNames(nameID=i)
    base=nom in('Regular','Bold')
    noms={1:F if base else f'{F} {nom}',2:nom if base else 'Regular',3:f'5.000;BismoSans-{nom}',4:f'{F} {nom}',6:f'BismoSans-{nom}'}
    if not base: noms.update({16:F,17:nom})
    for i,t in noms.items(): n.setName(t,i,3,1,0x409)
    for r in n.names: # l'auteur d'origine reste cité dans les droits (0) et la licence (13, 14)
        if r.nameID==9: n.setName('Google Sans Flex authors, modified for Bismo',9,r.platformID,r.platEncID,r.langID)
    o=f['OS/2'];o.usWeightClass=poids;o.fsSelection=(o.fsSelection&~0x61)|(0x20 if nom=='Bold' else 0x40 if nom=='Regular' else 0)
    f['head'].macStyle=1 if nom=='Bold' else 0
    if 'STAT' in f: del f['STAT']
    f.save(f'{sys.argv[2]}/BismoSans-{nom}.ttf')
