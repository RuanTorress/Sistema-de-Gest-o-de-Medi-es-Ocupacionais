# RTorres — Sistema de Gestão de Medições Ocupacionais

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![License](https://img.shields.io/badge/License-Proprietary-red)](#licença)

## Visão Geral

**RTorres** é uma aplicação multiplataforma desenvolvida em **Flutter/Dart** voltada para o gerenciamento de medições de higiene ocupacional — abrangendo avaliações de **ruído (dosimetria)** e **exposição química** — com arquitetura **offline-first**, sincronização bidirecional com backend REST e captura de evidências em campo (fotos e assinaturas digitais).

O sistema foi projetado para atender equipes de engenharia de segurança do trabalho e laboratórios de análise ocupacional, oferecendo CRUD completo de empresas, funcionários, equipamentos e medições, além de exportação de relatórios em formato Excel.

---

## Stack Tecnológica

| Camada | Tecnologia | Finalidade |
|---|---|---|
| **Framework** | Flutter 3.x + Dart ≥3.0 | UI multiplataforma (Android, iOS, Web, Windows, Linux, macOS) |
| **State Management** | MobX + `flutter_mobx` | Reatividade granular com observables, actions e code generation |
| **Routing & DI** | `flutter_modular` ^5.0.3 | Injeção de dependência modular e roteamento declarativo com lazy-loading |
| **Persistência Local** | Drift (SQLite) + `drift_sqflite` | ORM type-safe com DAOs, migrations e queries reativas |
| **HTTP Client** | Dio ^5.9.0 | Interceptors, retry logic, comunicação com API REST |
| **Sync Engine** | Custom (Outbox Pattern) | Push/Pull periódico (2 min) + auto-sync on connectivity change |
| **UI/UX** | Material Design 3 + Google Fonts (Inter) | Design system consistente com tema customizado |
| **Evidências** | `image_picker` + `signature` | Captura de fotos via câmera/galeria e assinatura digital em canvas |
| **Exportação** | `excel` + `share_plus` | Geração e compartilhamento de planilhas `.xlsx` |
| **Validação** | Custom validators (CNPJ, CPF) | Algoritmo de dígitos verificadores e máscaras de input |
| **Conectividade** | `connectivity_plus` | Monitoramento de status de rede para sync automático |

---

## Arquitetura

### Modular Architecture

Cada feature é encapsulada em um **módulo independente** (`flutter_modular`), seguindo o padrão de separação `pages/`, `stores/`, `services/`:

```
lib/
├── main.dart
└── app/
    ├── app_module.dart              # Root Module — DI bindings + route tree
    ├── data/
    │   ├── local/                   # Drift DB schema, DAOs, generated files (.g.dart)
    │   ├── repository/              # MedicoesRepository (offline-first + sync logic)
    │   └── mock_data.dart           # In-memory mock data para desenvolvimento
    ├── models/                      # Domain entities (Company, User, Funcionario, Equipamento, Medicao)
    ├── modules/
    │   ├── auth/                    # Autenticação (login via email/CPF + senha)
    │   ├── home/                    # Dashboard principal com trigger de SyncBoot
    │   ├── empresas/                # CRUD de empresas (CNPJ, endereço)
    │   ├── funcionarios/            # Gestão de funcionários (setor, GHE, cargo, matrícula)
    │   ├── equipamentos/            # Cadastro de equipamentos (calibração, certificados)
    │   ├── medicoes/                # Workflow de medições (seleção empresa → funcionário → formulário)
    │   ├── ruido/                   # Módulo de dosimetria de ruído
    │   ├── quimica/                 # Módulo de exposição química
    │   ├── medicos/                 # Avaliações médicas
    │   └── admin/                   # Gestão de usuários e permissões (admin/user)
    ├── sync/                        # SyncEngine (timer periódico + connectivity listener)
    ├── theme/                       # Material 3 theme com paleta verde customizada
    ├── utils/                       # AuthGuard, Env config, Validators, ApiException
    └── widgets/                     # Componentes compartilhados (PageShell)
```

### Padrões de Projeto Implementados

- **Offline-First com Outbox Pattern**: writes vão para o SQLite local + fila de outbox; push assíncrono para o servidor com resolução de conflitos **server-wins** (HTTP 409).
- **Repository Pattern**: abstração sobre a camada de dados local e remota via `MedicoesRepository`.
- **Reactive State Management (MobX)**: stores com `@observable`, `@action` e `@computed`; UI rebuilda via `Observer` widgets.
- **Route Guard**: `AuthGuard` intercepta navegação e redireciona usuários não autenticados para `/login`.
- **Dependency Injection**: singletons globais (`AuthService`, `AuthStore`, `AppDatabase`, `SyncEngine`) registrados no `AppModule`; dependências de módulo com escopo local.

### Fluxo de Sincronização

```
┌─────────────┐    write     ┌──────────┐    enqueue    ┌──────────┐
│   UI Layer  │ ──────────►  │ Local DB │ ────────────► │  Outbox  │
└─────────────┘              └──────────┘               └──────────┘
                                                             │
                              SyncEngine (2min / on-connect) │
                                                             ▼
                             ┌──────────┐    push ops   ┌──────────┐
                             │ Local DB │ ◄──────────── │  Server  │
                             └──────────┘    pull delta  └──────────┘
```

- **Push**: envia operações pendentes do outbox; em caso de conflito 409, aplica server-wins.
- **Pull**: busca delta desde `last_sync_at` (armazenado em `KvStore`), faz upsert local.
- **Trigger**: timer de 2 minutos + listener de `connectivity_plus` para sync imediato ao recuperar conexão.

---

## Módulos Funcionais

| Módulo | Rota | Descrição |
|---|---|---|
| **Auth** | `/` | Login com email ou CPF + senha; guarda de rota para áreas protegidas |
| **Home** | `/home` | Dashboard de navegação; inicializa `SyncBoot` |
| **Empresas** | `/empresas` | CRUD de empresas com validação de CNPJ |
| **Funcionários** | `/funcionarios` | Gestão por empresa — setor, GHE, cargo, matrícula |
| **Equipamentos** | `/equipamentos` | Cadastro com tipo, marca, modelo, datas de calibração e certificados |
| **Medições** | `/medicoes` | Workflow completo: empresa → funcionário → formulário com níveis de ruído, calibração, protetor auricular, foto e assinatura |
| **Ruído** | `/ruido` | Visualização e relatórios de dosimetria |
| **Química** | `/quimica` | Visualização e relatórios de exposição química |
| **Médicos** | `/medicos` | Registros de avaliações médicas |
| **Admin** | `/admin` | Gerenciamento de usuários com roles (admin/user) |

---

## Modelo de Domínio — `Medicao`

O modelo central do sistema contém:

- **Temporização**: `hora_inicio`, `hora_fim`, `tempo_amostragem`, `jornada_trabalho`, pausas
- **Níveis de ruído**: NEN Q5/Q3, LAVG Q5/Q3
- **Calibração**: valores iniciais/finais com timestamps, desvio
- **Evidências**: foto (base64), assinatura digital (base64)
- **Protetor auricular**: equipamento, nº CA, fabricante, validade, estado de conservação
- **Flags de sync**: `dirty`, `dirtyOp` para controle de sincronização

---

## Pré-requisitos

- **Flutter SDK** ≥ 3.0.0
- **Dart SDK** ≥ 3.0.0
- **Android Studio** / **Xcode** (para builds nativos)
- **Build Runner** para code generation (Drift + MobX)

## Instalação

```bash
# Clonar o repositório
git clone <repo-url>
cd englabor_app

# Instalar dependências
flutter pub get

# Executar code generation (Drift DB + MobX stores)
dart run build_runner build --delete-conflicting-outputs

# Executar em modo debug
flutter run
```

---

## Backend

A aplicação se comunica com uma API REST hospedada em:

```
https://englabor-backend.vercel.app
```

Autenticação via header `x-api-key`. Endpoints principais:

| Método | Endpoint | Finalidade |
|---|---|---|
| `POST` | `/api/v1/sync/push` | Enviar operações pendentes do outbox |
| `POST` | `/api/v1/sync/pull` | Buscar delta de mudanças desde último sync |

---

## Licença

**LICENÇA PROPRIETÁRIA — TODOS OS DIREITOS RESERVADOS**

Copyright © 2024–2026 **Ruan Torres** (<ruanfabio59@gmail.com>)

Este software e todo o código-fonte associado são de propriedade exclusiva de **Ruan Torres**. Nenhuma parte deste projeto pode ser copiada, modificada, distribuída, sublicenciada, publicada, reproduzida ou utilizada de qualquer forma, total ou parcialmente, sem a autorização prévia, expressa e por escrito do autor.

**É expressamente proibido:**

1. Copiar, reproduzir ou duplicar o código-fonte, em parte ou na totalidade;
2. Modificar, adaptar, traduzir ou criar obras derivadas baseadas neste software;
3. Distribuir, sublicenciar, vender, alugar ou transferir o software a terceiros;
4. Realizar engenharia reversa, descompilar ou desmontar o software;
5. Utilizar o software ou qualquer componente para fins comerciais sem licenciamento;
6. Remover ou alterar avisos de copyright, marcas ou atribuições de propriedade.

Qualquer violação desta licença está sujeita às penalidades previstas na legislação brasileira de propriedade intelectual (Lei nº 9.609/1998 — Lei do Software, e Lei nº 9.610/1998 — Lei de Direitos Autorais), além de medidas judiciais cabíveis.

Para licenciamento comercial ou autorização de uso, entre em contato: **ruanfabio59@gmail.com**

---

> Desenvolvido por **Ruan Torres** — CROsoftware
