# Tatical Ninjas
[Baixar o APK Android ARM64](https://github.com/levymtmr/my-tatics-game/releases/latest/download/brasas.apk)

Em **Criar ninja**, personalize o sétimo integrante, escolha duas técnicas e salve. Use **Duelo solo** para treiná-lo ou substitua um aliado na formação da campanha. O **Compêndio** mostra efeitos, custos e usuários. Veja também o [guia de combate](GUIA.md).
Em Opções, no início ou durante a pausa, ajuste a grade, a música e os efeitos. Os mapas preservam os destaques de movimento e ataque com a grade desligada.

Em Campanha, escolha uma missão. Arraste os retratos até as posições azuis ou toque no ninja e na posição. Toque em um inimigo para inspecionar sua área de ameaça. Inicie com três aliados. Cada missão salva sua última formação. As vitórias liberam missões e rendem pontos de domínio individuais para gastar no Dojo de jutsus. O progresso é salvo localmente.

Selecione um aliado pelo toque ou direcional e A. Escolha Mover, Ataque normal, Jutsus ou Respirar e guardar. B volta. Ataque normal recupera 3 MP e Respirar recupera 3 ou 6 MP.

## Atualizações no Android

Instale a 0.8.0 ou mais recente sobre a versão anterior. No menu inicial, toque em **Atualizações** e depois em **Baixar** quando uma versão nova estiver disponível. O jogo baixa e verifica o arquivo. Toque em **Instalar** e confirme a atualização no Android. Se o sistema solicitar autorização para essa fonte, volte ao jogo após autorizar e toque em **Instalar**. Não desinstale o jogo para manter a carreira.

## Compilação

O módulo em android/ usa o [AndroidRuntime e JavaClassWrapper do Godot](https://docs.godotengine.org/en/4.5/tutorials/platform/android/javaclasswrapper_and_androidruntimeplugin.html). Use bash build.sh para preparar o modelo local antes da exportação. Defina ANDROID_JAR para o android.jar do SDK 35 em outro computador.

Abra game/project.godot no Godot 4.5.1. No computador de desenvolvimento, bash build.sh usa o ambiente local indicado em env.sh e requer a chave privada original em .local. Em outro ambiente configure os caminhos do SDK, JDK e modelos ou use o editor com assinatura própria para uma instalação independente.

Para publicar, incremente version/code no preset, atualize a versão no projeto e preset, gere o APK e inclua o arquivo assinado com git add -f apk/brasas-VERSÃO.apk. Envie o commit à main. O workflow cria a tag vVERSÃO. O GitHub Actions publica a release com o APK, SHA-256 e update.json.

[Histórico de versões](CHANGELOG.md)
