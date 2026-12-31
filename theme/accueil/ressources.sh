#!/bin/bash
# Vignettes des fonds, musique et notes de l'accueil → theme/paquet/bismo (posé dans /usr/share/bismo)
cd "$(dirname "$0")/.."; o=paquet/bismo; mkdir -p $o/vignettes $o/sons
for d in paquet/wallpapers/Bismo*; do n=$(basename $d); magick $d/contents/images/3840x2160.png -resize 400x -quality 88 $o/vignettes/$n-clair.jpg; magick $d/contents/images_dark/3840x2160.png -resize 400x -quality 88 $o/vignettes/$n-sombre.jpg; done
ffmpeg -v error -y -i sons/monte/onboarding.wav -c:a libvorbis -q:a 5 $o/sons/accueil.ogg
# une cloche de verre par couche, ré majeur, de plus en plus haut
i=0; for f in 293.66 369.99 440 493.88 587.33 739.99 880; do i=$((i+1)); ffmpeg -v error -y -f lavfi -i "aevalsrc='min(1,t/0.004)*(0.5*sin(2*PI*$f*t)*exp(-3*t)+0.16*sin(2*PI*$f*2.76*t)*exp(-5*t)+0.06*sin(2*PI*$f*5.4*t)*exp(-8*t))':s=48000:d=1.8" -af "afade=t=out:st=1.6:d=0.2" $o/sons/couche-$i.wav; done
du -sh $o
