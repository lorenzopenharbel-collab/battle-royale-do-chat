# Configuração no Roblox Studio

1. Instale o Rojo e a extensão Rojo para Roblox Studio.
2. Baixe/clonе este repositório para o computador.
3. Na pasta do projeto, execute `rojo serve`.
4. No Roblox Studio, conecte a extensão Rojo ao servidor local.
5. Sincronize usando `default.project.json`.
6. Use **Test > Start** com pelo menos dois jogadores para testar as filas e a arena.

## Implementado no protótipo
- Configuração compartilhada com limite de 50 jogadores.
- Filas independentes para Construção e Zero Construção.
- Interface de lobby para entrar e sair das filas.
- Contagem regressiva de 20 segundos.
- Serviço de arena que gera uma ilha original simples por partida.
- Pontos de surgimento distribuídos ao redor da ilha.
- Teleporte dos participantes para a arena.
- Eliminação detectada pela morte do personagem e encerramento quando resta um jogador.
- Retorno dos participantes ao lobby ao final.

## Limitações atuais
- Matchmaking apenas dentro do mesmo servidor Roblox; ainda não usa MemoryStoreService/TeleportService.
- A arena é gerada por blocos e é apenas um mapa-base de teste.
- Ainda faltam armas, inventário, dano de combate, tempestade, construção real, salvamento, loja e progressão.
- O protótipo precisa ser testado no Roblox Studio com vários clientes antes de qualquer publicação.
- O sistema de combate e as regras de vitória ainda precisam de testes adicionais.

## Estrutura
- `src/ReplicatedStorage/Shared`: configurações compartilhadas.
- `src/ReplicatedStorage/Remotes`: pasta reservada para eventos remotos.
- `src/ServerScriptService/Services`: serviços de lógica autoritativa.
- `src/StarterPlayer/StarterPlayerScripts`: interface e controladores do cliente.
