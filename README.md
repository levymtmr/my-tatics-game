# Brasas Táticas
[Baixar o APK Android ARM64](https://github.com/levymtmr/my-tatics-game/releases/latest/download/brasas.apk)

Em Opções, no início ou durante a pausa, ajuste a grade, a música e os efeitos. O campo 9 × 9 preserva os destaques de movimento e ataque com a grade desligada.

Em Campanha, escolha uma missão e três ninjas. Para trocar, toque em um aliado selecionado e escolha outro. As vitórias liberam missões e rendem pontos de domínio individuais para gastar no Dojo de jutsus. O progresso é salvo localmente.

Selecione um aliado pelo toque ou direcional e A. Escolha Mover, Ataque normal, Jutsus ou Aguardar. B volta. Ataque normal recupera 3 MP e Aguardar recupera 6 MP. No menu inicial, use Atualizações e abra o APK baixado para atualizar sem desinstalar.
Abra game/project.godot no Godot 4.5.1. No computador de desenvolvimento, bash build.sh usa o ambiente local indicado em env.sh e requer a chave privada original em .local. Em outro ambiente configure os caminhos do SDK, JDK e modelos ou use o editor com assinatura própria para uma instalação independente.

Para publicar, incremente version/code no preset e o limite data.code em main.gd, atualize a versão no projeto e preset, gere o APK e inclua o arquivo assinado com git add -f apk/brasas-VERSÃO.apk. Envie o commit à main. O workflow cria a tag vVERSÃO. O GitHub Actions publica a release com o APK, SHA-256 e update.json.

[Histórico de versões](CHANGELOG.md)
