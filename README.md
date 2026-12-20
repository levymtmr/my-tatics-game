# Brasas Táticas
[Baixar o APK Android ARM64](https://github.com/levymtmr/my-tatics-game/releases/latest/download/brasas.apk)

Elimine a guarda rubra no Passo do Eclipse. Cada combatente pode andar até duas casas e agir uma vez. Use o direcional e A ou toque na casa azul e depois no inimigo destacado. O Oráculo também cura aliados em verde. B desfaz o movimento antes da ação. X aguarda. Y consulta a última versão e um segundo toque inicia o download pelo navegador. Abra o APK baixado e confirme Atualizar sem desinstalar.

Abra game/project.godot no Godot 4.5.1. No computador de desenvolvimento, bash build.sh usa o ambiente local indicado em env.sh e requer a chave privada original em .local. Em outro ambiente configure os caminhos do SDK, JDK e modelos ou use o editor com assinatura própria para uma instalação independente.

Para publicar, incremente version/code no preset e o limite data.code em main.gd, atualize a versão no projeto e preset, gere o APK e inclua o arquivo assinado com git add -f apk/brasas-VERSÃO.apk. Após o commit, envie main e a tag vVERSÃO. O GitHub Actions publica a release com o APK, SHA-256 e update.json.
