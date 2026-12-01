alias Backloggd.Repo
alias Backloggd.Catalog.{Game, Platform, Genre}
alias Backloggd.Accounts.User
alias Backloggd.Library.{Log, Review}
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

# ---------- Usuários de demonstração ----------
# Contas já confirmadas, com senha, para o time entrar direto em dev.
demo_password = "backloggd123"

users =
  for {username, email} <- [
        {"ana", "ana@example.com"},
        {"bruno", "bruno@example.com"},
        {"carla", "carla@example.com"}
      ],
      into: %{} do
    user =
      Repo.get_by(User, username: username) ||
        %User{}
        |> User.registration_changeset(%{email: email, username: username})
        |> User.password_changeset(%{password: demo_password})
        |> Ecto.Changeset.put_change(:confirmed_at, DateTime.utc_now(:second))
        |> Repo.insert!()

    {username, user}
  end

games_by_slug = Repo.all(Game) |> Map.new(&{&1.slug, &1})

# ---------- Logs e reviews ----------
# {usuário, jogo, status, nota, plataforma, data, review, spoiler?}
entries = [
  {"ana", "hollow-knight", :played, 10, "pc", ~D[2023-03-12],
   "Exploração impecável. Cada área nova muda o jeito de jogar, e os chefes são difíceis na medida certa.", false},
  {"ana", "celeste", :played, 9, "switch", ~D[2023-06-02],
   "Os controles são tão precisos que cada morte parece culpa minha, nunca do jogo. E a história é mais tocante do que eu esperava.", false},
  {"ana", "hades", :playing, nil, "pc", nil, nil, false},
  {"ana", "elden-ring", :backlog, nil, nil, nil, nil, false},
  {"bruno", "the-witcher-3-wild-hunt", :played, 10, "ps4", ~D[2022-11-20],
   "As missões secundárias têm mais cuidado que a campanha principal de muitos jogos. Referência em RPG.", false},
  {"bruno", "red-dead-redemption-2", :played, 8, "ps4", ~D[2023-01-15],
   "O ritmo é lento no começo, mas a reta final do capítulo 6 muda completamente a forma como você vê o Arthur.", true},
  {"bruno", "stardew-valley", :abandoned, 6, "pc", nil,
   "Relaxante, mas perdi o interesse depois do primeiro ano na fazenda. Acho que funciona melhor jogando com amigos.", false},
  {"carla", "the-legend-of-zelda-breath-of-the-wild", :played, 10, "switch", ~D[2021-08-30],
   "Nenhum outro jogo me deu tanta liberdade. Ver algo no horizonte e simplesmente poder ir até lá nunca perde a graça.", false},
  {"carla", "hades", :played, 9, "pc", ~D[2022-04-10],
   "Morrer faz parte da história, e isso deixa cada tentativa interessante. Os diálogos não se repetem nunca.", false},
  {"carla", "hollow-knight", :playing, nil, "switch", nil, nil, false},
  {"carla", "celeste", :wishlist, nil, nil, nil, nil, false}
]

for {username, game_slug, status, rating, platform_slug, played_on, body, spoilers} <- entries do
  user = Map.fetch!(users, username)
  game = Map.fetch!(games_by_slug, game_slug)

  unless Repo.get_by(Log, user_id: user.id, game_id: game.id) do
    log =
      %Log{user_id: user.id}
      |> Log.changeset(%{
        status: status,
        rating: rating,
        played_on: played_on,
        game_id: game.id,
        platform_id: platform_slug && Map.fetch!(platforms, platform_slug).id
      })
      |> Repo.insert!()

    if body do
      %Review{user_id: user.id}
      |> Review.changeset(%{body: body, spoilers: spoilers, game_id: game.id, log_id: log.id})
      |> Repo.insert!()
    end
  end
end

IO.puts("""
Seed concluído:
  #{Repo.aggregate(Game, :count)} jogos
  #{Repo.aggregate(User, :count)} usuários
  #{Repo.aggregate(Log, :count)} logs
  #{Repo.aggregate(Review, :count)} reviews
""")
