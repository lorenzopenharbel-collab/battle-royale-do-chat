# Configuração no Roblox Studio

1. Instale o Rojo e a extensão Rojo para Roblox Studio.
2. Baixe/clonе este repositório para o computador.
3. Na pasta do projeto, execute `rojo serve`.
4. No Roblox Studio, conecte a extensão Rojo ao servidor local.
5. Sincronize usando `default.project.json`.
6. Use **Test > Start** com pelo menos dois jogadores para testar filas, arena, combate e tempestade.

## Implementado no protótipo
- Limite de 50 jogadores e filas independentes para Construção e Zero Construção.
- Interface de lobby, entrada/saída da fila e contagem regressiva.
- Ilha original gerada por código, com pontos de surgimento.
- Partidas em arenas separadas espacialmente para evitar sobreposição entre modos.
- Teleporte para arena, detecção de eliminação e encerramento da partida.
- Rifle inicial com pente de 24 disparos e 144 de reserva.
- Disparo por mira central, raycast no servidor e dano de 25 no corpo / 40 na cabeça.
- Escudo de 100 pontos: absorve o dano antes da vida.
- Tempestade com quatro fases, redução gradual da zona segura e dano crescente fora dela.
- HUD com munição, vida e escudo.

## Controles de teste
- Clique esquerdo: disparar.
- R: recarregar.
- Mire pelo centro da tela.

## Limitações atuais
- Matchmaking apenas dentro do mesmo servidor Roblox; ainda não usa MemoryStoreService/TeleportService.
- A tempestade e a zona segura são um primeiro balanceamento e precisam de testes com vários clientes.
- O rifle é um protótipo sem modelo 3D, animações, som ou efeitos.
- Ainda faltam construção funcional, inventário, salvamento, loja e progressão.
- Não publique sem testar os sistemas e revisar segurança/anti-exploit.

## Estrutura
- `src/ReplicatedStorage/Shared`: configurações compartilhadas.
- `src/ReplicatedStorage/Remotes`: eventos remotos criados em runtime.
- `src/ServerScriptService/Services`: lógica autoritativa do servidor.
- `src/StarterPlayer/StarterPlayerScripts`: interface e controles do cliente.
