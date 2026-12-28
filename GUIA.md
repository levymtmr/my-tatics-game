# Tatical Ninjas · Guia de campanha e combate

[Personagens e efeitos](art/atores-0.32.0.png) · [Combate](art/combate-0.32.0.png) · [Galeria de animações](art/galeria-0.32.0.html)

Para examinar as animações localmente, abra a galeria em um navegador após baixar o repositório. Para gerar uma cópia independente com as 14 folhas PNG e os recortes em JSON, execute `python3 tools/gallery.py` e extraia o ZIP da pasta `art`. Abra `index.html` para escolher uma sequência, pausar ou avançar quadro a quadro.

## Guerreiro Elemental

Abra **Meu herói** para mudar o nome e escolher entre Faixa escarlate e Manto de cobre. Confirme em **Salvar**. Ao atualizar, o jogo usa o progresso do espaço personalizado. As vitórias dos outros ninjas permanecem no arquivo de carreira, mas eles não participam desta versão.

**Duelo solo** inicia um confronto. Cada vitória alterna o rival entre Oni, Atiradora, Raposa, Corvo, Touro e Imperatriz.

## Campanha

[Exploração por telas](art/salas-0.31.0.png) · [Prévia do caminho no combate](art/rota-0.31.0.png)

O mundo tem 47 telas fixas. Os números entre colchetes indicam a sala atual. Os números abaixo indicam a casa do herói. Caminhe até a borda ou toque em uma seta para atravessar. O mapa geral permite traçar uma viagem por várias telas. Na exploração você pode seguir na diagonal se os dois lados do canto estiverem livres.

Em combate, escolha **Mover** e toque na casa para ver o caminho e o custo em pontos de movimento. Toque nela de novo para confirmar. Com o controle, mova o cursor e confirme com A. A subida custa um ponto adicional por nível.

[Loja](art/loja-0.29.0.png)

Na estrada central, entre na cidade com **A** ou toque em **Cidade**. Ande pelas ruas com o direcional ou toque no chão. Toque na fachada de um estabelecimento para ir até a porta e entrar. Siga até a placa de atendimento para abrir a loja, vender no mercado ou descansar no dormitório. Converse com os moradores marcados com três pontos para descobrir pistas sobre a cesta de comida regional que reaparece a cada expedição.

Dentro da cidade, **X** abre os destinos, **A** interage na marca dourada e **B** interrompe a caminhada ou leva até a saída. Ao sair do prédio, você retorna à porta pela qual entrou. Ao sair da cidade, volta à estrada. **Menu** ou Start salva a posição e volta ao início.

[Praça](art/praca-0.30.0.png) · [Interior da loja](art/interior-0.30.0.png)

A loja vende bálsamo (+12 PV), chá (+10 MP) e um prato regional (+16 PV e +12 MP). A campanha começa com 20 moedas. Venda itens no mercado ou derrote grupos para ganhar mais.

Após vencer, o herói mantém o desgaste de PV e MP. Parado fora de perigo, abra **Mochila** com Y ou I e confirme com A para consumir um item. O dormitório recupera tudo gratuitamente. Após derrota, você retorna à cidade com metade dos PV e MP. O Duelo Solo começa com os recursos completos.

Toque no destino ou segure o direcional ou o analógico esquerdo para caminhar. Toque em **Mapa** ou pressione X para ver as cinco regiões. Escolha uma região e confirme com A para caminhar até a cidade. A estrada central passa pelas cinco cidades. B interrompe a rota após a casa atual. Parado, B volta ao menu.

Toque no rival ou, fora da cidade, pressione A para se aproximar do mais próximo em até nove casas. Ao entrar no contorno vermelho, você tem 1,25 segundo para sair antes da emboscada. Chegar à casa do grupo inicia o encontro imediatamente. Na preparação, toque numa casa azul ou arraste o herói. Use Start ou **Iniciar** para lutar.

| Região | Nível mínimo do grupo | Material |
|---|---|---|
| Vale do Sol · Vila do Trigo | 1 | Âmbar |
| Bosque da Névoa · Porto da Bruma | 3 | Jade |
| Passo de Pedra · Forte do Cobre | 5 | Obsidiana |
| Mata Rubra · Vila das Lanternas | 7 | Bordo |
| Serra do Trono · Refúgio da Neve | 9 | Cristal |

Os rivais acompanham o nível do herói. O nível varia com a região e a distância da cidade. A composição varia de um a três inimigos. A vitória rende um material por oponente e o grupo desaparece. O mercado compra materiais e paga três moedas extras pelo produto da região. O mapa mostra as quantidades. Após vencer os 70 grupos, eles reaparecem numa nova expedição. Derrota ou recuo leva à cidade da região.

Cada vitória concede um nível até o limite de 10. Os atributos iniciais dependem do clã. Veja os desbloqueios em **Clãs e técnicas**.

## Comandos e recursos

- Selecione o guerreiro com toque ou A. B volta e L1/R1 giram a câmera.
- Ataque normal recupera 3 MP. Respirar recupera 6 MP ou 3 junto a um rival e prepara a guarda. A fonte concede mais 3 MP na casa ou ao lado. Cada nova rodada também recupera 3 MP.
- Um ataque adjacente pelo lado ganha 1 de dano. Pelas costas ganha 2. Guarda frontal permite revidar uma vez ao sobreviver a um golpe adjacente.
- No estilo Selos, o Rasengan fica preso à casa escolhida até o fim da fase rival. Causa mais 3 no centro e 4 nos lados. Um ataque próximo pode interromper o selo e devolver metade do custo.
- No **Compêndio**, use esquerda e direita para mudar de página. A pausa ou continua, X alterna a câmera lenta e Start repete. Toque na linha do tempo para examinar um quadro.

## Técnicas

| Jutsu | MP | Uso |
|---|---:|---|
| Rasengan | 7 | Avança e atinge em cruz. |
| Chidori | 5 | Ignora cobertura e ganha 2 de dano na água. |
| Kage Bunshin | 7 | Duas cópias atacam. Uma absorve até 3 de dano direto nesta rodada. |
| Hiraishin | 6 | Teleporta para uma posição livre ao lado do alvo. |
| Corte de Vento | 4 | Atravessa a cobertura. |
| Bola de Fogo | 4 | Acende o terreno seco. |
| Muralha de Terra | 7 | Imobiliza em cruz. |
| Onda de Água | 7 | Atinge em cruz e apaga as chamas nas casas atingidas. |
| Descarga | 7 | Eletricidade em cruz. Carreiras que já tinham o desconto mantêm o custo de 5 MP. |
| Redemoinho | 5 | Puxa uma casa livre e prende o inimigo. |
| Selo de Invocação | 8 | Invoca um duplo temporário e atordoa o rival. |
| Lâminas de Metal | 4 | Corta um alvo e cria névoa. |
| Gelo Ascendente | 7 | Espalha névoa em cruz. |
| Erupção de Lava | 8 | Incendeia casas secas em cruz. |
| Aura Elemental | 6 | Explode em cruz e prepara a guarda. |
| Cura Elemental | 5 | Selecione a própria casa para recuperar até 4 PV. |

## Inventário e equipamentos

Abra **Meu herói → Equipamentos** ou **Mochila** na campanha. Use X ou espaço para filtrar, o direcional para navegar, A ou Enter para confirmar e B ou Esc para voltar. No toque, selecione o item e depois o botão da ficha. Toque num espaço do herói para localizar a peça.

A coluna **Peça** mostra o bônus do item. **Variação** mostra a diferença em relação ao que você usa. Selecione a peça equipada para retirá-la. O traje serve de base para as seis peças visíveis do conjunto. Trocas preservam os PV e MP gastos e podem exigir descanso.

As seis peças básicas começam na mochila. Vença 1, 3, 6, 10, 15 e 20 grupos na campanha para desbloquear, respectivamente, arma, faixa, armadura, botas, amuleto e anel raros.

## Saque e comércio

A cada vitória na campanha, cada inimigo derrotado tem uma chance de deixar uma das oito novas peças. A marca do grupo no mapa indica a maior raridade presente. Inimigos comuns começam com 16% de chance, raros com 42% e elites com 72%. Some 2 pontos percentuais por nível, até 95%. O nível somado ao bônus de raridade (0, 1 ou 2) libera a possibilidade de peças raras a partir de 3, épicas a partir de 6 e lendárias a partir de 9.

Na loja ou no mercado, toque em **Equipamentos** ou pressione X. Alterne entre Comprar e Vender com X. Selecione a peça e confirme duas vezes com A ou pelo botão da ficha. B cancela a confirmação. O preço de venda é metade do preço de compra mais cinco moedas por nível de reforço. O total inclui a unidade em uso. Retire a peça para vender a última cópia.

## Ferreiro e reforços

Em cada praça, toque no ferreiro junto à bigorna ou escolha **Destinos → Ferreiro**. X alterna entre armas e armaduras. Confira os custos e confirme duas vezes com A. B cancela. Para cada etapa, some quatro moedas por grau de raridade acima do básico.

| Reforço | Materiais | Moedas base | Ganho da arma | Ganho da armadura |
|---|---|---:|---|---|
| +1 | 2 âmbar | 12 | +1 ataque | +4 PV |
| +2 | 2 jade e 1 obsidiana | 26 | +1 magia | +1 defesa |
| +3 | 2 bordo e 2 cristal | 46 | +1 ataque | +4 PV |

Os ganhos se acumulam. A forja separa as cópias por nível e reforça uma unidade por vez. O herói equipa a melhor cópia do modelo escolhido. A loja vende primeiro a de menor reforço.

## Chefes de zona

Abra o mapa com X, escolha a região e pressione Y para marcar o chefe ou toque na coroa. A confirma o trajeto. Outros grupos podem interceptar a viagem. Os círculos escuros nos extremos indicam encontros difíceis. O marcador turquesa indica sua posição.

Cada chefe garante uma peça. Ao chegar à metade da vida, recupera MP, ganha um ponto de movimento e muda de técnica.

| Região | Chefe | Primeira fase | Segunda fase |
|---|---|---|---|
| Vale do Sol | Goro do Vale | Corte da Fornalha | Abalo de Bronze |
| Bosque da Névoa | Mika das Brumas | Flecha da Tempestade | Plumas da Noite |
| Passo de Pedra | Daigo de Pedra | Abalo de Bronze | Corte da Fornalha |
| Mata Rubra | Aya do Bordo | Plumas da Noite | Lua Escarlate |
| Serra do Trono | Rainha da Geada | Lua Escarlate | Flecha da Tempestade |

## Gráficos

Em **Opções → Gráficos**, alterne entre Original, Equilibrado e Alto. A escolha fica salva no aparelho. O modo Equilibrado calcula a iluminação volumétrica em 340 × 180 com seis amostras por raio. Alto usa 510 × 270 com doze amostras. Se o aparelho aquecer ou o ritmo cair, selecione Equilibrado ou Original.

A névoa, a luz e as partículas usam uma aproximação de profundidade das copas, personagens e relevos. Nas batalhas, o parallax usa o brilho da pintura para estimar a altura dos detalhes. A ondulação do chão nos impactos é visual. A Muralha de Terra continua alterando a altura real das casas.
