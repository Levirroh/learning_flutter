# items_supabase

Minha Lista, conforme Aula 10. Mantidas as páginas, modelo Item, formulário
ItemFormPageState e card existentes. O serviço ItemService concentra o CRUD.

## Executar

Preserve seu supabase_config.json local com SUPABASE_URL e
SUPABASE_PUBLISHABLE_KEY (somente chave publicável, nunca secret/service_role).

(obs: O projeto pode ser iniciado com flutter run, o abaixo é para caso queira um arquivo específico.)


```powershell
flutter pub get
flutter run --dart-define-from-file=supabase_config.json
flutter analyze
flutter test
```

A inicialização padrão do SDK persiste/restaura a sessão. A tela inicial acompanha
as mudanças de autenticação e remove as rotas da conta anterior ao sair.
O formulário só retorna sucesso depois de persistir no banco. Falhas mantêm o
nome digitado para tentar novamente. A lista pode ser atualizada pelo botão Atualizar.

## Supabase (configuração externa)

1. Antes de testar CRUD, valide URL/chave, cadastro, confirmação de e-mail,
   login e logout, conforme slide 30.
2. Se items ainda não existe, executar database/setup.sql no SQL Editor.
   O script é transacional e corresponde aos slides 12-15. Não recria nem
   apaga tabela existente: se ela já existe, executar database/verify.sql
   (somente leitura) e comparar colunas, constraints, grants e quatro políticas.
3. Conferir RLS ativo, acesso CRUD apenas a authenticated e nenhuma política
   permissiva adicional que libere linhas de outras contas. UPDATE deve ter
   USING e WITH CHECK com auth.uid() = user_id. Não desabilitar RLS.
4. Conferir Data API/schema public e provedor Email com cadastro permitido.
   Com Confirm Email ativo, confirmar no e-mail antes do login. Não é necessário
   desabilitar essa proteção para usar o app.

Não houve alteração remota do banco nem verificação administrativa do Supabase.
O guia.md original foi preservado como referência; suas caixas marcadas não
substituem a verificação do backend real.

## Validação manual com duas contas (slides 30-31)

- Conta A: cadastrar, confirmar e-mail se solicitado, entrar, adicionar
  Meu registro A, editar, atualizar a lista, fechar/reabrir o app e verificar
  sessão e dados restaurados. Excluir outro item e confirmar a persistência.
- Sair, entrar com B e verificar que Meu registro A não aparece.
- Pela Data API usando o JWT de B e o ID real do item de A, tentar SELECT,
  UPDATE e DELETE desse item: nenhuma linha de A pode ser retornada/alterada.
  Tentar INSERT com user_id de A e transferir um item de B para A via UPDATE:
  ambas as tentativas devem falhar por RLS. Sem sessão, não pode acessar items.
- Voltar à conta A e conferir que seu registro continua intacto.
- Sem conexão, conferir mensagens, carregamento e nova tentativa; o formulário
  deve manter o texto após falha de gravação.

Testes automatizados usam respostas simuladas, sem credenciais reais. Eles não
comprovam políticas RLS, envio de e-mail ou persistência real no dispositivo.
