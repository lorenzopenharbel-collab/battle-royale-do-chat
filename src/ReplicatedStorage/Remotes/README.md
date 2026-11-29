# Remote events

Os RemoteEvents de matchmaking são criados pelo servidor no início da experiência:
- `QueueRequest`: cliente solicita entrar/sair de uma fila.
- `MatchStatus`: servidor informa estado, fila, contagem e mensagens.

O servidor valida todos os pedidos. Nunca confie em modo, contagem ou estado enviados pelo cliente.
