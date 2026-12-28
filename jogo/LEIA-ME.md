# Expediente

Um dia na TI: jogo de plataforma 2D feito em Godot 4.5.1.

Abrir: no Godot, clique em Importar e escolha `project.godot`. F5 joga.

## Controles
Setas ou A/D andam, Shift corre, Espaço pula, E ou Enter faz a tarefa, Esc pausa, F11 tela cheia.

## Onde mexer
- `fases/fase1.txt`: mapa em texto. A legenda das letras fica no topo de `scripts/fase.gd`.
- `scripts/jogador.gd`: velocidade, gravidade e altura do pulo (constantes no topo).
- `scripts/fase.gd`: relógio, falas dos colegas, placas, pensamentos, setores e pontuação.
- `scripts/freira.gd`: frases, passeio e tempo de proteção das freiras. A letra n no mapa marca onde elas ficam.
- `scripts/abertura.gd`: chegada do Marcio (elevador, Marcia, mochila, café e descompressão), com as falas no topo.
- `scripts/nelci.gd`: a Nelci da limpeza, com falas, passeio e o lixo que ela recolhe. Letra N no mapa.
- `scripts/loira.gd`: velocidade, pedidos e desculpas dela. R e L no mapa marcam onde ela aparece.
- `sons/chamada.wav`: toque da chamada de vídeo. Também pode ser trocado por outro WAV com o mesmo nome.
- `sons/rogerio.wav`: o grito. Pode trocar por uma gravação sua, com o mesmo nome.
- `scripts/minijogo.gd`: os cinco minijogos.
- `arte/`: imagens PNG. `jogador.png` tem 9 quadros de 24x32.
- `ferramentas/`: scripts Python que geram arte, sons e fase. `gerar_fase.py` sobrescreve o `fase1.txt`.

Teste automático: `godot --headless --fixed-fps 60 --path . res://testes/robo.tscn`

Fonte: Jersey 10, licença SIL OFL (`fontes/LICENCA_OFL.txt`).
