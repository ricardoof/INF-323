# Backloggd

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

Acesse http://localhost:4000. Em desenvolvimento, os emails de login
(link mágico) aparecem em http://localhost:4000/dev/mailbox.

Para recriar o banco do zero com o seed: `mix ecto.reset`.

## Organização

- `Backloggd.Accounts`: usuários e autenticação
- `Backloggd.Catalog`: jogos, plataformas e gêneros
- `Backloggd.Library`: logs e reviews (só schemas; funções de contexto e telas ficam com o time)