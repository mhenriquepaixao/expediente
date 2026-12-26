# Expediente

Um dia na TI: jogo de plataforma 2D com humor de escritório, feito em Godot 4.5.1.

**Jogar:** https://mhenriquepaixao.github.io/expediente/

## Pastas

- `jogo/`: projeto Godot completo (código, arte, sons e fase). Importe `jogo/project.godot` no Godot. Veja `jogo/LEIA-ME.md`.
- `site/`: versão web já exportada, publicada automaticamente no GitHub Pages a cada envio.
- `Dockerfile` e `nginx.conf`: para publicar a versão web no Coolify (Build Pack Dockerfile, porta 80, domínio com https).

Mudanças em `jogo/` só aparecem no site depois de exportar de novo para a web e atualizar `site/`.
