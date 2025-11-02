defmodule ResilientCartWeb.CartLive do
  alias ResilientCart.CartSupervisor
  use ResilientCartWeb, :live_view
  alias ResilientCart.CartServer

  @impl true
  def mount(%{"cart_id" => cart_id}, _session, socket) do

    cart = ensure_cart_ready(cart_id)

    Phoenix.PubSub.subscribe(ResilientCart.PubSub, "cart:#{cart_id}")

    {:ok, assign(socket, cart: cart, cart_id: cart_id)}
  end

  defp ensure_cart_ready(cart_id) do

    case CartSupervisor.start_cart(cart_id) do
      {:ok, _pid} ->
        wait_for_cart(cart_id)

      {:error, {:already_started, _pid}} ->
        CartServer.get_state(cart_id)

      error ->
        raise "Failed to start cart: #{inspect(error)}"
    end
  end

  defp wait_for_cart(cart_id, retries \\ 10)
  defp wait_for_cart(cart_id, 0) do
    raise "Cart failed to start: #{cart_id}"
  end

  defp wait_for_cart(cart_id, retries) do

    case CartServer.get_state(cart_id) do
      cart when is_struct(cart) ->
        cart
      _ ->
        Process.sleep(10)
        wait_for_cart(cart_id, retries - 1)
    end
  rescue
    error ->
      Process.sleep(10)
      IO.puts("Error: #{error}")
      wait_for_cart(cart_id, retries - 1)
  end

  @impl true
  def handle_event("add_item", %{"product_id" => pid}, socket) do
    CartServer.add_item(socket.assigns.cart_id, pid, 1)
    {:noreply, socket}
  end

  @impl true
  def handle_info({:cart_updated, cart}, socket) do
    {:noreply, assign(socket, :cart, cart)}
  end

  @impl true
  def render(assigns) do
    ~H"""
      <div class="p-6">
        <h1 class="text-2xl font-bold">Carrinho: <%= @cart_id %></h1>
        <div id="items">
          <%= for {product_id, qty} <- @cart.items do %>
            <div><%= product_id %>: <%= qty %> unid.</div>
          <% end %>
        </div>
        <button phx-click="add_item" phx-value-product_id="camisa">Adicionar Camisa</button>
      </div>
    """
  end
end
