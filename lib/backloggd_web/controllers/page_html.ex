defmodule BackloggdWeb.PageHTML do
  @moduledoc """
  Templates e helpers das páginas gerais (home).
  """
  use BackloggdWeb, :html

  embed_templates "page_html/*"

  @doc """
  Nota de 1 a 10 desenhada como 5 estrelas, com meias estrelas.
  """
  attr :rating, :integer, required: true

  def stars(assigns) do
    ~H"""
    <span class="flex items-center gap-0.5" role="img" aria-label={"Nota #{rating_label(@rating)} de 5"}>
      <span :for={kind <- star_kinds(@rating)} class="relative inline-block size-4">
        <span class="hero-star-solid absolute inset-0 size-4 text-base-content/20"></span>
        <span
          :if={kind != :empty}
          class={["absolute inset-y-0 left-0 overflow-hidden", if(kind == :half, do: "w-1/2", else: "w-full")]}
        >
          <span class="hero-star-solid block size-4 text-warning"></span>
        </span>
      </span>
    </span>
    """
  end

  defp star_kinds(rating) do
    for i <- 1..5 do
      cond do
        rating >= i * 2 -> :full
        rating == i * 2 - 1 -> :half
        true -> :empty
      end
    end
  end

  defp rating_label(rating), do: :erlang.float_to_binary(rating / 2, decimals: 1)

  @doc "Caminho da capa, com uma imagem padrão para jogos sem capa."
  def cover_src(%{cover_url: url}) when is_binary(url) and url != "", do: url
  def cover_src(_game), do: "/images/covers/placeholder.jpg"

  @doc "Itens da faixa de números do topo: {rótulo, valor, classe da cor}."
  def stat_items(stats) do
    [
      {"Jogados", stats.played, "bg-primary"},
      {"Jogos", stats.games, "bg-success"},
      {"Notas", stats.ratings, "bg-info"},
      {"Reviews", stats.reviews, "bg-warning"},
      {"Membros", stats.users, "bg-secondary"}
    ]
  end

  def format_count(n) when n >= 1_000_000, do: "#{Float.round(n / 1_000_000, 1)}M"
  def format_count(n) when n >= 1_000, do: "#{Float.round(n / 1_000, 1)}K"
  def format_count(n), do: Integer.to_string(n)

  def format_date(datetime), do: Calendar.strftime(datetime, "%d/%m/%Y")

  def status_label(:played), do: "Jogado"
  def status_label(:playing), do: "Jogando"
  def status_label(:backlog), do: "No backlog"
  def status_label(:wishlist), do: "Na wishlist"
  def status_label(:abandoned), do: "Abandonado"

  def status_dot(:played), do: "bg-success"
  def status_dot(:playing), do: "bg-info"
  def status_dot(:backlog), do: "bg-warning"
  def status_dot(:wishlist), do: "bg-secondary"
  def status_dot(:abandoned), do: "bg-neutral"
end
