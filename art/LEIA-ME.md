# Tatical Ninjas · 0.27.0

As folhas ativas ficam em game/. Os retângulos em frames.gd são medidos em pixels e variam por pose. A ordem das linhas acompanha elemental.gd. Use tests/atlas.gd para conferir os recortes após alterar as imagens.

## Personagens

scarlet e copper vestem Ren. enemy, foe1, foe2, foe3, foe4 e foe5 representam Oni, Atiradora, Raposa, Touro, Corvo e Imperatriz. Cada folha tem quatro linhas.

1. Repouso, atenção, guarda e bloqueio.
2. Quatro fases de corrida.
3. Preparação, selo, soco e projeção.
4. Costas, salto, dano e queda.

## Efeitos

Cada linha contém quatro fases do efeito.

- arcane contém Rasengan, Chidori, fumaça, teleporte, vento e fogo.
- nature contém terra, água, descarga, redemoinho, invocação e cura.
- essence contém metal, gelo, lava e aura.

## Campo

- meadow contém três variações de cada superfície em quatro linhas de capim, lama, queimadura e fonte.
- grove contém pinheiro e bordo.
- banks reúne correntezas à esquerda e rochas à direita.
- tiles contém quatro faixas horizontais. O material terrace.gdshader aplica iluminação e projeção ao chão. Ajuste snap_pixels e affine_strength para regular o efeito retrô. O relevo, a água e as unidades são compostos sobre o piso pela câmera isométrica.

[Captura no Godot](batalha-0.27.0.png)
