# Cloud Security & Identity — Microsoft Entra ID

Laboratorio de identidade em nuvem voltado a fundamentos de IAM para nivel junior: usuarios e grupos, MFA, Conditional Access e auditoria de sign-ins com Microsoft Graph.

## Arquitetura

![Arquitetura do laboratorio](docs/architecture.jpg)

```text
+--------------------------+
| Administrador do tenant  |
| MFA habilitado           |
+------------+-------------+
             | Portal / Microsoft Graph
             v
+------------+-------------+
| Microsoft Entra ID       |
| Usuarios e grupos        |
| Conditional Access       |
| Sign-in e audit logs     |
+------------+-------------+
             |
      +------+------+
      |             |
      v             v
 Aplicacao SaaS   Cliente remoto
 MFA + policy     MFA + policy
```

O laboratorio usa um tenant de desenvolvimento ou de avaliacao autorizado. A aplicacao das politicas deve ser feita em modo report-only e validada com uma conta de teste antes de qualquer bloqueio. Mantenha uma conta de emergencia excluida das politicas e protegida por credenciais independentes.

## Escopo

- Criar usuarios e grupos de laboratorio sem privilegios administrativos desnecessarios;
- exigir MFA para usuarios de teste;
- revisar Conditional Access em modo report-only antes de habilitar;
- consultar resultados de sign-in e registrar o estado de avaliacao das politicas;
- exportar evidencias minimizadas por Microsoft Graph.

## Baseline de politicas

As politicas e criterios estao em [`policies/identity-baseline.md`](policies/identity-baseline.md). As regras sao documentadas para configuracao e revisao no portal, nao habilitadas automaticamente por scripts.

## Coleta de evidencias

O coletor [`scripts/Export-EntraEvidence.ps1`](scripts/Export-EntraEvidence.ps1) conecta-se ao Microsoft Graph com permissoes de leitura, consulta Conditional Access e sign-ins do periodo e grava CSVs em `evidence/collected/`.

Requisitos:

- Windows PowerShell 7 ou PowerShell 7;
- modulo `Microsoft.Graph.Authentication`;
- modulo `Microsoft.Graph.Identity.SignIns`;
- tenant com permissao para consultar logs;
- consentimento delegado para `AuditLog.Read.All` e `Policy.Read.All`.

Instalacao e execucao:

```powershell
Install-Module Microsoft.Graph.Authentication, Microsoft.Graph.Identity.SignIns -Scope CurrentUser
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
.\scripts\Export-EntraEvidence.ps1 -DaysBack 7
```

O login e interativo. O coletor nao cria usuarios, nao altera politicas e nao grava tokens. Os sign-ins sao exportados sem IP, nome ou identificador do usuario. Os arquivos coletados ficam ignorados pelo Git por conterem informacoes do tenant.

Retencao e acesso aos logs dependem da licenca, configuracao e permissao do tenant. Para Conditional Access, valide os requisitos de licenciamento Microsoft Entra ID P1/P2 vigentes para sua conta antes de criar ou habilitar politicas.

## Validacao

1. Criar uma conta de teste sem funcao administrativa e um grupo dedicado;
2. registrar os metodos MFA e confirmar a autenticacao interativa;
3. criar uma politica Conditional Access em report-only para o grupo;
4. executar um sign-in de teste e consultar o resultado no portal;
5. executar o coletor e conferir o CSV e a politica exportada;
6. revisar exclusoes de emergencia, escopo e impacto antes de habilitar a politica.

| Controle | Evidencia verificavel |
|---|---|
| MFA | Metodo registrado e evento de sign-in com requisito de autenticacao |
| Conditional Access | Estado da politica e resultado da avaliacao no sign-in |
| Auditoria | Evento com data, aplicacao, resultado e estado de Conditional Access |
| Menor privilegio | Conta de teste sem funcao administrativa |

## Evidencia visual

Adicione capturas do tenant apos a execucao dos testes:

- `docs/entra-users-mfa.png` — usuario de teste, metodos MFA e identificadores sensiveis ocultos;
- `docs/conditional-access-report-only.png` — politica em report-only e escopo aplicado;
- `docs/sign-in-logs.png` — sign-in de teste e resultado da avaliacao.

As capturas publicadas em `docs/` ocultam identificadores de conta e tenant, enderecos, IDs e valores de metodos de recuperacao. As imagens originais fornecidas ficam em `evidence/imagens/`, ignoradas pelo Git.

## Estrutura

```text
entra-id-identity-security-lab/
├── README.md
├── policies/
│   └── identity-baseline.md
├── scripts/
│   └── Export-EntraEvidence.ps1
├── evidence/
│   ├── collected/       # saidas locais, ignoradas pelo Git
│   └── imagens/         # imagens originais, ignoradas pelo Git
└── docs/
    ├── architecture.jpg
    ├── entra-users-mfa.png
    ├── conditional-access-report-only.png
    └── sign-in-logs.png
```
