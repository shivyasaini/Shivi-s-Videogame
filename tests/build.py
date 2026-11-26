"""Builds tests/check.js from hook-hero.html (the game script + globals the tests poke at). Run: python3 -I tests/build.py"""
import os
root=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
s=open(os.path.join(root,'hook-hero.html'),encoding='utf-8').read()
a=s.index('<script>')+8;b=s.rindex('</script>');js=s[a:b]
inj="globalThis.__win=win;globalThis.__S=S;globalThis.__die=die;globalThis.__P=P;globalThis.__setMap=setMap;globalThis.__skin=skin;globalThis.__SKINS=SKINS;globalThis.__cards=cards;globalThis.__apoc=apoc;globalThis.__figure=figure;globalThis.__drawPreviews=drawPreviews;globalThis.__PETS=PETS;globalThis.__petCards=petCards;globalThis.__PET=PET;globalThis.__mp=()=>({ROOM,NR,ROOM_PEERS,MP});globalThis.__release=release;globalThis.__RACE=RACE;globalThis.__ghostEncode=ghostEncode;globalThis.__ghostDecode=ghostDecode;globalThis.__KD=KD;globalThis.__SONGS=SONGS;globalThis.__M=M;globalThis.__trackInfo=trackInfo;globalThis.__PORTAL_CAPS=PORTAL_CAPS;globalThis.__PAD=PAD;globalThis.__TV=TV;globalThis.__tvSet=tvSet;globalThis.__cycleMap=cycleMap;globalThis.__dims=()=>({W,H});globalThis.__win=win;\n"
i=js.rindex('})();')
open(os.path.join(root,'tests','check.js'),'w',encoding='utf-8').write(js[:i]+inj+js[i:])
print('tests/check.js built')
