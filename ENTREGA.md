# O que foi feito nesta entrega

## Pendências
1. **Tela de tarefas (Psicólogo)** — `mobile/vivamente/lib/screens/psicologo/tarefas_psicologo.dart`
2. **Tela de recompensas (Psicólogo)** — `mobile/vivamente/lib/screens/psicologo/recompensas_psicologo.dart`
3. **Toquinho (Paciente)** — a tela já existia, mas não era acessível. Agora tem o item "Toquinho" no menu inferior do paciente (`widgets/menu.dart`, `Paciente/home.dart`) e rolagem automática no chat.
4. **Teste de caixa preta** — `Documentos/Plano_Teste_Caixa_Preta.md` (60+ casos)
5. **Testar rotas (online)** — `Back/tests/testar-rotas.js` (script pronto; veja o cabeçalho para usar)

## Alterações em arquivos existentes
- `services/api_service.dart`: novos métodos (criar/excluir tarefa, listar/criar/excluir recompensa) e `baseUrl` configurável com `--dart-define=API_BASE_URL=...` (padrão continua `http://localhost:3000`).
- `screens/psicologo/home_psicologo.dart`: menu inferior com Início / Tarefas / Recompensas.

## Observações
- O código Flutter não foi compilado nem executado aqui (sem Flutter SDK), rode `flutter pub get` e `flutter analyze` antes.
- O script de rotas não foi executado contra a API online (sem acesso à internet no ambiente).
- O `VivaMente/Back/README`/`lib/README_LIB.txt` mencionam que não existe `POST /paciente/checkin`, mas ele existe no back; o app ainda não usa essa rota.
