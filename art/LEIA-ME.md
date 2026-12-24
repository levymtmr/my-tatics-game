# Guerreiro Elemental · 0.16.0

Os PNGs usam transparência. O arquivo elemental.gd contém os recortes em pixels, os pontos de apoio das poses e os tempos das ações. No projeto, os PNGs e esse script ficam juntos em game/. Use region para as poses e effect_region para a magia. Os limites variam conforme o desenho.

## scarlet.png e copper.png · 1254 × 1254

Cada linha contém quatro poses da esquerda para a direita.

1. Repouso, atenção, guarda, bloqueio.
2. Quatro fases da corrida.
3. Preparação, selo, soco, projeção.
4. Costas, salto, reação ao dano, queda.

## Efeitos · quatro fases por linha

- arcane.png · 1024 × 1536 · Rasengan, Chidori, fumaça, teleporte, vento, fogo.
- nature.png · 1024 × 1536 · terra, água, descarga, redemoinho, invocação, cura.
- essence.png · 1247 × 1261 · metal, gelo, lava, aura.

O código posiciona os desenhos pela mão ou pelo terreno, espelha os sprites e combina fases consecutivas. A direção do golpe também controla a rotação de projéteis.
