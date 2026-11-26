defmodule Backloggd.Repo do
  use Ecto.Repo,
    otp_app: :backloggd,
    adapter: Ecto.Adapters.Postgres
end
