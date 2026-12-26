# Corrida 3D

Jogo de corrida 3D arcade para dispositivos móveis, desenvolvido em Godot 4 (GDScript).
Plataforma alvo: Android (APK). iOS previsto para fases futuras.

## Versão fixa do Godot

- **Godot 4.8** (última versão estável) — a versão será fixada no `project.godot` via `engine_version`.
- **Renderizador:** Compatibility (ideal para celulares intermediários e fracos; previsível também no Web para testes rápidos).
- **Linguagem:** GDScript.
- **Nada de HTML:** o produto final é o APK. A exportação Web serve apenas como preview de teste a partir da fase 1.

## Estrutura de pastas

A raiz do repositório corresponde a `res://` dentro do Godot.

```
.
├── .gitignore
├── LICENSE
├── README.md
├── CREDITOS.md
├── project.godot          (fase 1) versão fixa, renderizador Compatibility, cena principal
├── previa.sh              (fase 1+) exporta Web e sobe servidor privado do Codespace
│
├── scenes/                # cenas (.tscn)
│   ├── Main.tscn          # shell de transição entre telas
│   ├── Menu.tscn          # tela inicial
│   ├── Game.tscn          # cena da corrida (pista, carro, adversários, HUD)
│   ├── Pause.tscn         # overlay de pausa
│   ├── Result.tscn        # tela de resultado (posição, tempo, volta)
│   ├── Garage.tscn        # seleção, cores e rodas do carro
│   ├── Settings.tscn      # qualidade e inclinação
│   └── level/
│        ├── track.tscn    # pista
│        └── checkpoints/  # checkpoints de contagem de voltas
│
├── scripts/               # GDScript (.gd)
│   ├── autoload/
│   │   ├── GameManager.gd     # estado do jogo, voltas, posição, resultado
│   │   ├── AudioManager.gd    # sons e música
│   │   ├── InputTouch.gd      # botões de toque e inclinação (acelerômetro)
│   │   └── SaveData.gd        # configurações salvas em user://
│   ├── CarController.gd       # aceleração, freio e direção do jogador
│   ├── OpponentAI.gd          # comportamento simples dos 3 adversários
│   ├── Track.gd               # limites da pista e checkpoints
│   ├── HUD.gd                 # velocímetro, minimapa, cronômetro, posição, FPS
│   ├── CameraFollow.gd        # câmera atrás do carro
│   ├── Nitro.gd               # (fase 4) sistema de nitro
│   └── Drift.gd               # (fase 4) sistema de drift
│
├── assets/                # recursos com licença livre (ver CREDITOS.md)
│   ├── models/            # modelos leves (.glb/.obj)
│   ├── textures/
│   ├── audio/
│   └── fonts/
│
├── shaders/               # shaders leves de Compatibility (neon, sensação de velocidade)
│
└── export/                # presets de exportação (APKs/builds não versionados)
```

## Como as partes se conectam

1. `project.godot` define a versão do Godot, o renderizador Compatibility e a cena principal (`Main.tscn`).
2. `Main.tscn` é o shell do jogo: carrega e substitui `Menu`, `Game`, `Pause`, `Result`, `Garage` e `Settings`. Os autoloads permanecem vivos entre telas.
3. Os autoloads (singletons) — `GameManager`, `AudioManager`, `InputTouch`, `SaveData` — são acessíveis de qualquer cena; as cenas não se referem diretamente umas às outras.
4. Fluxo de jogo: `Menu` → `Game` (inicia corrida) → `Pause` pode sobrepor `Game` → fim da corrida abre `Result` → volta ao `Menu`.
5. `InputTouch` expõe botões virtuais (acelerar, frear, esquerda, direita, drift, nitro) e, opcionalmente, a leitura do acelerômetro (inclinação). `CarController` consome essa entrada.
6. `HUD.gd` lê `GameManager` (posição, volta, tempo) e `CarController` (velocidade, nitro) e desenha velocímetro, minimapa, cronômetro, posição e o contador de FPS.
7. `AudioManager` centraliza todo o áudio; as outras cenas só solicitam `play("nome")`.
8. `SaveData` grava e carrega qualidade, inclinação, som e progresso em `user://`.

## Versão exibida no jogo

O número da versão será mostrado na tela do jogo, lido da versão fixada em `project.godot` por um autoload de UI.

## Como testar (fase 0)

Nesta fase ainda não há código do jogo para executar. Verifique apenas:

- Os arquivos `.gitignore`, `README.md`, `CREDITOS.md` e `LICENSE` existem na raiz do repositório.
- A árvore de pastas acima está criada (pastas vazias marcadas com `.gitkeep`).
- Quando o Godot 4.8 estiver disponível, abra esta pasta como projeto no Godot e confirme que não há erros de importação.

A partir da fase 1, cada mudança será testada com um APK real instalado no celular, e para testes rápidos haverá uma exportação Web servida por `previa.sh` em uma porta privada do Codespace.

## Fases do projeto

0. **Plano:** estrutura de pastas e como as partes se conectam (esta fase — sem código ainda).
1. **APK mínimo pelo GitHub Actions:** um cubo numa pista, na horizontal. APK publicado em Releases, assinado sempre com a mesma chave (guardada nos Secrets). Ensino a instalar.
2. **Direção:** aceleração automática opcional, freio, botões de toque, câmera atrás e colisões.
3. **Corrida:** 3 voltas, cronômetro, 3 adversários, posição e resultado.
4. **Drift, nitro, velocímetro, minimapa e sensação de velocidade.**
5. **Menu, pausa, configurações (qualidade e inclinação) e sons.**
6. **Mapa do Rio:** orla, morros e Cristo ao fundo.
7. **Garagem:** 5 carros originais, sem marcas reais, com atributos, cores e rodas.
8. **Mapas de São Paulo (avenida à noite) e Salvador (inspirado no Pelourinho).**

## Regras de trabalho

- Uma fase por vez. Ao terminar, faço commit, explico o que testar e aguardo seu OK antes da próxima fase.
- Só digo que algo funciona se testei. O que não der para testar, aviso.
- Não adiciono o que não foi pedido na fase atual.
- Apenas recursos com licença livre, registrados em `CREDITOS.md`.
- Nunca são enviados senhas nem chaves ao repositório.

## Créditos e licença

- Motor: Godot 4 (licença MIT) — veja `CREDITOS.md`.
- Código e arte do jogo: criados para este projeto.
- Este projeto está sob a licença MIT — veja `LICENSE`.
