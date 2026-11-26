alias Backloggd.Repo
alias Backloggd.Catalog.{Game, Platform, Genre}
import Ecto.Changeset, only: [put_assoc: 3]

# Busca pelo slug ou insere. Rodar o seed de novo não duplica nada.
get_or_insert = fn schema, attrs ->
  Repo.get_by(schema, slug: attrs.slug) || Repo.insert!(struct(schema, attrs))
end

platforms =
  for {name, slug} <- [
        {"PC", "pc"},
        {"PlayStation 4", "ps4"},
        {"PlayStation 5", "ps5"},
        {"Xbox One", "xbox-one"},
        {"Xbox Series X|S", "xbox-series"},
        {"Nintendo Switch", "switch"}
      ],
      into: %{} do
    {slug, get_or_insert.(Platform, %{name: name, slug: slug})}
  end

genres =
  for {name, slug} <- [
        {"Ação", "acao"},
        {"Aventura", "aventura"},
        {"RPG", "rpg"},
        {"Plataforma", "plataforma"},
        {"Metroidvania", "metroidvania"},
        {"Roguelike", "roguelike"},
        {"Simulação", "simulacao"},
        {"Mundo aberto", "mundo-aberto"}
      ],
      into: %{} do
    {slug, get_or_insert.(Genre, %{name: name, slug: slug})}
  end

games = [
  %{
    title: "Hollow Knight",
    release_date: ~D[2017-02-24],
    summary: "Metroidvania desenhado à mão em um reino de insetos em ruínas.",
    platforms: ~w(pc ps4 xbox-one switch),
    genres: ~w(acao metroidvania plataforma)
  },
  %{
    title: "Celeste",
    release_date: ~D[2018-01-25],
    summary: "Plataforma desafiador sobre escalar uma montanha e enfrentar a ansiedade.",
    platforms: ~w(pc ps4 xbox-one switch),
    genres: ~w(plataforma aventura)
  },
  %{
    title: "Stardew Valley",
    release_date: ~D[2016-02-26],
    summary: "Simulação de fazenda e vida no campo em uma pequena cidade.",
    platforms: ~w(pc ps4 xbox-one switch),
    genres: ~w(simulacao rpg)
  },
  %{
    title: "Hades",
    release_date: ~D[2020-09-17],
    summary: "Roguelike de ação em que o filho de Hades tenta fugir do submundo.",
    platforms: ~w(pc ps4 ps5 xbox-one xbox-series switch),
    genres: ~w(acao roguelike)
  },
  %{
    title: "The Witcher 3: Wild Hunt",
    release_date: ~D[2015-05-19],
    summary: "RPG de mundo aberto em que Geralt procura sua filha adotiva, Ciri.",
    platforms: ~w(pc ps4 ps5 xbox-one xbox-series switch),
    genres: ~w(rpg mundo-aberto acao)
  },
  %{
    title: "Elden Ring",
    release_date: ~D[2022-02-25],
    summary: "RPG de ação em mundo aberto nas Terras Intermédias.",
    platforms: ~w(pc ps4 ps5 xbox-one xbox-series),
    genres: ~w(rpg acao mundo-aberto)
  },
  %{
    title: "The Legend of Zelda: Breath of the Wild",
    release_date: ~D[2017-03-03],
    summary: "Aventura de mundo aberto pelas ruínas de Hyrule.",
    platforms: ~w(switch),
    genres: ~w(aventura acao mundo-aberto)
  },
  %{
    title: "Red Dead Redemption 2",
    release_date: ~D[2018-10-26],
    summary: "Faroeste de mundo aberto sobre a decadência de uma gangue de foras da lei.",
    platforms: ~w(pc ps4 xbox-one),
    genres: ~w(acao aventura mundo-aberto)
  }
]

for game <- games do
  attrs = Map.drop(game, [:platforms, :genres])
  changeset = Game.changeset(%Game{}, attrs)
  slug = Ecto.Changeset.get_field(changeset, :slug)

  unless Repo.get_by(Game, slug: slug) do
    changeset
    |> Ecto.Changeset.put_change(:cover_url, "/images/covers/#{slug}.jpg")
    |> put_assoc(:platforms, Enum.map(game.platforms, &Map.fetch!(platforms, &1)))
    |> put_assoc(:genres, Enum.map(game.genres, &Map.fetch!(genres, &1)))
    |> Repo.insert!()
  end
end

IO.puts("Seed concluído: #{Repo.aggregate(Game, :count)} jogos no banco.")
