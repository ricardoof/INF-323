# Backloggd

Clone do [Backloggd](https://backloggd.com) feito em Elixir com Phoenix (MVC tradicional: controllers + templates HEEx).
A ideia é a de um "Letterboxd de jogos": cada pessoa registra os jogos que jogou, está jogando ou quer jogar, dá nota, escreve reviews e, futuramente, monta listas e segue outras pessoas.

Este repositório já traz a camada de dados pronta (tabelas, schemas e seed), a home e as telas de login, cadastro e catálogo. As demais telas ficam a cargo do time de front.

## Funcionalidades prontas

- **Autenticação** (gerada com `phx.gen.auth --no-live`)
  - Cadastro com email e username (único, sem diferenciar maiúsculas e minúsculas)
  - Login por link mágico enviado por email; senha opcional, definida nas configurações
  - Confirmação de conta, troca de email e senha, logout
- **Catálogo de jogos**
  - Slug gerado automaticamente a partir do título (`Pokémon Red` → `pokemon-red`) e usado na URL (`/games/hollow-knight`)
  - Plataformas e gêneros ligados aos jogos (relações N:N)
  - Capas como arquivos estáticos em `priv/static/images/covers/`
  - Catálogo em grade de capas, com busca pelo título e ordenação por popularidade, título ou lançamento
  - Telas de detalhe, criação e edição de jogos geradas pelo Phoenix (ver observação abaixo)
- **Interface**
  - Home com números gerais, jogos em alta e reviews recentes
  - Telas de login e cadastro em português
  - Cabeçalho com busca de jogos e rodapé em todas as páginas internas
  - Cores de um tema pronto do daisyUI (ver "Tema e cores")
- **Biblioteca do usuário** (tabelas, schemas e as consultas usadas na home)
  - `logs`: status, nota e data em que o usuário jogou cada jogo
  - `reviews`: texto da review, com marcação de spoiler, opcionalmente ligada a um log
- **Seed idempotente** com 6 plataformas, 8 gêneros, 8 jogos com capas, 3 usuários de demonstração e seus logs e reviews (rodar mais de uma vez não duplica nada)
- **Testes** passando (`mix test`)

> **Sobre as telas de jogos:** a listagem (`game_html/index.html.heex`) já está no visual do projeto. As telas de detalhe, criação e edição (`show`, `new`, `edit`) ainda são as geradas pelo Phoenix: servem como exemplo e podem ser reescritas pelo time de front.

## Pré-requisitos

- Elixir e Erlang
- PostgreSQL rodando, com usuário `postgres` e senha `postgres`:

  ```bash
  sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'postgres';"
  ```

- Ferramentas de compilação (necessárias para o `bcrypt_elixir`):

  ```bash
  sudo apt install build-essential
  ```

## Setup

```bash
mix setup        # dependências, banco, migrations e seed
mix phx.server
```

Acesse http://localhost:4000.

Em desenvolvimento, os emails de login (link mágico) aparecem em http://localhost:4000/dev/mailbox.

### Usuários de demonstração

O seed cria três contas já confirmadas, todas com a senha `backloggd123`:

| Username | Email |
| --- | --- |
| ana | ana@example.com |
| bruno | bruno@example.com |
| carla | carla@example.com |

Elas já têm jogos registrados com status, notas e reviews, para as telas terem dados reais. São só para desenvolvimento.

Comandos úteis:

| Comando | O que faz |
| --- | --- |
| `mix ecto.reset` | Apaga o banco e recria tudo do zero, com o seed |
| `mix run priv/repo/seeds.exs` | Roda só o seed |
| `mix test` | Roda os testes |
| `mix phx.routes` | Lista todas as rotas da aplicação |

## Rotas

### Páginas

| Método | Caminho | Controller | Descrição |
| --- | --- | --- | --- |
| GET | `/` | `PageController :home` | Página inicial |

### Jogos

| Método | Caminho | Controller | Descrição |
| --- | --- | --- | --- |
| GET | `/games` | `GameController :index` | Lista os jogos. Aceita `?q=` (busca pelo título) e `?sort=` (`popular`, `title` ou `recent`) |
| GET | `/games/new` | `GameController :new` | Formulário de novo jogo |
| POST | `/games` | `GameController :create` | Cria um jogo |
| GET | `/games/:slug` | `GameController :show` | Página do jogo |
| GET | `/games/:slug/edit` | `GameController :edit` | Formulário de edição |
| PATCH/PUT | `/games/:slug` | `GameController :update` | Atualiza um jogo |
| DELETE | `/games/:slug` | `GameController :delete` | Remove um jogo |

No router o parâmetro se chama `:id` (vem do `resources`), mas o valor recebido é o slug.

### Autenticação

| Método | Caminho | Controller | Descrição |
| --- | --- | --- | --- |
| GET | `/users/register` | `UserRegistrationController :new` | Formulário de cadastro |
| POST | `/users/register` | `UserRegistrationController :create` | Cria a conta |
| GET | `/users/log-in` | `UserSessionController :new` | Formulário de login |
| POST | `/users/log-in` | `UserSessionController :create` | Envia o link mágico ou faz login com senha |
| GET | `/users/log-in/:token` | `UserSessionController :confirm` | Entrada pelo link mágico |
| DELETE | `/users/log-out` | `UserSessionController :delete` | Logout |
| GET | `/users/settings` | `UserSettingsController :edit` | Configurações da conta |
| PUT | `/users/settings` | `UserSettingsController :update` | Atualiza email ou senha |
| GET | `/users/settings/confirm-email/:token` | `UserSettingsController :confirm_email` | Confirma a troca de email |

### Desenvolvimento

| Caminho | Descrição |
| --- | --- |
| `/dev/mailbox` | Caixa de entrada dos emails enviados em desenvolvimento |
| `/dev/dashboard` | Phoenix LiveDashboard (métricas e processos) |

Para conferir a lista exata, rode `mix phx.routes`.

## Diagrama do banco

```mermaid
erDiagram
    users ||--o{ users_tokens : "tem"
    users ||--o{ logs : "registra"
    users ||--o{ reviews : "escreve"
    games ||--o{ logs : "aparece em"
    games ||--o{ reviews : "recebe"
    platforms |o--o{ logs : "jogado em"
    logs |o--o{ reviews : "origina"
    games ||--o{ game_platforms : ""
    platforms ||--o{ game_platforms : ""
    games ||--o{ game_genres : ""
    genres ||--o{ game_genres : ""

    users {
        bigint id PK
        citext email UK
        citext username UK
        string hashed_password
        utc_datetime confirmed_at
    }
    users_tokens {
        bigint id PK
        bigint user_id FK
        binary token
        string context
        string sent_to
        utc_datetime authenticated_at
    }
    games {
        bigint id PK
        string title
        string slug UK
        text summary
        date release_date
        string cover_url
    }
    platforms {
        bigint id PK
        string name UK
        string slug UK
    }
    genres {
        bigint id PK
        string name UK
        string slug UK
    }
    game_platforms {
        bigint game_id FK
        bigint platform_id FK
    }
    game_genres {
        bigint game_id FK
        bigint genre_id FK
    }
    logs {
        bigint id PK
        bigint user_id FK
        bigint game_id FK
        bigint platform_id FK
        string status
        integer rating
        date played_on
    }
    reviews {
        bigint id PK
        bigint user_id FK
        bigint game_id FK
        bigint log_id FK
        text body
        boolean spoilers
    }
```

O GitHub desenha o diagrama automaticamente. A versão com as tabelas da fase 2 e as decisões em aberto está no [doc de modelagem](https://claude.ai/artifact/U33GqEguEg54WbXzLNfv5q).

## Tabelas

Todas as tabelas, exceto as de junção, também têm `id`, `inserted_at` e `updated_at`.

### users

| Campo | Tipo | Restrições | Notas |
| --- | --- | --- | --- |
| email | citext | not null, único | |
| username | citext | not null, único | 3 a 30 caracteres: letras, números e `_` |
| hashed_password | string | | opcional (login também por link mágico) |
| confirmed_at | utc_datetime | | preenchido ao confirmar a conta |

### users_tokens

Criada pelo `phx.gen.auth`. Guarda sessões e tokens de login e de confirmação.

| Campo | Tipo | Restrições | Notas |
| --- | --- | --- | --- |
| user_id | references users | not null, on_delete: delete_all | |
| token | binary | not null | |
| context | string | not null | tipo do token (sessão, login, troca de email) |
| sent_to | string | | email para onde o token foi enviado |
| authenticated_at | utc_datetime | | |

Índice único em `(context, token)`.

### games

| Campo | Tipo | Restrições | Notas |
| --- | --- | --- | --- |
| title | string | not null | |
| slug | string | not null, único | gerado do título se vier vazio; só `a-z`, `0-9` e `-` |
| summary | text | | |
| release_date | date | | |
| cover_url | string | | caminho da capa, ex. `/images/covers/hollow-knight.jpg` |

### platforms

| Campo | Tipo | Restrições | Notas |
| --- | --- | --- | --- |
| name | string | not null, único | PC, PlayStation 5, Nintendo Switch… |
| slug | string | not null, único | |

### genres

| Campo | Tipo | Restrições | Notas |
| --- | --- | --- | --- |
| name | string | not null, único | Ação, RPG, Metroidvania… |
| slug | string | not null, único | |

### game_platforms e game_genres (junção N:N)

| Tabela | Campos | Restrições |
| --- | --- | --- |
| game_platforms | game_id, platform_id | not null, on_delete: delete_all; índice único no par |
| game_genres | game_id, genre_id | not null, on_delete: delete_all; índice único no par |

Não têm schema próprio: são usadas pelo `many_to_many` em `Game`, `Platform` e `Genre`.

### logs

| Campo | Tipo | Restrições | Notas |
| --- | --- | --- | --- |
| user_id | references users | not null, on_delete: delete_all | definido pelo código, não pelo formulário |
| game_id | references games | not null, on_delete: delete_all | |
| platform_id | references platforms | on_delete: nilify_all | em qual plataforma jogou |
| status | string (Ecto.Enum) | not null | played, playing, backlog, wishlist, abandoned |
| rating | integer | check entre 1 e 10 | 1 a 10 = 0,5 a 5 estrelas |
| played_on | date | | |

### reviews

| Campo | Tipo | Restrições | Notas |
| --- | --- | --- | --- |
| user_id | references users | not null, on_delete: delete_all | definido pelo código, não pelo formulário |
| game_id | references games | not null, on_delete: delete_all | |
| log_id | references logs | on_delete: nilify_all | jogatina a que a review se refere (opcional) |
| body | text | not null | |
| spoilers | boolean | not null, default false | |

### Fase 2 (planejada, ainda não criada)

`lists`, `list_items`, `follows` e `likes`. Os campos estão descritos no [doc de modelagem](https://claude.ai/artifact/U33GqEguEg54WbXzLNfv5q).

## Organização do código

| Módulo | Responsabilidade |
| --- | --- |
| `Backloggd.Accounts` | Usuários e autenticação |
| `Backloggd.Catalog` | Jogos, plataformas e gêneros (`list_games/0`, `list_games/1` com busca e ordenação, `list_trending_games/1`, `get_game_by_slug!/1`, `create_game/1`, `update_game/2`, `delete_game/1`) |
| `Backloggd.Library` | Logs e reviews. Por enquanto só `list_recent_reviews/1` e `home_stats/0`, usadas na home |
| `BackloggdWeb.Layouts` | `app/1` (cabeçalho, conteúdo e rodapé das páginas internas) e `theme/0` (tema do daisyUI) |
| `BackloggdWeb.PageHTML` | Home e helpers reaproveitáveis: `stars/1` (nota em estrelas), `cover_src/1`, `status_label/1`, `format_date/1` |

Ao criar logs e reviews, o `user_id` não passa pelo `cast` do changeset de propósito. Defina o dono no código, por exemplo `%Log{user_id: user.id}`, para que um formulário não consiga gravar em nome de outra pessoa.

## Tema e cores

As telas usam o tema **night**, um dos temas prontos do daisyUI. Nenhuma cor é fixa no código: tudo vem das classes do tema (`bg-base-100`, `text-base-content`, `btn btn-primary`, `input`, `select`…), então ao trocar o tema o site inteiro muda junto.

Para trocar, altere o nome em dois lugares:

1. `assets/css/app.css`, no bloco do plugin: `themes: night;`
2. `lib/backloggd_web/components/layouts.ex`: `def theme, do: "night"`

Depois reinicie o `mix phx.server`. Opções de temas escuros: `dracula`, `sunset`, `dim`, `forest`, `coffee`. A lista completa está na [documentação do daisyUI](https://daisyui.com/docs/themes/).

Ao criar telas novas, envolva o conteúdo em `<Layouts.app flash={@flash} current_scope={@current_scope}>` e use as classes do tema em vez de cores fixas.

## Capas dos jogos

As capas ficam em `priv/static/images/covers/`, em `.jpg`, com o nome igual ao slug do jogo (ex. `hollow-knight.jpg`), de preferência em 264×352 px. O seed grava o caminho seguindo essa regra, então para adicionar uma capa basta colocar o arquivo com o nome certo.

## Decisões em aberto

- Um registro por jogo ou várias jogatinas do mesmo jogo? Se for um só, falta um índice único em `logs (user_id, game_id)`.
- Nota de 1 a 10 (meias estrelas) ou de 1 a 5?

## O que falta

Roteiro sugerido, na ordem: decisões e proteção do CRUD, contexto `Library`, página do jogo e log, e por fim perfil e a parte social.

### Antes de tudo

- **Fechar as decisões em aberto** (seção acima). Elas mudam `logs` e precisam estar definidas antes das telas.
- **Proteger o CRUD de jogos.** Hoje `/games` está no escopo público: qualquer visitante, mesmo sem login, cria, edita e apaga jogos. Deixar `index` e `show` públicos e mover `new`, `create`, `edit`, `update` e `delete` para um escopo restrito a administradores, o que pede um campo como `is_admin` em `users`.

### Back-end

- **Contexto `Library`:** funções como `list_user_logs/1`, `create_log/2`, `update_log/2`, `delete_log/1`, `list_game_reviews/1` e `create_review/2`. Hoje só existem as consultas da home.
- **Consultas agregadas:** nota média de cada jogo, quantidade de pessoas que jogaram, jogos mais populares.
- **Filtros:** filtrar jogos por plataforma e gênero (a busca pelo título já existe).
- **Paginação** nas listagens de jogos e reviews.
- **Testes** para tudo isso.

### Front-end

- **Página do jogo:** capa, informações, plataformas, gêneros, nota média e reviews, com botões para registrar o jogo na biblioteca.
- **Formulário de log:** status, nota em estrelas, plataforma e data.
- **Reviews:** escrever e ler, escondendo o texto quando tem spoiler.
- **Perfil do usuário** (`/users/:username`): jogos por status, reviews e estatísticas. Precisa de rota e controller novos.
- **Filtros no catálogo** por plataforma e gênero, quando o back-end tiver as consultas.
- **Telas de configurações e de criação e edição de jogos**, que ainda estão no visual gerado pelo Phoenix.
- **Link para o perfil no cabeçalho**, quando a página de perfil existir.

### Fase 2, social

- Tabelas `lists`, `list_items`, `follows` e `likes` (planejadas no doc de modelagem).
- Telas para criar e ver listas, seguir pessoas, feed de atividade de quem você segue e curtir reviews.

### CI/CD e deploy

- **Pipeline de CI:** compilar com `--warnings-as-errors`, checar formatação (`mix format --check-formatted`) e rodar `mix test` a cada push e pull request.
- **Hospedagem:** escolher onde publicar (Fly.io e Gigalixir são opções comuns para Phoenix) e configurar o deploy automático.
- **Banco PostgreSQL de produção.**
- **Variáveis de ambiente:** `DATABASE_URL`, `SECRET_KEY_BASE` e `PHX_HOST`.
- **Serviço de email real.** Sem ele, o login por link mágico não funciona em produção, porque o `/dev/mailbox` só existe em desenvolvimento.