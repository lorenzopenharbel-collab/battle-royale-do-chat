# Configuração no Roblox Studio

1. Instale o Rojo e a extensão Rojo para Roblox Studio.
2. Baixe/clonе este repositório para o computador.
3. Na pasta do projeto, execute `rojo serve`.
4. No Roblox Studio, conecte a extensão Rojo ao servidor local.
5. Sincronize usando `default.project.json`.
6. Use **Test > Start** com pelo menos dois jogadores para testar as filas.

## O que já funciona no código
- Configuração compartilhada com limite de 50 jogadores.
- Duas filas independentes: Construção e Zero Construção.
- Interface inicial com botões para entrar e sair da fila.
- Validação de modo e de jogador no servidor.
- Contagem regressiva local quando há pelo menos dois jogadores na fila.

## Limitações atuais
- O matchmaking ainda funciona apenas dentro do mesmo servidor Roblox.
- Ao terminar a contagem, o sistema informa que a fila está pronta; a arena ainda não foi criada e ninguém é teleportado.
- Ainda faltam mapa, spawn, armas, inventário, tempestade, construção, salvamento, loja e sistemas de progressão.
- Antes de publicar, implementar e testar validações remotas, teleporte entre servidores e proteção contra exploração.

## Estrutura
- `src/ReplicatedStorage/Shared`: configurações compartilhadas.
- `src/ReplicatedStorage/Remotes`: documentação dos eventos remotos criados pelo servidor.
- `src/ServerScriptService/Services`: serviços de lógica autoritativa.
- `src/StarterPlayer/StarterPlayerScripts`: interface e controladores do cliente.
