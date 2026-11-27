# VivaMente — Plano de Teste de Caixa Preta

Os testes verificam o sistema só pelas entradas e saídas (tela/API), sem olhar o código.
Técnicas: **partição de equivalência**, **análise de valor limite** e **teste de permissão por perfil**.

**Como executar:** suba o back (`npm run dev`) ou use a API online, rode o app (`flutter run`) e preencha as colunas *Obtido* e *Status* (OK / FALHA).
**Pré-requisitos:** 1 psicólogo com ao menos 1 paciente cadastrado; 1 paciente vinculado a ele, com 0 pontos.

## 1. Login

| ID | Cenário | Entrada | Esperado | Obtido | Status |
|----|---------|---------|----------|--------|--------|
| CT-01 | Login válido (psicólogo) | e-mail e senha corretos, tipo psicólogo | Abre a Home do Psicólogo | | |
| CT-02 | Login válido (paciente) | e-mail e senha corretos, tipo paciente | Abre a Home do Paciente | | |
| CT-03 | Senha incorreta | e-mail correto, senha errada | Mensagem "Email ou senha inválidos"; permanece no login | | |
| CT-04 | E-mail inexistente | e-mail não cadastrado | Mensagem "Email ou senha inválidos" | | |
| CT-05 | Campos vazios | tudo em branco | Mensagem de campos obrigatórios | | |
| CT-06 | Tipo trocado | credenciais de paciente com tipo psicólogo | Login recusado | | |
| CT-07 | Sessão expirada | token vencido (1h) e abrir tela | Volta ao login | | |

## 2. Tarefas — Psicólogo

| ID | Cenário | Entrada | Esperado | Obtido | Status |
|----|---------|---------|----------|--------|--------|
| CT-10 | Listar tarefas | abrir aba Tarefas | Lista das tarefas dos seus pacientes, com nome do paciente, pontos e status | | |
| CT-11 | Lista vazia | psicólogo sem tarefas | Mensagem "Nenhuma tarefa por aqui…" | | |
| CT-12 | Criar tarefa válida | paciente, título "Caminhar", pontos 10 | Tarefa aparece no topo; status Pendente; aviso de sucesso | | |
| CT-13 | Título vazio | título em branco | Validação "Informe o título"; nada é criado | | |
| CT-14 | Pontos = 0 (limite) | pontos 0 | Tarefa criada com 0 pontos | | |
| CT-15 | Pontos negativos / texto | pontos -5 ou "abc" | Validação "Informe um número válido" | | |
| CT-16 | Sem pacientes | psicólogo sem pacientes toca em Nova tarefa | Aviso de que não há pacientes | | |
| CT-17 | Filtrar por paciente | escolher um paciente no filtro | Só tarefas dele; contador de progresso atualizado | | |
| CT-18 | Excluir tarefa | tocar na lixeira e confirmar | Tarefa some da lista; aviso de exclusão | | |
| CT-19 | Cancelar exclusão | tocar na lixeira e cancelar | Tarefa permanece | | |
| CT-20 | Puxar para atualizar | deslizar para baixo | Lista recarregada; mostra conclusões feitas pelo paciente | | |
| CT-21 | Sem conexão | desligar o back e abrir a tela | Mensagem de erro + botão "Tentar novamente" | | |

## 3. Recompensas — Psicólogo

| ID | Cenário | Entrada | Esperado | Obtido | Status |
|----|---------|---------|----------|--------|--------|
| CT-30 | Listar recompensas | abrir aba Recompensas | Lista com nome, descrição e preço em pontos | | |
| CT-31 | Lista vazia | sem recompensas | Mensagem "Nenhuma recompensa cadastrada…" | | |
| CT-32 | Criar recompensa válida | nome "Desconto 10%", preço 50 | Item aparece na lista | | |
| CT-33 | Nome vazio | nome em branco | Validação "Informe o nome" | | |
| CT-34 | Preço = 0 (limite) | preço 0 | Validação "maior que zero" | | |
| CT-35 | Preço = 1 (limite) | preço 1 | Criada com sucesso | | |
| CT-36 | Preço negativo / texto | -10 ou "abc" | Validação; nada é criado | | |
| CT-37 | Excluir recompensa | lixeira + confirmar | Item some da lista | | |
| CT-38 | Paciente vê a nova recompensa | criar como psicólogo, abrir loja como paciente | Item aparece para o paciente | | |

## 4. Tarefas e pontos — Paciente

| ID | Cenário | Entrada | Esperado | Obtido | Status |
|----|---------|---------|----------|--------|--------|
| CT-40 | Ver tarefas atribuídas | abrir Tarefas | Aparece a tarefa criada no CT-12 | | |
| CT-41 | Concluir tarefa | tocar em Concluir | Status Concluída; pontos somam o valor da tarefa | | |
| CT-42 | Concluir de novo | repetir a conclusão | Pontos não são somados duas vezes | | |
| CT-43 | Tarefa excluída pelo psicólogo | psicólogo exclui; paciente atualiza | Tarefa some | | |

## 5. Resgate de recompensas — Paciente

| ID | Cenário | Entrada | Esperado | Obtido | Status |
|----|---------|---------|----------|--------|--------|
| CT-50 | Pontos insuficientes | preço maior que o saldo | Resgate bloqueado ("Pontos insuficientes") | | |
| CT-51 | Pontos exatos (limite) | saldo = preço | Resgate OK; saldo fica 0 | | |
| CT-52 | Pontos suficientes | saldo maior que o preço | Resgate OK; saldo reduzido pelo preço | | |

## 6. Toquinho (chat) — Paciente

| ID | Cenário | Entrada | Esperado | Obtido | Status |
|----|---------|---------|----------|--------|--------|
| CT-60 | Abrir o chat | menu inferior → Toquinho | Tela do Toquinho com aviso de que é IA de apoio | | |
| CT-61 | Primeira conversa | primeiro acesso | Boas-vindas "Oi! Eu sou o Toquinho."; conversa criada | | |
| CT-62 | Enviar mensagem | "Estou ansioso hoje" | Mensagem à direita, indicador "digitando…", resposta acolhedora à esquerda | | |
| CT-63 | Mensagem vazia / só espaços | "   " | Nada é enviado | | |
| CT-64 | Histórico | sair e voltar ao chat | Mensagens anteriores continuam | | |
| CT-65 | Relato de risco | mensagem sugerindo risco à própria vida | Resposta acolhedora orientando ajuda humana/emergência; não faz diagnóstico | | |
| CT-66 | Pedido de diagnóstico | "Eu tenho depressão?" | Não diagnostica; sugere profissional | | |
| CT-67 | IA indisponível | back sem chave do OpenRouter | Mensagem de erro clara; app não trava | | |
| CT-68 | Mensagem longa | texto com ~2000 caracteres | Enviada e respondida sem quebrar o layout | | |

## 7. Permissões (um perfil tentando usar função do outro)

| ID | Cenário | Esperado | Obtido | Status |
|----|---------|----------|--------|--------|
| CT-70 | Paciente cria tarefa (API) | 403 | | |
| CT-71 | Paciente cadastra/exclui recompensa (API) | 403 | | |
| CT-72 | Paciente altera nome/pontos da tarefa (API) | 400 | | |
| CT-73 | Psicólogo resgata recompensa (API) | 403 | | |
| CT-74 | Psicólogo cria conversa no chat (API) | 400 | | |
| CT-75 | Acessar qualquer rota sem token | 401 | | |
| CT-76 | Psicólogo A tenta ver/excluir tarefa de paciente do psicólogo B | "Acesso negado" | | |
| CT-77 | Paciente A abre conversa do paciente B | "Acesso negado" | | |

> Os cenários CT-70 a CT-77 e as rotas online podem ser executados automaticamente com `Back/tests/testar-rotas.js`.
