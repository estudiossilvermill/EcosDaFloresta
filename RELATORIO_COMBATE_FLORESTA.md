# Revisão do protótipo

- Cinco fases usam as camadas back, far e middle de Tall Forest Files e terreno derivado do tileset desse pacote. O fundo antigo não é usado nas cinco fases; recursos originais compartilhados foram mantidos para cenas legadas.
- Lio: orientação corrigida para sprite originalmente voltado à esquerda; ataque de espada em vez de jardinagem; janela de contato nos frames 2–3, bloqueio de deslocamento durante ataque, recuo e invulnerabilidade.
- Lenhadores: cena derivada do lenhador original com sprites Dwarf, quatro capatazes com vida progressiva, Guardião provisório na quinta fase. Chefes e ecos obrigatórios para liberar portal.
- Combate: consultas físicas retangulares contra hurtboxes Area2D, máscaras separadas, um acerto por alvo por golpe, morte e recuo.
- Tela cheia 16:9 com preservação de proporção.
- GDD não fornecido no ZIP; capatazes e valores são propostas. Guardião mantém arte provisória de cogumelo. Cenas legadas preservadas e não integram a campanha principal.
- Auditoria estática de caminhos e IDs das 19 cenas sem referências ausentes. Godot indisponível neste ambiente; compilação, alinhamento visual e balanceamento não testados.
