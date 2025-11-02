defmodule ResilientCart.Telemetry do
  def setup do
    events = [
      [:cart, :item_added],
      [:cart, :crashed],
      [:chaos, :process_killed]
    ]

    :telemetry.attach_many("cart-metrics", events, &handle_event/4, nil)
  end

  def handle_event([:cart, :item_added], _measurements, metadata, _config) do
    IO.puts("Item adicionado ao carrinho #{metadata.cart_id}")
  end

  def handle_event([:cart, :crashed], _measurements, metadata, _config) do
    IO.puts("CARRINHO #{metadata.cart_id} MORREU! O Supervisor irá reiniciar...")
  end

  def handle_event([:chaos, :process_killed], _measurements, metadata, _config) do
    IO.puts("CHAOS: Processo do carrinho #{metadata.cart_id} foi morto!")
  end
end
