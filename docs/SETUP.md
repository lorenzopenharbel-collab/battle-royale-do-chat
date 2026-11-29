# Configuração no Roblox Studio

1. Instale o Rojo e a extensão Rojo para Roblox Studio.
2. Baixe/clonе este repositório para o computador.
3. Na pasta do projeto, execute `rojo serve`.
4. No Roblox Studio, conecte a extensão Rojo ao servidor local.
5. Sincronize usando `default.project.json`.
6. Use **Test > Start** com pelo menos dois jogadores para testar filas, arena, combate, tempestade e construção.

## Sistemas no protótipo
- Limite de 50 jogadores e filas independentes para Construção e Zero Construção.
- Interface de lobby, entrada/saída da fila e contagem regressiva.
- Ilha original gerada por código e arenas separadas por partida.
- Teleporte para arena, detecção de eliminação e encerramento da partida.
- Rifle inicial: pente de 24, reserva de 144, dano de 25 no corpo / 40 na cabeça.
- Escudo de 100 pontos: absorve o dano antes da vida.
- Tempestade com quatro fases, zona segura que diminui e dano fora dela.
- HUD com munição, vida e escudo.
- Construção no modo Construção: parede, piso e rampa, grade de 8 studs e rotação.
- Cada jogador começa com 500 de madeira; cada peça custa 10; limite de 60 peças por jogador.\n- Recursos coletáveis pelo mapa: árvores (25 madeira), rochas (20 pedra) e sucata (15 metal), usando E no prompt.
- O servidor valida modo, distância, área da ilha, recursos, limite e intervalo entre construções.

## Controles
- Clique esquerdo: disparar.
- R: recarregar.
- No modo Construção: 1 parede, 2 piso, 3 rampa, Q girar peça nova, F construir, G girar construção própria apontada e X destruir construção própria apontada.\n- E perto de árvores, rochas ou sucata: coletar material.
- Mire no local desejado pelo centro da tela.

## Limitações atuais
- Matchmaking apenas dentro do mesmo servidor Roblox; ainda não usa MemoryStoreService/TeleportService.
- Construção ainda não tem prévia fantasma, reparo ou seleção visual de peças.
- A tempestade e o balanceamento precisam de testes com vários clientes.
- O rifle não tem modelo 3D, animações, som ou efeitos.
- Ainda faltam inventário completo, salvamento, loja e progressão.
- Não publique sem testar os sistemas e revisar segurança/anti-exploit.

## Estrutura
- `src/ReplicatedStorage/Shared`: configurações compartilhadas.
- `src/ReplicatedStorage/Remotes`: eventos remotos criados em runtime.
- `src/ServerScriptService/Services`: lógica autoritativa do servidor.
- `src/StarterPlayer/StarterPlayerScripts`: interface e controles do cliente.
