# Baseline de identidade — Microsoft Entra ID

## Grupos e funcoes

- Usar grupo dedicado para usuarios do laboratorio;
- manter contas de teste sem funcoes administrativas;
- atribuir funcoes administrativas somente a contas administrativas separadas;
- revisar associacoes e remover acessos ao encerrar o laboratorio.

## MFA

- Exigir MFA para a conta de teste;
- registrar os metodos permitidos no tenant;
- validar o fluxo em uma sessao privada e confirmar o evento de autenticacao;
- manter metodos de recuperacao protegidos e fora do repositorio.

## Conditional Access

1. Criar politica com nome que identifique o objetivo e o grupo de teste;
2. exigir MFA para aplicacoes em nuvem selecionadas;
3. definir a politica inicialmente em **Report-only**;
4. excluir a conta de emergencia monitorada;
5. revisar sign-ins e impacto antes de mudar para **On**;
6. testar com usuario de baixa permissao e manter procedimento de rollback.

Conditional Access requer licenciamento compativel. Confirmar a disponibilidade no tenant antes de configurar ou habilitar.

## Auditoria

- Consultar sign-in logs e audit logs somente com permissoes de leitura;
- correlacionar data/hora, aplicacao, resultado e estado de Conditional Access;
- minimizar dados pessoais nas exportacoes;
- armazenar as evidencias localmente e removê-las de qualquer compartilhamento publico;
- respeitar a retencao de logs disponivel no tenant.

## Cenarios de validacao

| Cenario | Resultado esperado |
|---|---|
| Usuario de teste autentica em aplicacao incluida | Sign-in registrado; politica avaliada; MFA solicitado conforme politica |
| Usuario de teste avaliado em report-only | O resultado da politica aparece sem bloquear acesso |
| Usuario sem escopo da politica autentica | Politica nao deve atingir usuario fora do grupo |
| Conta de emergencia monitorada autentica | Exclusao documentada e evento visivel nos logs |
