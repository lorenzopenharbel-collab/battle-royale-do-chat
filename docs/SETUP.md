# Configuração no Roblox Studio

1. Instale o Rojo e a extensão Rojo para Roblox Studio.
2. Baixe/clonе este repositório para o computador.
3. Na pasta do projeto, execute `rojo serve`.
4. No Roblox Studio, conecte a extensão Rojo ao servidor local.
5. Sincronize usando `default.project.json`.
6. Use **Test > Start** com pelo menos dois jogadores para testar filas, arena e combate.

## Implementado no protótipo
- Limite de 50 jogadores e filas independentes para Construção e Zero Construção.
- Interface de lobby, entrada/saída da fila e contagem regressiva.
- Ilha original gerada por código, com 50 pontos de surgimento.
- Teleporte para arena, detecção de eliminação e encerramento da partida.
- Rifle inicial com pente de 24 disparos e 144 de reserva.
- Disparo por mira central, raycast no servidor e dano de 25 no corpo / 40 na cabeça.
- Recarga com tecla R.
- O servidor valida estado de partida, direção, cadência, munição e alvo.

## Controles de teste
- Clique esquerdo: disparar.
- R: recarregar.
- Mire pelo centro da tela.

## Limitações atuais
- Matchmaking apenas dentro do mesmo servidor Roblox; ainda não usa MemoryStoreService/TeleportService.
- O rifle é um protótipo sem modelo 3D, animações, som ou efeitos.
- O combate precisa de testes no Roblox Studio com vários clientes e ajustes de balanceamento.
- Ainda faltam escudo, tempestade, construção funcional, inventário, salvamento, loja e progressão.
- Não publique sem testar os sistemas e revisar segurança/anti-exploit.

## Estrutura
- `src/ReplicatedStorage/Shared`: configurações compartilhadas.
- `src/ReplicatedStorage/Remotes`: eventos remotos criados em runtime.
- `src/ServerScriptService/Services`: lógica autoritativa do servidor.
- `src/StarterPlayer/StarterPlayerScripts`: interface e controles do cliente.
